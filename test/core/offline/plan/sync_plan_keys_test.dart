import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/di/offline_injection.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/plan/sync_plan_keys.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/pull_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/auth/data/local/auth_local_dao.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../../features/offline_full_db.dart';
import 'package:school_app_flutter/core/database/tenant/device_database.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_scope.dart';

/// Rien ici ne déclenche de cycle : la DI a seulement besoin d'un service de
/// connectivité résoluble. Le dire « hors ligne » garantit en plus qu'un
/// `pullAll()` accidentel ne partirait sur le réseau.
class _AlwaysOffline implements ConnectivityService {
  @override
  Future<bool> isOnline() async => false;

  @override
  Stream<bool> get onStatusChange => const Stream<bool>.empty();
}

/// Le seul moyen honnête d'énumérer les handlers **réellement enregistrés**.
///
/// `PullCoordinator._handlers` est privé et n'a aucun accesseur ; recopier la
/// liste des ressources à la main dériverait avec le code au lieu de le
/// contredire. On substitue donc au coordinateur de production une sous-classe
/// qui note ce que la DI lui passe — et qui note **chaque appel**, pas la Map
/// finale : le registre écrase silencieusement, or c'est exactement l'écrasement
/// que F-I7 doit rendre visible.
class _RecordingPullCoordinator extends PullCoordinator {
  _RecordingPullCoordinator({required super.connectivity});

  final List<PullHandler> registrations = [];

  @override
  void registerHandler(PullHandler handler) {
    registrations.add(handler);
    super.registerHandler(handler);
  }
}

/// Les trente-quatre constantes de [SyncPlanKeys], référencées **par leur symbole**.
///
/// Une liste de chaînes recopiées ne prouverait rien ; ces références-là ne
/// compilent que tant que les constantes existent, et la comparaison
/// ensembliste ci-dessous échoue dès qu'une clé est déclarée sans être câblée
/// dans [kSyncPlanAliases] (ou l'inverse).
const List<String> _kDeclaredPlanKeys = [
  SyncPlanKeys.schoolReferential,
  SyncPlanKeys.syncTombstones,
  SyncPlanKeys.enrollmentSnapshots,
  SyncPlanKeys.enrollmentReenrollmentCohort,
  SyncPlanKeys.enrollmentPreEnrollments,
  SyncPlanKeys.classroomClassrooms,
  SyncPlanKeys.classroomMembers,
  SyncPlanKeys.classroomTransfers,
  SyncPlanKeys.classroomMovements,
  SyncPlanKeys.financeExchangeRates,
  SyncPlanKeys.financeStudentCharges,
  SyncPlanKeys.financePayments,
  SyncPlanKeys.attendanceRecords,
  SyncPlanKeys.attendanceClosures,
  SyncPlanKeys.attendanceJustifications,
  SyncPlanKeys.disciplineCases,
  SyncPlanKeys.boutiqueSales,
  SyncPlanKeys.scheduleTimeSlots,
  SyncPlanKeys.scheduleSessions,
  SyncPlanKeys.academicsGradesReferential,
  SyncPlanKeys.academicsCours,
  SyncPlanKeys.academicsEvaluations,
  SyncPlanKeys.academicsNotes,
  SyncPlanKeys.academicsCotes,
  SyncPlanKeys.academicsChapitres,
  SyncPlanKeys.academicsJournal,
  SyncPlanKeys.academicsJournalSuivi,
  SyncPlanKeys.academicsProgrammes,
  SyncPlanKeys.academicsPreparations,
  SyncPlanKeys.academicsLeconVersions,
  SyncPlanKeys.academicsLeconSuivis,
  SyncPlanKeys.academicsObjectifsAtteints,
  SyncPlanKeys.editiqueDocuments,
  SyncPlanKeys.expenseExpenses,
  SyncPlanKeys.hrStaffMembers,
  SyncPlanKeys.hrStaffContracts,
  SyncPlanKeys.hrStaffDocuments,
  SyncPlanKeys.hrStaffAttendance,
  SyncPlanKeys.hrStaffAttendanceLocks,
  SyncPlanKeys.hrStaffAttendanceDocuments,
  SyncPlanKeys.hrPayrolls,
  SyncPlanKeys.hrStaffPayProfiles,
  SyncPlanKeys.hrStaffAttendanceSummaries,
  SyncPlanKeys.hrSalaryAdvances,
  SyncPlanKeys.hrPayrollDisbursements,
  SyncPlanKeys.hrPayrollArrearsPriorities,
  SyncPlanKeys.hrPayrollPayments,
  SyncPlanKeys.hrPayrollManualArrears,
  SyncPlanKeys.hrPayrollManualArrearDisbursements,
  SyncPlanKeys.studentPhotos,
  SyncPlanKeys.studentDocuments,
  SyncPlanKeys.enrollmentSuspensions,
  SyncPlanKeys.enrollmentDossierEvents,
  SyncPlanKeys.treasuryClosures,
  SyncPlanKeys.scheduleTimeGrids,
  SyncPlanKeys.scheduleProgrammes,
  SyncPlanKeys.scheduleTimetables,
  SyncPlanKeys.scheduleTimetableCells,
  SyncPlanKeys.calendarFramework,
  SyncPlanKeys.calendarCalendars,
  SyncPlanKeys.calendarEvents,
  SyncPlanKeys.financeRecoveryMarks,
  SyncPlanKeys.financePaymentPromises,
  SyncPlanKeys.financeRefundDues,
  SyncPlanKeys.boutiqueStockLevels,
];

/// Les douze ressources dont la clé de curseur réelle porte un suffixe.
///
/// ⚠️ Déduire cette liste de `mode`/`scope` du plan serait **faux**. Le contrat
/// annonce « FANOUT ⇒ préfixe » ; la règle est incomplète :
///  - `editique.documents` est KEYSET + school et porte pourtant `@<schoolId>`
///    (`'$kEditiqueDocumentsResource@$schoolId'`) ;
///  - `enrollment.reenrollment-cohort` est COHORT + school et porte
///    `:<yearId>` (`'$cohortResource:$currentYearId'`, clé nue en repli) ;
///  - `boutique.sales` est KEYSET + school et porte `@<schoolId>`, pour la même
///    raison que l'éditique : une tablette réaffectée reprendrait sinon au
///    curseur de l'école précédente, et les ventes de la nouvelle ne
///    descendraient jamais.
/// Interroger `sync_meta` sur la ressource nue rendrait `null` pour ces
/// huit-là, et conclure « ce flux n'a jamais été tiré » serait un contresens.
const Set<String> _kSuffixedCursorResources = {
  'classroom_movements',
  'academics_cours',
  'academics_evaluations',
  'academics_notes',
  'academics_cotes',
  'academics_chapitres',
  'academics_journal',
  'academics_journal_suivi',
  'academics_programmes',
  'academics_preparations',
  'academics_lecon_versions',
  'academics_lecon_suivis',
  'academics_objectifs_atteints',
  'academics_grades_referential',
  'schedule_sessions',
  'editique_documents',
  'boutique_sales',
  'expenses',
  // Les trois flux du fichier du personnel : `<ressource>@<schoolId>`.
  'staff_members',
  'staff_contracts',
  'staff_documents',
  // Les deux flux du Pointage, cadrés de même.
  'staff_attendance',
  'staff_attendance_locks',
  'staff_attendance_documents',
  // Les cinq flux de la Paie, cadrés de même.
  'payrolls',
  'staff_pay_profiles',
  'staff_attendance_summaries',
  'salary_advances',
  'payroll_disbursements',
  'payroll_arrear_priorities',
  'payroll_payments',
  'payroll_manual_arrears',
  'payroll_manual_arrear_disbursements',
  'enrollment_reenrollment_cohort',
  'student_photos',
  'student_documents',
  'enrollment_suspensions',
  'enrollment_dossier_events',
  'treasury_closures',
  'schedule_time_grids',
  'schedule_programmes',
  'schedule_timetables',
  'schedule_timetable_cells',
  'calendar_framework',
  'calendar_calendars',
  'calendar_events',
  // Le suivi du recouvrement : `<ressource>@<schoolId>@<yearId>`.
  'recovery_marks',
  'payment_promises',
  // Finances v2 : `refund_dues@<schoolId>`.
  'refund_dues',
  // Boutique v2 : `boutique_stock_levels@<schoolId>`.
  'boutique_stock_levels',
};

void main() {
  late Database db;
  late GetIt getIt;
  late _RecordingPullCoordinator coordinator;

  /// Les `PullHandler.resource` que la DI de production enregistre réellement,
  /// dans l'ordre d'enregistrement (= l'ordre d'exécution du coordinateur).
  late List<String> registeredResources;

  setUp(() async {
    db = await openFullOfflineDb();
    getIt = GetIt.asNewInstance();
    coordinator = _RecordingPullCoordinator(connectivity: _AlwaysOffline());

    // Le strict nécessaire pour que les quatre registrars tournent : tout le
    // reste de leur contenu est paresseux et ne sera jamais résolu ici.
    getIt.registerSingleton<Database>(db);
    // Base unique : elle porte l'appareil ET l'école (MULTI_ECOLE_PLAN.md).
    getIt.registerSingleton<DeviceDatabase>(DeviceDatabase(db));
    getIt.registerSingleton<TenantScope>(const UnboundTenantScope());
    getIt.registerSingleton<Map<String, dynamic>>(<String, dynamic>{});
    getIt.registerSingleton<FlutterSecureStorage>(const FlutterSecureStorage());
    getIt.registerSingleton<Dio>(Dio());
    getIt.registerSingleton<IdGenerator>(const IdGenerator(Uuid()));
    getIt.registerSingleton<SyncMetaDao>(SyncMetaDao(db));
    getIt.registerSingleton<OutboxDao>(OutboxDao(db));
    getIt.registerSingleton<AuthLocalDao>(AuthLocalDao(db));
    getIt.registerSingleton<CurrentUserContext>(CurrentUserContext());
    getIt.registerSingleton<ConnectivityService>(_AlwaysOffline());
    getIt.registerSingleton<PullCompletionBus>(PullCompletionBus());
    getIt.registerSingleton<SyncEngine>(
      SyncEngine(
        outbox: getIt<OutboxDao>(),
        connectivity: getIt<ConnectivityService>(),
      ),
    );
    getIt.registerSingleton<PullCoordinator>(coordinator);

    // Le point d'entrée de production, pas une reconstitution : c'est lui qui
    // décide quels flux existent sur cette application.
    registerOfflineModules(getIt);

    registeredResources = [
      for (final handler in coordinator.registrations) handler.resource,
    ];
  });

  tearDown(() async {
    await getIt.reset();
    await db.close();
  });

  // ── F-I1 — l'invariant, en deux moitiés ───────────────────────────────────
  //
  // Une clé mal orthographiée d'un côté ou de l'autre donne un flux présent au
  // plan et jamais tiré : ni erreur, ni log. Sous F5, où le plan devient
  // l'autorité, ce n'est plus une dégradation mais l'arrêt total de ce flux.

  test('F-I1a : tout handler enregistré est couvert par une clé de plan', () {
    expect(
      registeredResources,
      isNotEmpty,
      reason:
          'Aucun handler recensé : le harnais ne monte plus la DI, et les '
          'assertions qui suivent seraient vertes pour rien.',
    );

    final orphans = registeredResources
        .where((resource) => planKeyOf(resource) == null)
        .toList();

    expect(
      orphans,
      isEmpty,
      reason:
          "Handlers enregistrés qu'aucune planKey ne désigne : $orphans. "
          'Sous F5 ces flux ne seraient plus jamais tirés.',
    );
  });

  test(
    'F-I1b : toute clé de la table couvre au moins un handler enregistré',
    () {
      final registered = registeredResources.toSet();

      final unbacked = <String, List<String>>{};
      for (final entry in kSyncPlanAliases.entries) {
        final covered = entry.value.where(registered.contains).toList();
        if (covered.isEmpty) unbacked[entry.key] = entry.value;
      }

      expect(
        unbacked,
        isEmpty,
        reason:
            'Clés de plan sans aucun handler enregistré : $unbacked. Le serveur '
            'annoncerait un flux que ce client ne sait pas tirer.',
      );
    },
  );

  test('F-I7 : deux handlers ne déclarent jamais la même ressource', () {
    // Le registre est une `Map` : la seconde inscription écrase la première
    // **sans un mot**. Ce test prouve qu'il n'avale rien aujourd'hui — d'où la
    // comparaison sur la liste des appels, jamais sur la Map résultante.
    final owners = <String, int>{};
    for (final resource in registeredResources) {
      owners[resource] = (owners[resource] ?? 0) + 1;
    }
    final duplicated = Map.fromEntries(
      owners.entries.where((entry) => entry.value > 1),
    );

    expect(
      duplicated,
      isEmpty,
      reason:
          'Ressources enregistrées plusieurs fois (la dernière écrase les '
          'précédentes en silence) : $duplicated',
    );
  });

  // ── Le compte : vingt et une clés, vingt-deux ressources ──────────────────

  test('soixante-cinq clés de plan pour soixante-six ressources de handler', () {
    // Vingt et une depuis le registre des disparitions (V121), second flux de
    // socle : sans lui, une base locale garde indéfiniment ce que le serveur a
    // retiré. Vingt-deux avec le registre des dépenses (`expense.expenses`).
    // Vingt-cinq avec les trois flux du fichier du personnel (`hr.*`),
    // vingt-sept avec les deux du Pointage, trente-deux avec les cinq de la
    // Paie, trente-trois avec les clôtures de mois de l'appel, trente-quatre
    // avec la photo de l'élève, trente-cinq avec les chapitres du programme,
    // trente-six avec la désactivation des élèves, trente-sept avec le journal
    // de classe, trente-huit avec les justifications des parents, trente-neuf
    // avec la priorité des arriérés (Paie v2), quarante avec les cotes saisies,
    // quarante et une avec les clôtures de caisse (Trésorerie), quarante-quatre
    // avec les trois flux du calendrier scolaire, quarante-cinq avec les
    // grilles horaires, quarante-huit avec le programme, les en-têtes et les
    // cases de l'emploi du temps par classe, cinquante et une avec les
    // marques « à renvoyer » et les promesses de paiement (Recouvrement v3),
    // cinquante-deux avec le journal du dossier (Dossier v2),
    // cinquante-trois avec les remboursements à faire (Finances v2),
    // cinquante-quatre avec le stock de la boutique (Boutique v2),
    // cinquante-cinq avec les pièces jointes des justifications (RH · Présences v2),
    // cinquante-six avec l'historique des répartitions (Classes v2),
    // cinquante-neuf avec les paiements de la Paie v2, les arriérés créés à la
    // main et leurs versements.
    // soixante-trois avec les programmes de l'enseignant (Cours v2),
    // soixante-cinq avec le suivi de son journal.
    expect(kSyncPlanAliases.length, 65);
    expect(registeredResources.length, 66);

    final aliased = [
      for (final resources in kSyncPlanAliases.values) ...resources,
    ];
    expect(aliased.length, 66);
    // Vingt et une ressources aliasées ET autant de handlers : les deux
    // ensembles coïncident donc exactement (F-I1a + F-I1b + ce compte).
    expect(aliased.toSet(), registeredResources.toSet());
  });

  test('la seule clé qui porte deux ressources est enrollment.snapshots', () {
    final multi = {
      for (final entry in kSyncPlanAliases.entries)
        if (entry.value.length > 1) entry.key: entry.value,
    };

    expect(multi, {
      SyncPlanKeys.enrollmentSnapshots: ['enrollment_snapshots', 'enrollments'],
    });
  });

  test(
    'les soixante-cinq constantes déclarées sont exactement les clés de la table',
    () {
      expect(_kDeclaredPlanKeys.length, 65);
      expect(
        _kDeclaredPlanKeys.toSet().length,
        65,
        reason: 'deux constantes de SyncPlanKeys portent la même chaîne',
      );
      expect(_kDeclaredPlanKeys.toSet(), kSyncPlanAliases.keys.toSet());
    },
  );

  // ── L'ordre interne de la paire est porteur ───────────────────────────────

  test("enrollment.snapshots : l'hydratant précède le delta", () {
    // L hydratant INSÈRE les lignes que le delta, UPDATE-only, se contente de
    // mettre à jour. Inverser la paire laisserait le delta sans lignes à
    // toucher — des dossiers muets, sans la moindre erreur. D où une `List`
    // ordonnée, jamais un `Set`.
    final pair = resourcesOf(SyncPlanKeys.enrollmentSnapshots);

    expect(pair, ['enrollment_snapshots', 'enrollments']);
    expect(
      pair.indexOf('enrollment_snapshots'),
      lessThan(pair.indexOf('enrollments')),
    );
  });

  test("la DI enregistre elle aussi l'hydratant avant le delta", () {
    // La table d'alias ne sert à rien si le coordinateur, lui, exécute les deux
    // dans l'autre sens : c'est son ordre d'enregistrement qui gouverne
    // aujourd'hui (le plan n'est autorité qu'au lot F5).
    expect(
      registeredResources.indexOf('enrollment_snapshots'),
      lessThan(registeredResources.indexOf('enrollments')),
    );
  });

  // ── enrollment.deltas n'existe pas ────────────────────────────────────────

  test("enrollment.deltas n'est pas une clé de ce contrat", () {
    // Le catalogue V1.2 la liste encore comme un flux à part ; l'énumération
    // serveur l'a fusionnée dans `enrollment.snapshots`. La « rétablir »
    // produirait une clé jamais présente au plan et `enrollments` recensé deux
    // fois.
    const ghost = 'enrollment.deltas';

    expect(resourcesOf(ghost), isEmpty);
    expect(kSyncPlanAliases.containsKey(ghost), isFalse);
    expect(_kDeclaredPlanKeys, isNot(contains(ghost)));
    // Et le flux, lui, existe bel et bien — sous l'autre clé.
    expect(planKeyOf('enrollments'), SyncPlanKeys.enrollmentSnapshots);
  });

  test('resourcesOf rend une liste vide sur une clé inconnue, sans lever', () {
    // Un flux introduit côté serveur avant que le client sache le traiter est
    // prévu par le contrat : ce n'est pas une erreur, seulement une trace.
    expect(resourcesOf('flux.inexistant'), isEmpty);
    expect(planKeyOf('ressource_inexistante'), isNull);
  });

  // ── Les cinq correspondances non translittérables ─────────────────────────

  test('les cinq correspondances que nulle règle mécanique ne donne', () {
    // `.`/`-` → `_` marche pour treize clés sur dix-huit. Une règle qui échoue
    // une fois sur quatre n'en est pas une : ces cinq-là sont la raison d'être
    // de la table.
    expect(resourcesOf(SyncPlanKeys.schoolReferential), [
      'enrollment_referential',
    ]);
    expect(resourcesOf(SyncPlanKeys.enrollmentSnapshots)[1], 'enrollments');
    expect(resourcesOf(SyncPlanKeys.classroomClassrooms), ['classrooms']);
    expect(resourcesOf(SyncPlanKeys.attendanceRecords), ['attendance']);
    expect(resourcesOf(SyncPlanKeys.disciplineCases), ['disciplinary_cases']);
    // La ressource cliente que le catalogue serveur déclare pour le registre.
    expect(resourcesOf(SyncPlanKeys.expenseExpenses), ['expenses']);
  });

  test('et ce sont les seize SEULES que la règle mécanique manque', () {
    // La démonstration que la table doit exister, et qu'elle n'en fait pas
    // trop : sur les vingt couples (clé, ressource), `.`/`-` → `_` en donne
    // quatorze et manque exactement ces cinq-là. Si un jour la liste des
    // manquants change sans que personne l'ait décidé, c'est ici que ça se voit
    // — et « remplaçons la table par une règle » redevient un refus argumenté.
    String mechanical(String planKey) =>
        planKey.replaceAll('.', '_').replaceAll('-', '_');

    final broken = <String>[];
    for (final entry in kSyncPlanAliases.entries) {
      for (final resource in entry.value) {
        if (resource != mechanical(entry.key)) broken.add(resource);
      }
    }

    expect(broken, [
      'enrollment_referential', // school.referential — module renommé
      'enrollments', // enrollment.snapshots — 2e membre
      'classrooms', // classroom.classrooms — préfixe dédoublé
      'attendance', // attendance.records — suffixe tombé
      'disciplinary_cases', // discipline.cases — discipline → disciplinary
      'expenses', // expense.expenses — ressource cliente du catalogue serveur
      // hr.* — le module s'appelle `hr`, ses tables `staff_*`.
      'staff_members',
      'staff_contracts',
      'staff_documents',
      'staff_attendance',
      'staff_attendance_locks',
      'staff_attendance_documents',
      // hr.* encore : la Paie nomme ses tables par leur objet.
      'payrolls',
      'staff_pay_profiles',
      'staff_attendance_summaries',
      'salary_advances',
      'payroll_disbursements',
      'payroll_arrear_priorities',
      'payroll_payments',
      'payroll_manual_arrears',
      'payroll_manual_arrear_disbursements',
      // finance.* — le suivi du recouvrement nomme ses tables par leur objet.
      'recovery_marks',
      'payment_promises',
      'refund_dues',
    ]);
  });

  // ── L'index inverse ───────────────────────────────────────────────────────

  test("planKeyOf est l'inverse exact de la table", () {
    for (final entry in kSyncPlanAliases.entries) {
      for (final resource in entry.value) {
        expect(
          planKeyOf(resource),
          entry.key,
          reason: 'index inverse incohérent pour « $resource »',
        );
      }
    }
  });

  test("aucune ressource n'est réclamée par deux clés", () {
    // Une ressource sous deux clés serait tirée deux fois par cycle sous F5 —
    // double comptage, et pour la Facturation deux passages sur le grand-livre.
    final claimants = <String, List<String>>{};
    for (final entry in kSyncPlanAliases.entries) {
      for (final resource in entry.value) {
        claimants.putIfAbsent(resource, () => []).add(entry.key);
      }
    }
    final shared = Map.fromEntries(
      claimants.entries.where((entry) => entry.value.length > 1),
    );

    expect(
      shared,
      isEmpty,
      reason: 'Ressources réclamées par deux clés : $shared',
    );
  });

  // ── isCursorKeyPrefix ─────────────────────────────────────────────────────

  test('isCursorKeyPrefix : vrai pour les douze ressources à suffixe', () {
    // Cf. la docstring de [_kSuffixedCursorResources] : la déduction depuis
    // `mode`/`scope` échouerait sur `editique_documents` et
    // `enrollment_reenrollment_cohort`, d'où une liste explicite.
    for (final resource in _kSuffixedCursorResources) {
      expect(
        isCursorKeyPrefix(resource),
        isTrue,
        reason: '« $resource » porte un suffixe de curseur',
      );
    }
    // Les huit sont bien des ressources réellement enregistrées, pas des
    // chaînes mortes.
    expect(
      registeredResources.toSet().containsAll(_kSuffixedCursorResources),
      isTrue,
    );
  });

  test('isCursorKeyPrefix : faux pour les seize ressources à clé nue', () {
    final bare = registeredResources.toSet().difference(
      _kSuffixedCursorResources,
    );

    // Seize : le registre des disparitions a un curseur unique, non scopé —
    // une disparition n'appartient ni à une année ni à un enseignant ; les
    // clôtures de l'appel et les justifications des parents vivent dans la
    // base de l'école, comme l'appel.
    expect(bare.length, 16);
    for (final resource in bare) {
      expect(
        isCursorKeyPrefix(resource),
        isFalse,
        reason:
            '« $resource » a une clé de curseur complète : la déclarer préfixe '
            "ferait chercher un suffixe qui n'existe pas",
      );
    }
  });

  test("isCursorKeyPrefix ignore ce qu'elle ne connaît pas", () {
    expect(isCursorKeyPrefix('ressource_inexistante'), isFalse);
    expect(isCursorKeyPrefix(''), isFalse);
  });
}

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_pill.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_seniority_band.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_roster_table.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/dashboard/hr_staff_members_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/pages/hr_dashboard_page.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/avatars/person_sync_avatar.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_member_row.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/states/hr_dashboard_results_error_state.dart';

import '../hr_personnel_builders.dart';
import 'hr_dashboard_harness.dart';
import 'hr_personnel_harness.dart';

/// Le tableau de bord lit le serveur — chiffres, liste et PDF sur la même
/// question — et ne garde du fichier local que ce qui n'est pas encore parti.
void main() {
  final rows = [
    serverRow(
      'a',
      lastName: 'KALALA',
      firstName: 'Didier',
      dossier: const HrDossierCount(provided: 2, required: 5),
      seniorityYears: 3,
      contractKind: StaffContractKind.vacataire,
    ),
    serverRow(
      'b',
      lastName: 'MAYALA',
      firstName: 'Ruth',
      sex: StaffSex.female,
      seniorityYears: 8,
    ),
    serverRow(
      'c',
      lastName: 'ÉLONGO',
      firstName: 'Béatrice',
      sex: StaffSex.female,
      category: HrCategoryKey.administrative,
      jobTitle: 'Économe',
      seniorityYears: 16,
    ),
  ];

  List<BannerTile> tiles(WidgetTester tester) =>
      tester.widgetList<BannerTile>(find.byType(BannerTile)).toList();

  Future<void> showList(WidgetTester tester) async {
    await tester.tap(find.text('Qui sont-ils').first);
    await tester.pumpAndSettle();
  }

  EteeloExportButton pdf(WidgetTester tester) =>
      tester.widget<EteeloExportButton>(find.byType(EteeloExportButton));

  List<String> rosterIds(WidgetTester tester) => [
    for (final row
        in tester.widget<HrRosterTable>(find.byType(HrRosterTable)).rows)
      row.id,
  ];

  /// La pastille de l'agent [id] dans le tableau, ou `null` sans pastille.
  RecordSyncState? syncOf(WidgetTester tester, String id) => tester
      .widgetList<PersonSyncAvatar>(
        find.descendant(
          of: find.byType(HrRosterTable),
          matching: find.byType(PersonSyncAvatar),
        ),
      )
      .where((avatar) => avatar.personId == id)
      .firstOrNull
      ?.sync;

  HrStaffMembersCubit members(WidgetTester tester) =>
      tester.element(find.byType(HrDashboardScreen)).read();

  testWidgets('le bandeau : la question, et quatre chiffres du serveur', (
    tester,
  ) async {
    final server = FakeHrStaffDashboard(rows)
      ..statsOverride = statsOf(rows).withDean;
    await pumpHrDashboard(tester, server: server);

    expect(find.text("Qui travaille à l'école ?"), findsOneWidget);
    // (3 + 8 + 16) / 3 = 9,0
    expect(
      find.text('3 agents · année 2026-2027 · ancienneté moyenne 9,0 ans'),
      findsOneWidget,
    );
    expect(tiles(tester).map((t) => t.label), [
      'Effectif',
      'Enseignants',
      'Dossiers à compléter',
      'Ancienneté moyenne',
    ]);
    expect(tiles(tester).map((t) => t.detail), [
      '2 femmes · 1 homme',
      '67 % · 1 hors enseignement',
      'pièces manquantes au dossier',
      'doyen : ÉLONGO · 16 ans',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chaque panneau ouvre la liste sur son seul critère, du bon '
      'nombre', (tester) async {
    final server = FakeHrStaffDashboard(rows);
    await pumpHrDashboard(tester, server: server);

    Future<void> open(
      String label,
      HrRosterQuery query,
      List<String> ids,
    ) async {
      await tester.tap(find.text("Vue d'ensemble"));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(label).first);
      await tester.tap(find.text(label).first);
      await tester.pumpAndSettle();
      expect(server.asked.last, (query, 0));
      expect(rosterIds(tester), ids);
    }

    await open(
      'Plus de 10 ans',
      const HrRosterQuery(seniority: HrSeniorityBand.overTen),
      ['c'],
    );
    expect(find.text('1 agent · Plus de 10 ans'), findsOneWidget);
    await open(
      'Administratif',
      const HrRosterQuery(category: HrCategoryKey.administrative),
      ['c'],
    );
    await open(
      'Voir le dossier à compléter',
      const HrRosterQuery(incompleteOnly: true),
      ['a'],
    );
    expect(find.text('Dossier incomplet'), findsOneWidget);
    await tester.tap(find.byTooltip('Retirer ce filtre'));
    await tester.pumpAndSettle();
    expect(rosterIds(tester), hasLength(3));
  });

  testWidgets('retoucher une tuile retire son filtre', (tester) async {
    final server = FakeHrStaffDashboard(rows);
    await pumpHrDashboard(tester, server: server);

    await tester.tap(find.text('Enseignants'));
    await tester.pumpAndSettle();
    expect(tiles(tester)[1].selected, isTrue);
    expect(rosterIds(tester), ['a', 'b']);

    await tester.tap(find.text('Enseignants'));
    await tester.pumpAndSettle();
    expect(tiles(tester)[1].selected, isFalse);
    expect(rosterIds(tester), hasLength(3));
  });

  testWidgets('sans réseau, les chiffres de la tablette se disent tels et ne '
      's\'impriment pas', (tester) async {
    final server = FakeHrStaffDashboard(rows)
      ..statsOverride = countedOnTablet(statsOf(rows));
    await pumpHrDashboard(tester, server: server);

    expect(find.textContaining('Sans réseau'), findsOneWidget);
    // Les pièces ne sont pas connues : ni tuile, ni panneau.
    expect(tiles(tester), hasLength(3));
    expect(find.text('Dossiers administratifs'), findsNothing);
    await showList(tester);
    expect(pdf(tester).onPressed, isNull);
  });

  testWidgets('la première page part triée par nom, sans critère', (
    tester,
  ) async {
    final server = FakeHrStaffDashboard(rows);
    await pumpHrDashboard(tester, server: server);
    await showList(tester);

    expect(server.asked, [(HrRosterQuery.none, 0)]);
    expect(rosterIds(tester), ['a', 'b', 'c']);
    expect(find.text('3 agents · tout le personnel'), findsOneWidget);
    expect(find.text('1–3 sur 3 agents'), findsOneWidget);
  });

  testWidgets('le dossier connu ouvre sa colonne', (tester) async {
    await pumpHrDashboard(tester, server: FakeHrStaffDashboard(rows));
    await showList(tester);
    expect(
      find.text('DOSSIER').evaluate().length +
          find.text('Dossier').evaluate().length,
      1,
    );
    expect(find.text('2/5'), findsOneWidget);

    await pumpHrDashboard(
      tester,
      server: FakeHrStaffDashboard([serverRow('b', lastName: 'MBUYI')]),
    );
    await showList(tester);
    expect(find.text('Dossier'), findsNothing);
  });

  testWidgets('rien en attente : pas de pastille au bandeau', (tester) async {
    await pumpHrDashboard(tester, server: FakeHrStaffDashboard(rows));
    expect(find.byType(KubaBannerPill), findsNothing);
  });

  testWidgets('une fiche hors ligne se dit au bandeau et marque sa ligne', (
    tester,
  ) async {
    await pumpHrDashboard(
      tester,
      server: FakeHrStaffDashboard(rows),
      local: snapshotOf([agent('a', syncState: RecordSyncState.pending)]),
    );
    expect(find.text('1 modification encore sur la tablette'), findsOneWidget);

    await showList(tester);
    expect(syncOf(tester, 'a'), RecordSyncState.pending);
    expect(syncOf(tester, 'b'), RecordSyncState.synced);
  });

  testWidgets('une catégorie du rail filtre la liste, « Tous » la rend', (
    tester,
  ) async {
    final server = FakeHrStaffDashboard(rows);
    await pumpHrDashboard(tester, server: server);
    await showList(tester);

    await tester.tap(find.text('Administratif').first);
    await tester.pumpAndSettle();
    expect(server.asked.last.$1.category, HrCategoryKey.administrative);
    expect(rosterIds(tester), ['c']);
    expect(find.text('1 agent · Administratif'), findsOneWidget);

    await tester.tap(find.text('Tous'));
    await tester.pumpAndSettle();
    expect(rosterIds(tester), hasLength(3));
  });

  testWidgets('la recherche part au serveur, de la première page', (
    tester,
  ) async {
    final server = FakeHrStaffDashboard(rows);
    await pumpHrDashboard(tester, server: server);
    await showList(tester);

    await tester.enterText(find.byType(EditableText).first, 'ruth');
    await tester.pump();
    await tester.pump();

    expect(server.asked.last, (const HrRosterQuery(text: 'ruth'), 0));
    expect(rosterIds(tester), ['b']);
  });

  testWidgets('l\'ordre choisi part au serveur', (tester) async {
    final server = FakeHrStaffDashboard([
      serverRow('m', lastName: 'ABEKA', entryDate: '2015-09-01'),
      serverRow('n', lastName: 'BOPE', entryDate: '2024-09-01'),
      serverRow('v', lastName: 'ZOLA', entryDate: '2001-09-01'),
    ]);
    await pumpHrDashboard(tester, server: server);
    await showList(tester);

    await tester.tap(find.text('Plus récents'));
    await tester.pumpAndSettle();

    expect(server.asked.last.$1.sort, HrRosterSort.newest);
    expect(server.asked.last.$2, 0);
    expect(rosterIds(tester), ['n', 'm', 'v']);

    await tester.tap(find.text('Nom'));
    await tester.pumpAndSettle();
    expect(server.asked.last.$1.sort, HrRosterSort.name);
    expect(rosterIds(tester), ['m', 'n', 'v']);
  });

  testWidgets('par ancienneté : la date absente en fin de liste', (
    tester,
  ) async {
    final server = FakeHrStaffDashboard([
      serverRow('r', lastName: 'RECENT', entryDate: '2024-09-01'),
      serverRow('x', lastName: 'SANS', entryDate: null, seniorityYears: null),
      serverRow('o', lastName: 'ANCIEN', entryDate: '2001-09-01'),
    ]);
    await pumpHrDashboard(tester, server: server);
    await showList(tester);

    await tester.tap(find.text('Plus anciens'));
    await tester.pumpAndSettle();

    expect(server.asked.last.$1.sort, HrRosterSort.oldest);
    expect(rosterIds(tester), ['o', 'r', 'x']);
  });

  testWidgets('sans ligne, le PDF est désactivé et « Tout afficher » vide', (
    tester,
  ) async {
    await pumpHrDashboard(tester, server: FakeHrStaffDashboard(rows));
    await showList(tester);

    await tester.enterText(find.byType(EditableText).first, 'introuvable');
    await tester.pump();
    await tester.pump();

    expect(find.text('Aucun agent ne correspond'), findsOneWidget);
    final pdf = tester.widget<EteeloExportButton>(
      find.byType(EteeloExportButton),
    );
    expect(pdf.onPressed, isNull);

    await tester.tap(find.text('Tout afficher'));
    await tester.pump();
    await tester.pump();
    expect(rosterIds(tester), hasLength(3));
  });

  testWidgets('le PDF reprend la question de la liste affichée', (
    tester,
  ) async {
    final server = FakeHrStaffDashboard(rows);
    await pumpHrDashboard(tester, server: server);
    await showList(tester);
    await tester.tap(find.bySemanticsLabel('Enseignant, 2'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(EteeloExportButton));
    await tester.pump();

    expect(server.printed, [
      const HrRosterQuery(category: HrCategoryKey.teacher),
    ]);
    // La durée minimale du bouton, puis « PDF prêt », se dénouent.
    await tester.pump(AppMotion.exportBusyMin);
    await tester.pump(AppMotion.exportDoneHold);
  });

  testWidgets('au-delà de 12 agents, la liste se lit page par page', (
    tester,
  ) async {
    final many = [
      for (var i = 0; i < 15; i++)
        serverRow('m$i', lastName: 'AGENT ${i.toString().padLeft(2, '0')}'),
    ];
    final server = FakeHrStaffDashboard(many);
    await pumpHrDashboard(tester, server: server, size: const Size(1280, 2400));
    await showList(tester);

    expect(rosterIds(tester), hasLength(12));
    expect(find.text('1–12 sur 15 agents'), findsOneWidget);

    await tester.tap(find.text('2').last);
    await tester.pumpAndSettle();

    expect(server.asked.last.$2, 1);
    expect(rosterIds(tester), hasLength(3));
    expect(find.text('13–15 sur 15 agents'), findsOneWidget);
  });

  testWidgets('hors ligne : l\'erreur réseau, pas des zéros', (tester) async {
    final server = FakeHrStaffDashboard(rows)
      ..failure = const NetworkFailure('Aucune connexion.');
    await pumpHrDashboard(tester, server: server);

    expect(find.byType(HrDashboardResultsErrorState), findsOneWidget);
    expect(find.text('Pas de connexion'), findsOneWidget);
    expect(find.text('Effectif'), findsNothing);
  });

  testWidgets('un sexe non renseigné se dit, la somme tient', (tester) async {
    await pumpHrDashboard(
      tester,
      server: FakeHrStaffDashboard([
        serverRow('a', sex: StaffSex.female),
        serverRow('b', sex: null),
      ]),
    );

    expect(find.text('1 femme · 0 homme · 1 non renseigné'), findsOneWidget);
  });

  testWidgets('un fichier vide propose d\'ajouter un agent', (tester) async {
    await pumpHrDashboard(tester, server: FakeHrStaffDashboard(const []));

    expect(find.text('Aucun agent dans le fichier'), findsOneWidget);
    expect(find.byType(BannerTile), findsNothing);
    expect(find.text('Ouvrir le fichier'), findsOneWidget);
  });

  testWidgets('vide pour le serveur, mais des agents en attente : ni « vide » '
      'ni « ajouter », qui inviterait au doublon', (tester) async {
    await pumpHrDashboard(
      tester,
      server: FakeHrStaffDashboard(const []),
      local: snapshotOf([agent('a', syncState: RecordSyncState.pending)]),
    );

    expect(find.byType(KubaBannerPill), findsOneWidget);
    expect(find.text('Rien encore sur le serveur'), findsOneWidget);
    expect(find.text('Aucun agent dans le fichier'), findsNothing);
    expect(find.text('Ajouter un agent'), findsNothing);
  });

  testWidgets('chiffres là, liste en panne : l\'erreur reste dans la carte', (
    tester,
  ) async {
    final server = FakeHrStaffDashboard(rows)
      ..membersFailure = const ServerFailure('500');
    await pumpHrDashboard(tester, server: server);
    await showList(tester);

    expect(find.text('Effectif'), findsOneWidget);
    expect(find.text('Le serveur n\'a pas répondu'), findsOneWidget);
    expect(
      tester
          .widget<EteeloExportButton>(find.byType(EteeloExportButton))
          .onPressed,
      isNull,
    );
  });

  testWidgets('une panne serveur se dit serveur, pas « cette tablette »', (
    tester,
  ) async {
    final server = FakeHrStaffDashboard(rows)
      ..failure = const ServerFailure('500');
    await pumpHrDashboard(tester, server: server);

    expect(find.text('Le serveur n\'a pas répondu'), findsWidgets);
    expect(find.textContaining('sur cette tablette'), findsNothing);
  });

  testWidgets(
    'fichier local illisible : aucune pastille ne prétend « à jour »',
    (tester) async {
      final source = MockStaffSnapshotSource();
      when(() => source.watch(any())).thenReturn(() {});
      when(() => source.pull()).thenAnswer((_) async {});
      when(() => source.read()).thenAnswer(
        (_) async =>
            const Left<Failure, StaffFileSnapshot>(StorageFailure('illisible')),
      );
      await pumpHrDashboard(
        tester,
        server: FakeHrStaffDashboard(rows),
        source: source,
      );
      await showList(tester);

      expect(rosterIds(tester), hasLength(3));
      // La légende de la carte garde ses pastilles ; aucune ligne n'en porte.
      expect(
        find.descendant(
          of: find.byType(HrRosterTable),
          matching: find.byType(RecordSyncDot),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(HrRosterTable),
          matching: find.byType(PersonAvatar),
        ),
        findsNWidgets(3),
      );
    },
  );

  testWidgets('un 429 sur le PDF : le bouton attend, désarmé, et le dit', (
    tester,
  ) async {
    final server = FakeHrStaffDashboard(rows)
      ..reportFailure = const TooManyRequestsFailure(
        retryAfter: Duration(seconds: 30),
      );
    await pumpHrDashboard(tester, server: server);
    await showList(tester);

    await tester.tap(find.byType(EteeloExportButton));
    await tester.pump();
    await tester.pump(AppMotion.exportBusyMin);
    await tester.pumpAndSettle();

    final waiting = find.widgetWithText(EteeloExportButton, 'Patientez…');
    expect(waiting, findsOneWidget);
    expect(tester.widget<EteeloExportButton>(waiting).onPressed, isNull);
    expect(
      find.text('Un document est déjà en préparation. Réessayez dans 30 s.'),
      findsOneWidget,
    );
    // L'attente court encore : elle s'achève avec le test.
    await tester.pump(const Duration(seconds: 31));
  });

  testWidgets('pendant la frappe, le PDF n\'imprime pas l\'ancienne liste', (
    tester,
  ) async {
    await pumpHrDashboard(
      tester,
      server: FakeHrStaffDashboard(rows),
      debounce: HrStaffMembersCubit.defaultDebounce,
    );
    await showList(tester);
    await tester.enterText(find.byType(EditableText).first, 'ruth');
    // L'état part d'abord, l'image suit.
    await tester.pump();
    await tester.pump();

    expect(
      tester
          .widget<EteeloExportButton>(find.byType(EteeloExportButton))
          .onPressed,
      isNull,
    );
    // La recherche part : le minuteur de frappe se dénoue.
    await tester.pump(HrStaffMembersCubit.defaultDebounce);
    await tester.pump();
  });

  testWidgets('un envoi achevé fait relire le serveur', (tester) async {
    var file = snapshotOf(const []);
    final source = MockStaffSnapshotSource();
    when(() => source.watch(any())).thenReturn(() {});
    when(() => source.pull()).thenAnswer((_) async {});
    when(() => source.read()).thenAnswer((_) async => Right(file));
    final server = FakeHrStaffDashboard(rows);
    final local = await pumpHrDashboard(tester, server: server, source: source);
    final statsBefore = server.statsCalls;
    final askedBefore = server.asked.length;

    // La fin d'un envoi réveille le fichier local, qui a changé.
    file = snapshotOf([agent('z')]);
    await local.refresh();
    await tester.pump();
    await tester.pump();

    expect(server.statsCalls, statsBefore + 1);
    expect(server.asked.length, askedBefore + 1);
  });

  testWidgets('une catégorie se pose aussi au lecteur d\'écran', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpHrDashboard(tester, server: FakeHrStaffDashboard(rows));

    // L'entrée des panneaux les tait tant qu'ils sont transparents.
    await tester.pumpAndSettle();
    tester.semantics.tap(
      find.semantics.byLabel('Administratif, 33 % du total, 1 agent'),
    );
    await tester.pumpAndSettle();

    expect(members(tester).state.query.category, HrCategoryKey.administrative);
    semantics.dispose();
  });
}

extension on HrStaffStats {
  /// Le doyen que le serveur désigne : Béatrice ÉLONGO, 16 ans.
  HrStaffStats get withDean => HrStaffStats(
    asOf: asOf,
    headcount: headcount,
    sexes: sexes,
    averageSeniority: averageSeniority,
    seniorityBase: seniorityBase,
    dean: const HrDean(
      staffMemberId: 'c',
      lastName: 'ÉLONGO',
      middleName: null,
      firstName: 'Béatrice',
      entryDate: '2010-09-01',
      years: 16,
    ),
    categories: categories,
    seniorityBands: seniorityBands,
    dossiers: dossiers,
  );
}

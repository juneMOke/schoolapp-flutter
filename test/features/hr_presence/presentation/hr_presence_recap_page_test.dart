import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/hr_presence/data/models/hr_attendance_recap_model.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_recap_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_skeleton.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_table.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/states/hr_presence_results_error_state.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../test_helpers/reference_formats.dart';
import '../data/hr_attendance_fixtures.dart' as fx;
import '../hr_presence_builders.dart';
import 'hr_presence_recap_harness.dart';

/// Les espaces insécables des montants, ramenées à l'espace du clavier.
Finder said(String text) => find.byWidgetPredicate((widget) {
  if (widget is! Text) return false;
  final shown = widget.data ?? widget.textSpan?.toPlainText() ?? '';
  return shown.replaceAll('\u00A0', ' ').contains(text);
});

Finder button(String label) => find.widgetWithText(KubaButton, label);

bool enabled(WidgetTester tester, Finder finder) =>
    tester.widget<KubaButton>(finder).onPressed != null;

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('l\'argent', () {
    testWidgets('l\'équation du bandeau, au centime, redite au total', (
      tester,
    ) async {
      await pumpRecap(tester);

      expect(said('890 \$'), findsNWidgets(2));
      // Bandeau, total, et la ligne de MWAMBA.
      expect(said('− 65,45 \$'), findsNWidgets(3));
      expect(said('824,55 \$'), findsNWidgets(2));
      expect(said('1 agent · 3 j non justifiés'), findsOneWidget);
      expect(said('taux de présence 92 %'), findsOneWidget);
      expect(said('3 j × 21,82 \$'), findsOneWidget);
      expect(said('20 h × 8 \$'), findsOneWidget);
      expect(said('payé à l’heure'), findsOneWidget);
    });

    testWidgets('la règle dit J et d\'où il vient', (tester) async {
      await pumpRecap(tester);
      expect(
        said('salaire de base ÷ 22 jours ouvrés (règle de la Paie)'),
        findsOneWidget,
      );
      // J n'est pas le nombre de jours de classe.
      expect(said('17 jours de classe à ce jour'), findsOneWidget);
    });

    testWidgets('deux devises : deux équations, deux totaux, jamais une somme '
        'ni une conversion', (tester) async {
      await pumpRecap(
        tester,
        answer: recapOf(
          withCdf: true,
          staff: [
            ...recapOf().staff,
            recapRow(
              'a-4',
              lastName: 'NGOYI',
              pay: const HrAttendanceRecapPay(
                currency: 'CDF',
                baseInCents: 50000000,
                grossInCents: 50000000,
                absenceDeductionInCents: 0,
                grossAfterAbsenceInCents: 50000000,
              ),
            ),
          ],
        ),
      );
      expect(find.text('À PAYER'), findsNWidgets(3));
      expect(said('824,55 \$'), findsNWidgets(2));
      expect(said('500 000 FC'), findsWidgets);
      expect(find.text('Total · 3 agents · USD'), findsOneWidget);
      expect(find.text('Total · 1 agent · CDF'), findsOneWidget);
      expect(said('aucune absence non justifiée'), findsOneWidget);
      // Un seul taux de présence pour le mois.
      expect(said('taux de présence 92 %'), findsOneWidget);
    });

    testWidgets('sans droit de paie : aucun montant nulle part', (
      tester,
    ) async {
      await pumpRecap(
        tester,
        answer: recapOf(
          withAmounts: false,
          unscored: 0,
          unjustifiedDays: const [
            HrAttendanceUnjustifiedDay(
              staffMemberId: 'a-1',
              date: '2026-10-02',
            ),
          ],
        ),
        permissions: [Perm.hrAttendanceRead.wire, Perm.hrAttendanceWrite.wire],
      );
      expect(said('\$'), findsNothing);
      expect(find.text('SALAIRE PRÉVU'), findsNothing);
      expect(find.text('HEURES PRESTÉES'), findsOneWidget);
      expect(find.text('Avec retenue'), findsNothing);
      expect(find.text('TAUX DE PRÉSENCE'), findsOneWidget);
      // On tranche quand même, sans dire un prix.
      expect(button('Retenir'), findsOneWidget);
    });

    testWidgets('un serveur d\'avant la paie au mois M : les heures, jamais un '
        'brut à 0', (tester) async {
      await pumpRecap(
        tester,
        answer: HrAttendanceRecapModel.fromJson(fx.recap(legacy: true)),
      );
      expect(find.text('HEURES PRESTÉES'), findsOneWidget);
      expect(said('160 \$'), findsWidgets);
      expect(find.text('0 \$'), findsNothing);
      expect(find.text('SALAIRES PRÉVUS'), findsNothing);
    });

    testWidgets('une école qui ne retient pas le dit, sans filtre', (
      tester,
    ) async {
      await pumpRecap(
        tester,
        answer: recapOf(
          absenceDeductionEnabled: false,
          unscored: 0,
          unjustifiedDays: recapAbsences,
        ),
      );
      expect(find.text('Avec retenue'), findsNothing);
      expect(said('retenue non activée dans la Paie'), findsOneWidget);
      expect(find.text('sans retenue'), findsWidgets);
      // « Confirmer », pas « Retenir » : rien ne sera retenu.
      expect(button('Confirmer'), findsNWidgets(2));
      expect(button('Retenir'), findsNothing);
      expect(said('salaire de base ÷'), findsNothing);
    });

    testWidgets('une paie validée : chiffres figés', (tester) async {
      await pumpRecap(
        tester,
        answer: recapOf(
          closed: true,
          payrollStatus: HrRecapPayrollStatus.validated,
        ),
      );
      expect(said('paie validée, chiffres figés'), findsOneWidget);
    });
  });

  group('la clôture', () {
    const days = [
      HrAttendanceUnscoredDay(date: '2026-10-02', staffCount: 2),
      HrAttendanceUnscoredDay(date: '2026-10-05', staffCount: 4),
    ];

    testWidgets('un jour non pointé ouvre son registre', (tester) async {
      String? went;
      final harness = await pumpRecap(
        tester,
        answer: recapOf(unscoredDays: days),
        app: (screen) => MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          routerConfig: GoRouter(
            initialLocation: '/recap',
            routes: [
              GoRoute(path: '/recap', builder: (_, _) => screen),
              GoRoute(
                path: '/:rest(.*)',
                builder: (_, state) {
                  went = state.uri.toString();
                  return const SizedBox();
                },
              ),
            ],
          ),
        ),
      );
      expect(harness.cubit.state.recap, isNotNull);
      expect(said('6 jours-agent non pointés'), findsOneWidget);
      await press(tester, button('ven. 2 · 2 agents'));
      expect(went, endsWith('rh-presences-registre?jour=2026-10-02'));
    });

    testWidgets('avant le dernier jour de classe : fermée, la date écrite une '
        'seule fois', (tester) async {
      await pumpRecap(
        tester,
        answer: recapOf(unscored: 0, closableFrom: '2026-10-30'),
      );
      expect(said('vendredi 30 octobre 2026'), findsOneWidget);
      expect(enabled(tester, button('Clôturer et transmettre')), isFalse);
    });

    testWidgets('« Retenir » garde le choix, sans changer un montant', (
      tester,
    ) async {
      final h = await pumpRecap(
        tester,
        answer: recapOf(
          unscored: 0,
          closable: true,
          unjustifiedDays: recapAbsences,
        ),
      );
      expect(
        said('Absent vendredi 2 octobre 2026 · − 21,82 \$ si retenue'),
        findsOneWidget,
      );
      expect(enabled(tester, button('Clôturer et transmettre')), isFalse);

      await press(tester, button('Retenir').first);
      expect(find.text('Retenue confirmée'), findsOneWidget);
      expect(button('Retenir'), findsOneWidget);
      expect(said('824,55 \$'), findsNWidgets(2));
      verify(
        () => h.retentions.retain('school-1', [
          (staffMemberId: 'a-1', day: '2026-10-02'),
        ], nowMs: any(named: 'nowMs')),
      ).called(1);
      verifyNever(() => h.commands.closeMonth(any()));

      // La dernière tranchée, l'étape 3 s'ouvre avec son bouton.
      await press(tester, button('Retenir'));
      expect(said('2 retenues confirmées'), findsWidgets);
      expect(said('Clôturer fige les pointages du mois'), findsOneWidget);
      expect(enabled(tester, button('Clôturer et transmettre')), isTrue);
    });

    testWidgets('« Retenir les 2 » d\'un seul geste', (tester) async {
      final h = await pumpRecap(
        tester,
        answer: recapOf(unscored: 0, unjustifiedDays: recapAbsences),
      );
      await press(tester, find.text('Retenir les 2'));
      verify(
        () => h.retentions.retain('school-1', [
          (staffMemberId: 'a-1', day: '2026-10-02'),
          (staffMemberId: 'a-3', day: '2026-10-05'),
        ], nowMs: any(named: 'nowMs')),
      ).called(1);
    });

    testWidgets('un samedi se tranche aussi, et le dit', (tester) async {
      await pumpRecap(
        tester,
        answer: recapOf(
          unscored: 0,
          unjustifiedDays: const [
            HrAttendanceUnjustifiedDay(
              staffMemberId: 'a-1',
              date: '2026-10-03',
              currency: 'USD',
              deductionInCents: 2182,
              classDay: false,
            ),
          ],
        ),
      );
      expect(said('samedi ou jour fermé'), findsOneWidget);
      expect(button('Retenir'), findsOneWidget);
    });

    testWidgets('un vacataire à l\'heure : rien à retenir, on confirme', (
      tester,
    ) async {
      await pumpRecap(
        tester,
        answer: recapOf(
          unscored: 0,
          unjustifiedDays: const [
            HrAttendanceUnjustifiedDay(
              staffMemberId: 'a-2',
              date: '2026-10-02',
            ),
          ],
        ),
      );
      expect(said('rien à retenir'), findsOneWidget);
      expect(button('Confirmer'), findsOneWidget);
    });

    testWidgets('clore avec des jours non pointés : leur nombre se confirme, '
        'jamais coché d\'avance', (tester) async {
      final h = await pumpRecap(
        tester,
        answer: recapOf(closable: true, unscoredDays: days),
      );
      await press(tester, button('Clôturer et transmettre'));

      expect(find.text('Transmettre octobre 2026 à la Paie ?'), findsOneWidget);
      expect(
        said('6 jours-agent non pointés seront comptés présents'),
        findsOneWidget,
      );
      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isFalse,
      );
      expect(enabled(tester, button('Clôturer')), isFalse);

      await press(tester, find.byType(CheckboxListTile));
      expect(enabled(tester, button('Clôturer')), isTrue);
      await tester.tap(button('Clôturer'));
      await tester.pump();
      expect(find.text('Verrouillage du mois…'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      expect(find.text('Mois clôturé'), findsNWidgets(2));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      verify(() => h.commands.closeMonth('2026-10')).called(1);
      expect(
        find.text('Octobre 2026 clôturé · Envoi à la Paie en cours'),
        findsOneWidget,
      );
    });

    testWidgets('la confirmation montre l\'équation et les faits du mois', (
      tester,
    ) async {
      final h = await pumpRecap(
        tester,
        answer: recapOf(closable: true, unscored: 0),
      );
      await press(tester, button('Clôturer et transmettre'));
      expect(said('20 h de vacation · 368 \$'), findsOneWidget);
      expect(said('11 absences non justifiées'), findsOneWidget);
      expect(said('de 1 agent dans le Livre de paie'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNothing);
      await press(tester, button('Annuler'));
      verifyNever(() => h.commands.closeMonth(any()));
    });

    group('clore avant la fin du mois civil', () {
      Future<void> ask(
        WidgetTester tester, {
        required String month,
        required DateTime now,
        bool hourly = true,
      }) async {
        await pumpRecap(
          tester,
          now: now,
          answer: recapOf(
            month: month,
            closable: true,
            unscored: 0,
            staff: [
              for (final row in recapOf().staff)
                if (hourly || !row.agent.isHourly) row,
            ],
          ),
        );
        await press(tester, button('Clôturer et transmettre'));
        expect(said('à la Paie ?'), findsOneWidget);
      }

      testWidgets('30 octobre, avec un vacataire à l\'heure : le dire', (
        tester,
      ) async {
        await ask(tester, month: '2026-10', now: DateTime(2026, 10, 30, 10));
        expect(
          said('après le vendredi 30 ne pourront plus être pointées'),
          findsOneWidget,
        );
        expect(said('rouvert tant que sa paie n’est pas validée'), findsOne);
        expect(enabled(tester, button('Clôturer')), isTrue);
      });

      testWidgets('30 octobre, sans vacataire à l\'heure : rien', (
        tester,
      ) async {
        await ask(
          tester,
          month: '2026-10',
          now: DateTime(2026, 10, 30, 10),
          hourly: false,
        );
        expect(said('ne pourront plus être pointées'), findsNothing);
      });

      testWidgets('30 septembre, dernier jour du mois : rien', (tester) async {
        await ask(tester, month: '2026-09', now: DateTime(2026, 9, 30, 10));
        expect(said('ne pourront plus être pointées'), findsNothing);
      });
    });

    testWidgets('clore exige `manage` ET `write`', (tester) async {
      for (final held in [Perm.hrAttendanceManage, Perm.hrAttendanceWrite]) {
        await pumpRecap(
          tester,
          answer: recapOf(closable: true, unscored: 0),
          permissions: [Perm.hrAttendanceRead.wire, held.wire],
        );
        expect(button('Clôturer et transmettre'), findsNothing);
        expect(find.text('Réservé à la direction'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('clos ici, hors ligne : en attente du réseau', (tester) async {
      await pumpRecap(
        tester,
        offline: true,
        answer: recapOf(source: HrPresenceSource.tablet),
        lock: recapLock(locked: true, sync: RecordSyncState.pending),
      );
      expect(find.text('Clôturé, en attente du réseau'), findsOneWidget);
      expect(find.text('En attente d’envoi'), findsOneWidget);
      expect(said('Ouvrir la paie'), findsNothing);
      expect(said('chiffres calculés sur cette tablette'), findsOneWidget);
    });

    testWidgets('clos ici, en ligne : l\'envoi est en cours', (tester) async {
      await pumpRecap(
        tester,
        lock: recapLock(locked: true, sync: RecordSyncState.pending),
      );
      expect(find.text('Envoi à la Paie…'), findsOneWidget);
    });

    testWidgets('reçu : transmis, et la paie s\'ouvre pour qui la lit', (
      tester,
    ) async {
      await pumpRecap(tester, answer: recapOf(closed: true));
      expect(find.text('Mois clôturé et transmis à la Paie'), findsOneWidget);
      expect(find.text('Ouvrir la paie de octobre 2026'), findsOneWidget);
      expect(said('par Mme la Directrice · 65,45 \$ de retenues'), findsOne);
      expect(said('4 étapes sur 4'), findsOneWidget);
      expect(button('Clôturer et transmettre'), findsNothing);
    });

    testWidgets('l\'envoi refusé se retente', (tester) async {
      final h = await pumpRecap(
        tester,
        answer: recapOf(closable: true, unscored: 0),
        lock: recapLock(locked: false, sync: RecordSyncState.failed),
      );
      expect(find.text('L’envoi à la Paie a échoué'), findsOneWidget);
      await press(tester, button('Réessayer'));
      await tester.tap(button('Clôturer'));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      verify(() => h.commands.closeMonth('2026-10')).called(1);
    });

    testWidgets('un refus de droit ne propose jamais de réessayer', (
      tester,
    ) async {
      await pumpRecap(
        tester,
        answer: recapOf(closable: true, unscored: 0),
        lock: recapLock(
          locked: false,
          sync: RecordSyncState.failed,
          code: 'HTTP_403',
        ),
      );
      expect(said('n’a pas le droit de clore'), findsOneWidget);
      expect(button('Réessayer'), findsNothing);
    });
  });

  group('la réouverture', () {
    testWidgets('la direction rouvre, motif à l\'appui', (tester) async {
      final h = await pumpRecap(
        tester,
        answer: recapOf(closed: true, reopenable: true),
      );
      await press(tester, button('Rouvrir le mois'));
      await tester.enterText(find.byType(TextField).last, 'Justificatif reçu');
      await tester.tap(find.text('Rouvrir le mois').last);
      await tester.pumpAndSettle();
      verify(
        () => h.commands.reopenMonth('2026-10', 'Justificatif reçu'),
      ).called(1);
    });

    testWidgets('sans le droit, ou paie validée : rien n\'est proposé', (
      tester,
    ) async {
      await pumpRecap(
        tester,
        answer: recapOf(closed: true, reopenable: true),
        permissions: [
          Perm.hrAttendanceRead.wire,
          Perm.hrAttendanceWrite.wire,
          Perm.hrAttendanceManage.wire,
        ],
      );
      expect(button('Rouvrir le mois'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await pumpRecap(tester, answer: recapOf(closed: true));
      expect(button('Rouvrir le mois'), findsNothing);
    });

    testWidgets('rouvert ici : les étapes repartent, on peut reclore', (
      tester,
    ) async {
      await pumpRecap(
        tester,
        offline: true,
        answer: recapOf(
          closable: true,
          unscored: 0,
          source: HrPresenceSource.tablet,
        ),
        lock: recapLock(locked: false, sync: RecordSyncState.pending),
      );
      expect(said('Réouverture enregistrée'), findsOneWidget);
      expect(enabled(tester, button('Clôturer et transmettre')), isTrue);
    });

    testWidgets('réouverture refusée, paie validée : dit sans inviter à '
        'recommencer', (tester) async {
      await pumpRecap(
        tester,
        answer: recapOf(closed: true),
        lock: recapLock(
          locked: true,
          sync: RecordSyncState.failed,
          code: 'PAYROLL_ALREADY_VALIDATED',
        ),
      );
      expect(said('la paie de ce mois est validée'), findsOneWidget);
      expect(said('recommencez'), findsNothing);
    });
  });

  group('le tableau', () {
    testWidgets('« Avec retenue » et le contrat filtrent, le total s\'efface', (
      tester,
    ) async {
      await pumpRecap(tester);
      expect(said('Total · 3 agents'), findsOneWidget);
      await press(tester, find.text('Avec retenue'));
      expect(said('MWAMBA Clarisse'), findsOneWidget);
      expect(said('KALALA Didier'), findsNothing);
      expect(said('Total ·'), findsNothing);

      // Aucun vacataire retenu : on le dit, et on en sort.
      await press(tester, find.text('Vacataires'));
      expect(find.text('Aucun agent trouvé'), findsOneWidget);
      await press(tester, find.text('Tout afficher'));
      expect(said('Total · 3 agents'), findsOneWidget);
    });

    testWidgets('une ligne ouvre la fenêtre, dans l\'ordre du tableau ; une '
        'justification fait relire', (tester) async {
      HrPresenceAgentWindowRequest? asked;
      final h = await pumpRecap(
        tester,
        openWindow: (context, request) async {
          asked = request;
          return true;
        },
      );
      await press(tester, said('KALALA Didier'));
      expect(asked!.staffMemberId, 'a-2');
      expect(asked!.month, '2026-10');
      expect(asked!.order, ['a-1', 'a-2', 'a-3']);
      expect(h.cubit.state.openAgentId, isNull);
      verify(() => h.recap('2026-10')).called(2);
    });

    testWidgets('la pastille dit l\'agent dont un pointage attend l\'envoi', (
      tester,
    ) async {
      await pumpRecap(tester, unsynced: {'a-1': 1});
      expect(find.text('Sur la tablette'), findsOneWidget);
    });
  });

  testWidgets('l\'adresse porte le mois, les filtres et l\'agent', (
    tester,
  ) async {
    HrPresenceAgentWindowRequest? asked;
    late GoRouter router;
    final h = await pumpRecap(
      tester,
      openWindow: (context, request) async {
        asked = request;
        return false;
      },
      app: (screen) => MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        routerConfig: router = GoRouter(
          initialLocation:
              '/recap?mois=2026-09&contrat=permanent&retenue=1&agent=a-1',
          routes: [GoRoute(path: '/recap', builder: (_, _) => screen)],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(h.cubit.state.month, '2026-09');
    expect(h.cubit.state.deductedOnly, isTrue);
    expect(asked?.staffMemberId, 'a-1');
    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      '/recap?mois=2026-09&contrat=permanent&retenue=1',
    );
  });

  group('les états', () {
    testWidgets('chargement : le mois reste, les lignes en fantômes', (
      tester,
    ) async {
      final h = await pumpRecap(tester);
      h.cubit.emit(
        h.cubit.state.copyWith(
          status: HrPresenceRecapStatus.loading,
          recap: null,
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(RecapSkeleton), findsOneWidget);
      expect(find.text('ABSENCES · RETARDS'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Chargement du récapitulatif')),
        findsOneWidget,
      );
      expect(find.text('Octobre 2026'), findsOneWidget);
      expect(find.text('Clôture du mois'), findsNothing);
    });

    testWidgets('un mois sans classe : rien à transmettre', (tester) async {
      await pumpRecap(tester, answer: recapOf(classDays: 0, staff: const []));
      expect(said('Vacances — octobre 2026'), findsOneWidget);
      expect(said('0 jour de classe'), findsOneWidget);
      expect(find.text('Clôture du mois'), findsNothing);
    });

    testWidgets('une école sans agent : ouvrir le fichier, rien à clore', (
      tester,
    ) async {
      await pumpRecap(tester, answer: recapOf(staff: const []));
      expect(find.text('Clôture du mois'), findsNothing);
      expect(find.byType(RecapTable), findsNothing);
    });

    for (final (name, failure, retry) in [
      ('réseau', const NetworkFailure('x'), true),
      ('401', const InvalidCredentialsFailure('x'), false),
      ('403', const UnauthorizedFailure('x'), false),
      ('500', const ServerFailure('x'), true),
    ]) {
      testWidgets('erreur $name', (tester) async {
        await pumpRecap(tester, failure: failure);
        expect(find.byType(HrPresenceResultsErrorState), findsOneWidget);
        expect(find.text('Octobre 2026'), findsOneWidget);
        expect(find.text('Clôture du mois'), findsNothing);
        expect(
          find.textContaining('Réessayer'),
          retry ? findsWidgets : findsNothing,
        );
      });
    }
  });

  group('la barre du téléphone', () {
    const phone = Size(360, 740);

    testWidgets('à trancher, puis prêt, puis plus rien', (tester) async {
      await pumpRecap(
        tester,
        size: phone,
        answer: recapOf(
          unscored: 0,
          closable: true,
          unjustifiedDays: recapAbsences,
        ),
      );
      expect(find.text('2 absences à trancher'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Retenir les 2').last);
      await tester.pumpAndSettle();
      expect(said('Prêt à clôturer · 824,55 \$ à payer'), findsOneWidget);
    });

    testWidgets('la date possible tient en entier', (tester) async {
      await pumpRecap(
        tester,
        size: phone,
        answer: recapOf(unscored: 0, closableFrom: '2026-10-30'),
      );
      final bar = find.text('Clôture possible le vendredi 30 octobre 2026');
      expect(bar, findsOneWidget);
      expect(tester.widget<Text>(bar).overflow, isNull);
    });

    testWidgets('un mois clos n\'attend plus rien', (tester) async {
      await pumpRecap(tester, size: phone, answer: recapOf(closed: true));
      expect(said('à trancher'), findsNothing);
      expect(said('Prêt à clôturer'), findsNothing);
    });
  });

  testAtReferenceFormats('à trancher, deux devises', (tester, format) async {
    await pumpRecap(
      tester,
      size: null,
      unsynced: {'a-1': 3},
      answer: recapOf(
        withCdf: true,
        closable: true,
        unscored: 0,
        unjustifiedDays: recapAbsences,
      ),
    );
    expect(find.byType(RecapTable), findsOneWidget);
  });

  testAtReferenceFormats('de gros montants en francs, retenue comprise', (
    tester,
    format,
  ) async {
    const pay = HrAttendanceRecapPay(
      currency: 'CDF',
      baseInCents: 12345678900,
      grossInCents: 12345678900,
      dailyRateInCents: 561167223,
      absenceDeductionInCents: 561167223,
      grossAfterAbsenceInCents: 11784511677,
    );
    await pumpRecap(
      tester,
      size: null,
      answer: HrAttendanceRecap(
        month: '2026-10',
        classDays: 17,
        toDate: true,
        closed: false,
        closable: true,
        absenceDeductionEnabled: true,
        workingDays: 22,
        unscored: 0,
        staff: [recapRow('c', lastName: 'CIZA', unjustified: 1, pay: pay)],
        totals: const HrAttendanceRecapTotals(
          presenceRatePct: 95,
          workedMinutes: 0,
          unjustifiedAbsences: 1,
          lateMinutes: 0,
          amounts: [
            HrAttendanceRecapAmount(
              currency: 'CDF',
              grossInCents: 12345678900,
              absenceDeductionInCents: 561167223,
              grossAfterAbsenceInCents: 11784511677,
            ),
          ],
        ),
      ),
    );
    expect(find.byType(RecapTable), findsOneWidget);
  });

  testAtReferenceFormats('étape 1, jours à compléter', (tester, format) async {
    await pumpRecap(
      tester,
      size: null,
      answer: recapOf(
        unscoredDays: const [
          HrAttendanceUnscoredDay(date: '2026-10-02', staffCount: 6),
        ],
      ),
    );
    expect(find.text('Clôture du mois'), findsOneWidget);
  });

  testAtReferenceFormats('clos et transmis', (tester, format) async {
    await pumpRecap(
      tester,
      size: null,
      answer: recapOf(closed: true, reopenable: true),
    );
    expect(find.text('Mois clôturé et transmis à la Paie'), findsOneWidget);
  });

  testAtReferenceFormats('la confirmation', (tester, format) async {
    await pumpRecap(
      tester,
      size: null,
      answer: recapOf(closable: true, withCdf: true),
    );
    await press(tester, button('Clôturer et transmettre').first);
    expect(find.text('Transmettre octobre 2026 à la Paie ?'), findsOneWidget);
  });

  test('les noms de l\'adresse ne changent pas', () {
    expect(HrPresenceRecapPage.monthParam, 'mois');
    expect(HrPresenceRecapPage.contractParam, 'contrat');
    expect(HrPresenceRecapPage.deductedParam, 'retenue');
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_dashboard.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/day_column.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

import '../hr_presence_builders.dart';
import 'hr_presence_dashboard_harness.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(
      const SubMenuItemSelected(menuId: '', subMenuId: '', title: ''),
    );
  });

  String openedMenu(HrPresenceDashboardHarness h) =>
      (verify(() => h.navigation.add(captureAny())).captured.last
              as SubMenuItemSelected)
          .subMenuId;

  Future<void> showAgents(WidgetTester tester) async {
    await tester.tap(find.text('Assiduité par agent'));
    await tester.pumpAndSettle();
  }

  group('les tuiles', () {
    testWidgets('disent la période et mènent au bon endroit', (tester) async {
      final h = await pumpHrPresenceDashboard(
        tester,
        server: FakeHrAttendanceStats(dashboardOf(kpis: kpisOf(unscored: 6))),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Pointage du personnel · Ce mois · octobre 2026 · '
          '17 jours de classe',
        ),
        findsOneWidget,
      );
      expect(
        find.text('sur 20 jours-agent pointés · 6 non pointés'),
        findsOneWidget,
      );
      expect(find.text('31 min · ponctualité 89 %'), findsOneWidget);
      expect(find.text('ni présence ni absence · à compléter'), findsOneWidget);

      await tester.tap(find.text('Jours-agent non pointés'));
      expect(openedMenu(h), MenuConstants.hrPresenceRegisterId);
      await tester.tap(find.text('Absences non justifiées'));
      expect(openedMenu(h), MenuConstants.hrPresenceRecapId);
      await tester.tap(find.text('Retards'));
      await tester.pumpAndSettle();
      expect(find.text('Chercher un agent…'), findsOneWidget);
    });

    testWidgets('la quatrième reste « non pointés » à zéro', (tester) async {
      await pumpHrPresenceDashboard(tester);
      await tester.pumpAndSettle();

      expect(find.text('Jours-agent non pointés'), findsOneWidget);
      expect(find.text('tout est pointé'), findsOneWidget);
    });
  });

  testWidgets('la tuile des non-pointés ouvre le premier jour incomplet', (
    tester,
  ) async {
    final h = await pumpHrPresenceDashboard(
      tester,
      location: '/rh-presences/tableau',
      server: FakeHrAttendanceStats(
        dashboardOf(
          kpis: kpisOf(unscored: 3),
          series: [
            barOf('2026-10-21', rate: 86),
            barOf('2026-10-22', rate: 100, unscored: 1),
            barOf('2026-10-23', rate: null, unscored: 2),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Jours-agent non pointés'));
    await tester.pumpAndSettle();
    expect(h.address, endsWith('?jour=2026-10-22'));
  });

  testWidgets('un jour ouvre son registre, par son adresse', (tester) async {
    final h = await pumpHrPresenceDashboard(
      tester,
      location: '/rh-presences/tableau',
    );
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel(
        'mercredi 21 octobre 2026 · 8 à l’heure · 0 en retard · 2 absents · '
        '0 non pointé',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byType(DayColumn).first);
    await tester.pumpAndSettle();
    expect(h.address, endsWith('?jour=2026-10-21'));
  });

  testWidgets('au-delà de 31 jours, mois par mois : une colonne n\'ouvre '
      'rien', (tester) async {
    await pumpHrPresenceDashboard(
      tester,
      server: FakeHrAttendanceStats(
        dashboardOf(
          granularity: HrAttendanceGranularity.month,
          series: [barOf('2026-09', rate: 95), barOf('2026-10', rate: 91)],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Présence mois par mois'), findsOneWidget);
    expect(find.text('sept.'), findsOneWidget);
    expect(find.text('Calendrier de présence'), findsNothing);
    expect(
      tester.widget<DayColumn>(find.byType(DayColumn).first).onTap,
      isNull,
    );
  });

  group('Assiduité par agent', () {
    testWidgets('garde l\'ordre reçu ; la recherche ignore casse et accents', (
      tester,
    ) async {
      await pumpHrPresenceDashboard(tester);
      await tester.pumpAndSettle();
      await showAgents(tester);

      final names = ['MWAMBA Clarisse', 'KALALA Didier', 'MAYALA Ruth'];
      final tops = [for (final n in names) tester.getTopLeft(find.text(n)).dy];
      expect(tops, [...tops]..sort());

      await tester.enterText(find.byType(TextField).first, 'zzz');
      // La saisie attend une pause avant de filtrer.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Rien pour « zzz ».'), findsOneWidget);
      await tester.tap(find.text('Tout afficher'));
      await tester.pumpAndSettle();
      expect(find.text('KALALA Didier'), findsOneWidget);
    });

    testWidgets('dix agents par page ; chercher revient à la première', (
      tester,
    ) async {
      await pumpHrPresenceDashboard(
        tester,
        server: FakeHrAttendanceStats(
          dashboardOf(
            staffCount: 14,
            staff: [
              for (var i = 1; i <= 14; i++) staffRow('$i', lastName: 'AGENT$i'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await showAgents(tester);

      expect(find.text('1–10 sur 14 agents'), findsOneWidget);
      await tester.tap(find.text('2').last);
      await tester.pumpAndSettle();
      expect(find.text('AGENT14'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'agent');
      // La saisie attend une pause avant de filtrer.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('AGENT1'), findsOneWidget);
    });

    testWidgets('le PDF reprend la fenêtre et la recherche', (tester) async {
      final h = await pumpHrPresenceDashboard(tester);
      await tester.pumpAndSettle();
      await showAgents(tester);
      await tester.enterText(find.byType(TextField).first, 'kalala');
      // La saisie attend une pause avant de filtrer.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.text('PDF'));
      // La visionneuse anime son chargement : pas de `pumpAndSettle`.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(h.server.printed.single, (
        DashboardWindow(from: DateTime(2026, 10), to: DateTime(2026, 10, 23)),
        'kalala',
      ));
      expect(find.byType(EteeloDocumentViewerView), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('chiffres de la tablette : annoncés, et pas de PDF', (
      tester,
    ) async {
      final h = await pumpHrPresenceDashboard(
        tester,
        unsynced: 4,
        server: FakeHrAttendanceStats(
          dashboardOf(source: HrPresenceSource.tablet),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Chiffres calculés par la tablette'),
        findsOneWidget,
      );
      await showAgents(tester);
      await tester.tap(find.text('PDF'), warnIfMissed: false);
      await tester.pump();
      expect(h.server.printed, isEmpty);
    });
  });

  group('la fenêtre d\'un agent', () {
    testWidgets('reçoit le mois de fin, l\'ordre de la liste ; une '
        'justification fait relire', (tester) async {
      final h = await pumpHrPresenceDashboard(
        tester,
        openAgent: (_, _) async => true,
      );
      await tester.pumpAndSettle();
      await showAgents(tester);
      final asked = h.server.asked.length;

      await tester.tap(find.text('KALALA Didier'));
      await tester.pumpAndSettle();

      final request = h.opened.single;
      expect(request.staffMemberId, 'a-2');
      expect(request.month, '2026-10');
      expect(request.order, ['a-1', 'a-2', 'a-3']);
      expect(h.server.asked.length, asked + 1);
    });

    testWidgets('l\'adresse suit l\'agent ouvert, et le rouvre', (
      tester,
    ) async {
      final closing = Completer<bool>();
      final h = await pumpHrPresenceDashboard(
        tester,
        location: '/rh-presences/tableau?vue=agents&agent=a-3',
        openAgent: (_, _) => closing.future,
      );
      await tester.pumpAndSettle();
      expect(h.opened.single.staffMemberId, 'a-3');
      expect(h.address, contains('agent=a-3'));

      h.opened.single.onAgentChanged!('a-1');
      await tester.pumpAndSettle();
      expect(h.address, contains('agent=a-1'));
      expect(h.opened, hasLength(1));

      closing.complete(false);
      await tester.pumpAndSettle();
      expect(h.address, '/rh-presences/tableau?vue=agents');
    });

    Future<bool> window(
      BuildContext context,
      HrPresenceAgentWindowRequest request,
    ) async {
      await showDialog<void>(
        context: context,
        builder: (_) => Text('fenêtre de ${request.staffMemberId}'),
      );
      return false;
    }

    testWidgets('Précédent ferme la fenêtre posée sur la coquille ; un autre '
        'agent dans l\'adresse la remplace', (tester) async {
      const list = '/rh-presences/tableau?vue=agents';
      final h = await pumpHrPresenceDashboard(
        tester,
        location: '$list&agent=a-3',
        openAgent: window,
      );
      await tester.pumpAndSettle();
      expect(find.text('fenêtre de a-3'), findsOneWidget);

      h.router!.go('$list&agent=a-1');
      await tester.pumpAndSettle();
      expect(find.text('fenêtre de a-3'), findsNothing);
      expect(find.text('fenêtre de a-1'), findsOneWidget);
      expect(h.address, '$list&agent=a-1');

      h.router!.go(list);
      await tester.pumpAndSettle();
      expect(find.textContaining('fenêtre de'), findsNothing);
      expect(find.text('Assiduité par agent'), findsWidgets);
      expect(h.address, list);
      expect(h.opened, hasLength(2));
    });

    testWidgets('ouverte sur un autre mois, l\'adresse le porte', (
      tester,
    ) async {
      final h = await pumpHrPresenceDashboard(
        tester,
        location: '/rh-presences/tableau?agent=a-3&mois=2026-09',
        openAgent: window,
      );
      await tester.pumpAndSettle();
      expect(h.opened.single.month, '2026-09');
      expect(h.address, '/rh-presences/tableau?agent=a-3&mois=2026-09');
    });

    testWidgets('l\'écran quitté emporte sa fenêtre', (tester) async {
      final h = await pumpHrPresenceDashboard(
        tester,
        location: '/rh-presences/tableau?agent=a-3',
        openAgent: window,
      );
      await tester.pumpAndSettle();
      h.router!.go(
        AppRoutesNames.homeSubMenuPath(MenuConstants.hrPresenceRegisterId),
      );
      await tester.pumpAndSettle();
      expect(find.text('registre'), findsOneWidget);
      expect(find.textContaining('fenêtre de'), findsNothing);
    });
  });

  group('les droits et les états', () {
    testWidgets('en lecture seule : pas de « Pointer »', (tester) async {
      await pumpHrPresenceDashboard(
        tester,
        permissions: [Perm.hrAttendanceRead.wire],
      );
      await tester.pumpAndSettle();
      expect(find.text('Pointer'), findsNothing);
      expect(find.text('Registre'), findsOneWidget);
    });

    testWidgets('fichier vide : le bandeau nu et le chemin du fichier', (
      tester,
    ) async {
      final h = await pumpHrPresenceDashboard(
        tester,
        register: registerOf(members: const []),
        server: FakeHrAttendanceStats(
          dashboardOf(staffCount: 0, staff: const [], series: const []),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aucun agent à pointer'), findsOneWidget);
      expect(find.text('Ce mois'), findsNothing);
      await tester.tap(find.text('Ouvrir le fichier du personnel'));
      expect(openedMenu(h), MenuConstants.hrPersonnelFileId);
    });

    testWidgets('aucun jour de classe : « Ce matin » et la période restent', (
      tester,
    ) async {
      await pumpHrPresenceDashboard(
        tester,
        server: FakeHrAttendanceStats(
          dashboardOf(classDays: 0, series: const [], staff: const []),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Aucun jour de classe sur cette période'),
        findsOneWidget,
      );
      expect(find.text('Taux de présence'), findsNothing);
      expect(find.text('Ce matin'), findsOneWidget);
      expect(find.text('Cette semaine'), findsOneWidget);
    });

    for (final (failure, retry) in <(Failure, bool)>[
      (const NetworkFailure('hors ligne'), true),
      (const ServerFailure('500'), true),
      (const InvalidCredentialsFailure('401'), false),
      (const UnauthorizedFailure('403'), false),
    ]) {
      testWidgets('un premier échec ${failure.runtimeType} : l\'erreur '
          'seule', (tester) async {
        final server = FakeHrAttendanceStats(dashboardOf())..failure = failure;
        await pumpHrPresenceDashboard(tester, server: server);
        await tester.pumpAndSettle();

        expect(find.byType(EteeloErrorResult), findsOneWidget);
        expect(find.text('Ce mois'), findsNothing);
        expect(find.text('Réessayer'), retry ? findsOneWidget : findsNothing);
        if (!retry) return;
        server.failure = null;
        await tester.tap(find.text('Réessayer'));
        await tester.pumpAndSettle();
        expect(find.text('Taux de présence'), findsOneWidget);
      });
    }

    testWidgets('un échec après l\'ouverture garde la période et « Ce '
        'matin »', (tester) async {
      final h = await pumpHrPresenceDashboard(tester);
      await tester.pumpAndSettle();
      h.server.failure = const ServerFailure('500');
      await tester.tap(find.text('Cette semaine'));
      await tester.pumpAndSettle();

      expect(find.byType(EteeloErrorResult), findsOneWidget);
      expect(find.text('Ce mois'), findsOneWidget);
      expect(find.text('Ce matin'), findsOneWidget);
      expect(find.text('Taux de présence'), findsNothing);
    });

    testWidgets('changer de période ne touche pas « Ce matin »', (
      tester,
    ) async {
      final h = await pumpHrPresenceDashboard(
        tester,
        register: registerOf(
          marks: {'a-2': markOf('a-2', PresenceStatus.present, at: '07:20')},
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('/ 3 arrivés'), findsOneWidget);
      h.server.answer = dashboardOf(kpis: kpisOf(rate: 44));
      await tester.tap(find.text('Cette semaine'));
      await tester.pumpAndSettle();
      expect(find.text('44 %'), findsOneWidget);
      expect(find.text('/ 3 arrivés'), findsOneWidget);
    });
  });

  group('l\'adresse', () {
    testWidgets('la période et l\'onglet s\'inscrivent ; les défauts la '
        'rendent nue', (tester) async {
      final h = await pumpHrPresenceDashboard(
        tester,
        location: '/rh-presences/tableau',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cette semaine'));
      await tester.pumpAndSettle();
      expect(h.address, '/rh-presences/tableau?periode=week');
      await showAgents(tester);
      expect(h.address, '/rh-presences/tableau?periode=week&vue=agents');
      await tester.tap(find.text('Vue d’ensemble'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ce mois'));
      await tester.pumpAndSettle();
      expect(h.address, '/rh-presences/tableau');
    });

    testWidgets('un lien rouvre sa période précise, bornes inversées '
        'remises dans l\'ordre', (tester) async {
      final h = await pumpHrPresenceDashboard(
        tester,
        location:
            '/rh-presences/tableau?periode=custom&du=2026-10-09&au=2026-10-05',
      );
      await tester.pumpAndSettle();

      expect(
        h.server.asked.last,
        DashboardWindow(from: DateTime(2026, 10, 5), to: DateTime(2026, 10, 9)),
      );
    });
  });
}

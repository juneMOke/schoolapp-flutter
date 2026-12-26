import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/dashboard/hr_staff_members_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/context/hr_agent_intent.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/pages/hr_dashboard_page.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

import '../hr_personnel_builders.dart';
import 'hr_dashboard_harness.dart';
import 'hr_personnel_harness.dart';

/// Ce que le tableau de bord fait des signaux du dehors — le réseau, la fin
/// d'une synchronisation, le document prêt — et ce qu'il en dit.
void main() {
  final rows = [
    serverRow('a', lastName: 'KALALA', firstName: 'Didier'),
    serverRow('b', lastName: 'MAYALA', firstName: 'Ruth'),
    serverRow('c', lastName: 'ZOLA', firstName: 'Béatrice'),
  ];

  Future<void> showList(WidgetTester tester) async {
    await tester.tap(find.text('Qui sont-ils').first);
    await tester.pumpAndSettle();
  }

  EteeloExportButton pdf(WidgetTester tester) => tester
      .widgetList<EteeloExportButton>(find.byType(EteeloExportButton))
      .last;

  group('le réseau', () {
    testWidgets('revient : les chiffres du serveur remplacent ceux de la '
        'tablette, le PDF se réarme', (tester) async {
      final server = FakeHrStaffDashboard(rows)
        ..statsOverride = countedOnTablet(statsOf(rows));
      final network = LiveNetwork(SyncStatus.offline);
      await pumpHrDashboard(tester, server: server, network: network.cubit);
      await showList(tester);
      expect(find.textContaining('Sans réseau'), findsOneWidget);
      expect(pdf(tester).onPressed, isNull);
      final stats = server.statsCalls;
      final asked = server.asked.length;

      server.statsOverride = null;
      network.push(SyncStatus.syncing);
      await tester.pumpAndSettle();
      expect(find.textContaining('Sans réseau'), findsNothing);
      expect(pdf(tester).onPressed, isNotNull);

      network.push(SyncStatus.synced);
      await tester.pumpAndSettle();
      expect(server.statsCalls, stats + 2);
      expect(server.asked, hasLength(asked + 2));

      // Plus rien ne bouge : plus rien ne se relit.
      await tester.pump(const Duration(minutes: 5));
      expect(server.statsCalls, stats + 2);
    });

    testWidgets('une rafale de signaux pendant une lecture n\'en demande '
        'qu\'une de plus', (tester) async {
      final server = FakeHrStaffDashboard(rows);
      final network = LiveNetwork(SyncStatus.synced);
      await pumpHrDashboard(tester, server: server, network: network.cubit);
      await tester.pumpAndSettle();
      final before = server.statsCalls;

      server.gate = Completer<void>();
      for (var i = 0; i < 5; i++) {
        network
          ..push(SyncStatus.syncing)
          ..push(SyncStatus.synced);
      }
      await tester.pump();
      expect(server.statsCalls, before + 1);
      server.gate!.complete();
      await tester.pumpAndSettle();
      expect(server.statsCalls, before + 2);
    });

    testWidgets('se perd, ou la file change sans envoi : rien à relire', (
      tester,
    ) async {
      final server = FakeHrStaffDashboard(rows);
      final network = LiveNetwork(SyncStatus.syncing);
      await pumpHrDashboard(tester, server: server, network: network.cubit);
      await tester.pumpAndSettle();
      final before = server.statsCalls;

      network.push(SyncStatus.offline);
      await tester.pumpAndSettle();
      expect(server.statsCalls, before);
    });
  });

  group('ce qui attend', () {
    final waiting = snapshotOf([
      agent('a', syncState: RecordSyncState.pending),
    ]);

    Future<void> openHint(WidgetTester tester) async {
      await tester.tap(find.text('1 modification encore sur la tablette'));
      await tester.pumpAndSettle();
    }

    testWidgets('chiffres du serveur : pas encore compté', (tester) async {
      await pumpHrDashboard(
        tester,
        server: FakeHrStaffDashboard(rows),
        local: waiting,
      );
      await tester.pumpAndSettle();
      await openHint(tester);
      expect(
        find.textContaining('ne sont pas encore comptées ici'),
        findsOneWidget,
      );
    });

    testWidgets('sans réseau : déjà compté, comme le dit la note', (
      tester,
    ) async {
      await pumpHrDashboard(
        tester,
        server: FakeHrStaffDashboard(rows)
          ..statsOverride = countedOnTablet(statsOf(rows)),
        local: waiting,
        network: networkAt(SyncStatus.offline),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('saisies en attente comprises'),
        findsOneWidget,
      );
      await openHint(tester);
      expect(find.textContaining('sont déjà comptées ici'), findsOneWidget);
      expect(find.textContaining('pas encore comptées'), findsNothing);
    });
  });

  testWidgets('le PDF : « Préparation… », puis « PDF prêt », la visionneuse '
      'et le message annoncé dessous', (tester) async {
    final server = FakeHrStaffDashboard(rows);
    await pumpHrDashboard(tester, server: server);
    await showList(tester);
    tester.takeAnnouncements();

    server.gate = Completer<void>();
    await tester.tap(find.text('PDF'));
    await tester.pump();
    await tester.pump(AppMotion.standard);
    expect(find.text('Préparation…'), findsOneWidget);
    expect(pdf(tester).busy, isTrue);
    expect(find.byType(EteeloDocumentViewerView), findsNothing);
    expect(find.byType(SnackBar), findsNothing);

    server.gate!.complete();
    await tester.pump();
    await tester.pump(AppMotion.exportBusyMin);
    await tester.pump(AppMotion.standard);
    expect(find.text('PDF prêt'), findsOneWidget);

    const notice = 'PDF prêt à imprimer ou enregistrer · 3 agents';
    expect(find.text(notice), findsOneWidget);
    expect(tester.takeAnnouncements().map((a) => a.message), [notice]);
    // La visionneuse est au-dessus : ses gestes restent libres.
    final viewer = find.byType(EteeloDocumentViewerView);
    expect(viewer, findsOneWidget);
    expect(find.text(notice).hitTestable(), findsNothing);
    expect(
      find.descendant(of: viewer, matching: find.byType(SnackBar)),
      findsNothing,
    );
    await tester.pump(AppMotion.exportDoneHold);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('le message compte la liste imprimée, même filtrée depuis', (
    tester,
  ) async {
    final server = FakeHrStaffDashboard(rows);
    await pumpHrDashboard(tester, server: server);
    await showList(tester);
    final gate = server.gate = Completer<void>();
    await tester.tap(find.text('PDF'));
    await tester.pump();
    server.gate = null;
    await tester.enterText(find.byType(EditableText).first, 'ruth');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('1 agent · « ruth »'), findsOneWidget);

    gate.complete();
    await tester.pump();
    await tester.pump(AppMotion.exportBusyMin);
    expect(
      find.text('PDF prêt à imprimer ou enregistrer · 3 agents'),
      findsOneWidget,
    );
    await tester.pump(AppMotion.exportDoneHold);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('la frappe part une fois finie, de la première page', (
    tester,
  ) async {
    final server = FakeHrStaffDashboard(rows);
    await pumpHrDashboard(
      tester,
      server: server,
      debounce: HrStaffMembersCubit.defaultDebounce,
    );
    await showList(tester);
    final before = server.asked.length;

    for (final typed in ['r', 'ru', 'ruth']) {
      await tester.enterText(find.byType(EditableText).first, typed);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(server.asked, hasLength(before));
    await tester.pump(HrStaffMembersCubit.defaultDebounce);
    await tester.pumpAndSettle();
    expect(server.asked.skip(before), [(const HrRosterQuery(text: 'ruth'), 0)]);
    expect(find.text('1 agent · « ruth »'), findsOneWidget);
  });

  testWidgets('sans résultat : la portée est le texte cherché', (tester) async {
    await pumpHrDashboard(tester, server: FakeHrStaffDashboard(rows));
    await showList(tester);
    await tester.enterText(find.byType(EditableText).first, 'zzzz');
    await tester.pumpAndSettle();

    expect(find.text('0 agent · « zzzz »'), findsOneWidget);
    expect(
      find.text('Modifiez la recherche ou retirez le filtre « zzzz ».'),
      findsOneWidget,
    );
  });

  testWidgets('l\'attente se dit au lecteur d\'écran', (tester) async {
    final server = FakeHrStaffDashboard(rows)..gate = Completer<void>();
    await pumpHrDashboard(tester, server: server);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.bySemanticsLabel('Chargement des chiffres du personnel'),
      findsOneWidget,
    );
    server.gate!.complete();
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Chargement des chiffres du personnel'),
      findsNothing,
    );
  });

  testWidgets('fichier vide : « Ajouter un agent » ouvre une fiche neuve', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/home/${MenuConstants.hrPersonnelDashboardId}',
      routes: [
        GoRoute(
          path: AppRoutesNames.homeSubMenuRoute,
          builder: (_, _) => const Scaffold(body: HrDashboardScreen()),
          routes: [
            GoRoute(
              path: ':agentId',
              builder: (_, state) {
                expect(state.extra, isA<HrAgentIntent>());
                return Text('fiche ${state.pathParameters['agentId']}');
              },
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpHrDashboard(
      tester,
      server: FakeHrStaffDashboard(const []),
      router: router,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ajouter un agent'));
    await tester.pumpAndSettle();
    expect(find.text('fiche nouveau'), findsOneWidget);
  });
}

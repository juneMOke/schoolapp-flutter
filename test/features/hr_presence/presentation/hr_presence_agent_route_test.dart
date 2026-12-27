import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_fiche_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';
import 'package:school_app_flutter/router/hr_agent_routes.dart';

import 'hr_presence_file_harness.dart';

/// La page « Présence de l'agent » n'existe plus : ses adresses ouvrent la
/// Fiche individuelle, la fenêtre de l'agent dessus — et l'adresse de la
/// Fiche dit tout ce qu'on y voit.
void main() {
  const fiche = MenuConstants.hrPresenceFicheId;
  late HrPresenceFileHarness h;

  setUpAll(HrPresenceFileHarness.registerFallbacks);
  setUp(() => h = HrPresenceFileHarness()..register());
  tearDown(() async => getIt.reset());

  Future<GoRouter> pump(WidgetTester tester, String location) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 1600);
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: AppRoutesNames.homeSubMenuRoute,
          pageBuilder: (_, state) => MaterialPage<void>(
            key: const ValueKey('home-shell'),
            child: state.pathParameters['subMenuId'] == fiche
                ? const HrPresenceFichePage()
                : Text('écran ${state.pathParameters['subMenuId']}'),
          ),
          routes: [HrAgentRoutes.agent()],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: app!,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  Map<String, String> query(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.queryParameters;

  for (final origin in [
    MenuConstants.hrPresenceDashboardId,
    MenuConstants.hrPresenceFicheId,
    MenuConstants.hrPresenceRecapId,
  ]) {
    testWidgets('ancienne adresse sous $origin : la fenêtre, sur son mois', (
      tester,
    ) async {
      final router = await pump(tester, '/home/$origin/a-1?mois-agent=2026-09');
      expect(find.byType(HrPresenceAgentWindow), findsOneWidget);
      verify(() => h.month('a-1', month: '2026-09')).called(1);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/home/$fiche',
      );
      expect(query(router), {'mois': '2026-09', 'agent': 'a-1'});
    });
  }

  testWidgets('`vue-agent=an` ouvre l\'année de l\'agent', (tester) async {
    final router = await pump(tester, '/home/$fiche/a-1?vue-agent=an');
    expect(find.byType(HrPresenceAgentWindow), findsOneWidget);
    verify(() => h.year('a-1')).called(1);
    expect(query(router), {'vue': 'an', 'agent': 'a-1'});
  });

  testWidgets('l\'adresse suit la fenêtre, puis se vide à la fermeture', (
    tester,
  ) async {
    final router = await pump(tester, '/home/$fiche');
    expect(query(router), isEmpty);
    await tester.tap(find.textContaining('KALALA Didier'));
    await tester.pumpAndSettle();
    expect(query(router), {'agent': 'a-3'});
    await tester.tap(find.byTooltip('Agent suivant'));
    await tester.pumpAndSettle();
    expect(query(router), {'agent': 'a-2'});
    await tester.tap(find.byTooltip('Fermer').first);
    await tester.pumpAndSettle();
    expect(query(router), isEmpty);
    expect(find.byType(HrPresenceAgentWindow), findsNothing);
  });

  testWidgets('l\'adresse qui quitte l\'agent ferme sa fenêtre ; vers un '
      'autre, elle rouvre sur lui', (tester) async {
    final router = await pump(tester, '/home/$fiche?agent=a-1');
    router.go('/home/$fiche?agent=a-2');
    await tester.pumpAndSettle();
    expect(find.byType(HrPresenceAgentWindow), findsOneWidget);
    verify(() => h.month('a-2', month: '2026-10')).called(1);
    router.go('/home/$fiche');
    await tester.pumpAndSettle();
    expect(find.byType(HrPresenceAgentWindow), findsNothing);
  });

  testWidgets('changer d\'écran emporte la fenêtre', (tester) async {
    final router = await pump(tester, '/home/$fiche?agent=a-1');
    router.go('/home/${MenuConstants.hrPresenceRecapId}');
    await tester.pumpAndSettle();
    expect(find.byType(HrPresenceAgentWindow), findsNothing);
    expect(find.textContaining('écran'), findsOneWidget);
  });

  testWidgets('tri et portée tiennent dans l\'adresse', (tester) async {
    final router = await pump(
      tester,
      '/home/$fiche?tri=late&sens=asc&categorie=teacher',
    );
    expect(find.byType(InputChip), findsNothing);
    await tester.tap(find.text('Annuelle'));
    await tester.pumpAndSettle();
    expect(query(router), {
      'vue': 'an',
      'tri': 'late',
      'sens': 'asc',
      'categorie': 'teacher',
    });
  });
}

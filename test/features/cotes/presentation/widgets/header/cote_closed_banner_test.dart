import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_controls.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/header/cote_closed_banner.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

void main() {
  testWidgets('période close : le bouton ouvre le Tableau de bord, à une '
      'adresse que le routeur connaît', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              const Scaffold(body: CoteClosedBanner(stepName: 'P1')),
        ),
        GoRoute(
          path: AppRoutesNames.homeSubMenuRoute,
          builder: (_, state) => Text(state.uri.path),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        locale: const Locale('fr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );

    await tester.tap(find.byType(ResultsBannerButton));
    await tester.pumpAndSettle();

    expect(
      find.text(
        AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsTableauId),
      ),
      findsOneWidget,
    );
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/features/resultats/presentation/widgets/states/resultats_by_step_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

void main() {
  testWidgets('une classe par étape renvoie au Palmarès, classe ouverte', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/resultats',
      routes: [
        GoRoute(
          path: '/resultats',
          builder: (_, _) => const Scaffold(
            body: SingleChildScrollView(
              child: ResultatsByStepState(classroomId: 'c1'),
            ),
          ),
        ),
        GoRoute(
          // Le motif du vrai routeur : un sous-menu vit sous l'accueil.
          path: AppRoutesNames.homeSubMenuRoute,
          builder: (_, _) => const Scaffold(body: Text('palmarès')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ouvrir le Palmarès'));
    await tester.pumpAndSettle();

    expect(find.text('palmarès'), findsOneWidget);
    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      '/home/resultats-palmares?classe=c1',
    );
  });
}

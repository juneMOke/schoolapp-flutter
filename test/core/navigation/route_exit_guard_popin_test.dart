import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';

/// Une popin ouverte sur un écran de la COQUILLE quand l'adresse change
/// (Précédent, lien) : la page de la coquille reste, et sans la garde la popin
/// restait affichée au-dessus de l'écran suivant.
void main() {
  late GoRouter router;
  late _Auth auth;

  Future<void> pump(
    WidgetTester tester, {
    WidgetBuilder? popin,
    Widget Function(Widget child)? wrap,
  }) async {
    auth = _Auth();
    addTearDown(auth.dispose);
    const key = ValueKey('coquille');
    router = GoRouter(
      initialLocation: '/c/a',
      refreshListenable: auth,
      redirect: (_, state) =>
          auth.denied && state.matchedLocation == '/c/a' ? '/c/b' : null,
      routes: [
        GoRoute(
          path: '/c/:ecran',
          onExit: RouteExitGuard.onExitOfPage(key),
          pageBuilder: (_, state) => MaterialPage(
            key: key,
            child: Builder(
              builder: (context) {
                final body = TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: popin ?? (_) => const Dialog(child: Text('popin')),
                  ),
                  child: Text('écran ${state.pathParameters['ecran']}'),
                );
                return Scaffold(body: wrap?.call(body) ?? body);
              },
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('écran a'));
    await tester.pumpAndSettle();
    expect(find.text('popin'), findsOneWidget);
  }

  String location() =>
      router.routerDelegate.currentConfiguration.uri.toString();

  testWidgets('la popin se ferme avec l\'écran quitté', (tester) async {
    await pump(tester);
    router.go('/c/b');
    await tester.pumpAndSettle();
    expect(find.text('popin'), findsNothing);
    expect(find.text('écran b'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deux popins empilées se ferment toutes les deux', (
    tester,
  ) async {
    await pump(
      tester,
      popin: (context) => Dialog(
        child: TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => const Dialog(child: Text('dessus')),
          ),
          child: const Text('popin'),
        ),
      ),
    );
    await tester.tap(find.text('popin'));
    await tester.pumpAndSettle();
    router.go('/c/b');
    await tester.pumpAndSettle();
    expect(find.text('popin'), findsNothing);
    expect(find.text('dessus'), findsNothing);
    expect(location(), '/c/b');
  });

  testWidgets('un filtre qui change dans l\'adresse laisse la popin', (
    tester,
  ) async {
    await pump(tester);
    router.go('/c/a?mois=10');
    await tester.pumpAndSettle();
    expect(find.text('popin'), findsOneWidget);
  });

  testWidgets('une popin verrouillée (paiement en vol) retient l\'écran, et '
      'apprend qu\'on a voulu sortir', (tester) async {
    var refused = 0;
    await pump(
      tester,
      popin: (_) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (_, _) => refused++,
        child: const Dialog(child: Text('popin')),
      ),
    );
    router.go('/c/b');
    await tester.pumpAndSettle();
    expect(find.text('popin'), findsOneWidget);
    expect(location(), '/c/a');
    expect(refused, 1);
  });

  testWidgets('une redirection du routeur passe outre la popin verrouillée', (
    tester,
  ) async {
    await pump(
      tester,
      popin: (_) =>
          const PopScope(canPop: false, child: Dialog(child: Text('popin'))),
    );
    auth.deny();
    await tester.pumpAndSettle();
    expect(find.text('popin'), findsNothing);
    expect(location(), '/c/b');
  });

  testWidgets('rester sur l\'écran (saisie non enregistrée) garde la popin', (
    tester,
  ) async {
    await pump(
      tester,
      wrap: (child) => RouteExitGuard(
        hasUnsavedWork: () => true,
        confirmExit: () async => false,
        child: child,
      ),
    );
    router.go('/c/b');
    await tester.pumpAndSettle();
    expect(find.text('popin'), findsOneWidget);
    expect(location(), '/c/a');
  });
}

class _Auth extends ChangeNotifier {
  bool denied = false;

  void deny() {
    denied = true;
    RouteExitGuard.duringRouterRefresh(notifyListeners);
  }
}

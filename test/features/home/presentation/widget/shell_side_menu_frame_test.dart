import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_side_menu_frame.dart';
import 'package:school_app_flutter/features/home/presentation/widget/sidebar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

/// Spec dossier v2.2 : une page plein écran garde le menu de l'école à
/// gauche — rail sur 1280, barre complète sur 1440, aucun sur téléphone —
/// et la page y mesure la largeur qui lui reste.
void main() {
  Future<double> pumpAt(WidgetTester tester, Size size) async {
    final auth = _MockAuthBloc();
    const state = AuthState(
      status: AuthStatus.authenticated,
      permissions: ['enrollment.read', 'finance.charge.read'],
    );
    when(() => auth.state).thenReturn(state);
    whenListen(auth, const Stream<AuthState>.empty(), initialState: state);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late double pageWidth;
    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: auth,
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ShellSideMenuFrame(
            subMenuId: MenuConstants.premiereInscriptionId,
            child: Builder(
              builder: (context) {
                pageWidth = MediaQuery.sizeOf(context).width;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return pageWidth;
  }

  testWidgets('téléphone : la page seule, de toute la largeur', (tester) async {
    final width = await pumpAt(tester, const Size(360, 740));
    expect(find.byType(Sidebar), findsNothing);
    expect(width, 360);
  });

  testWidgets('1280 : le rail à gauche, la page mesure le reste', (
    tester,
  ) async {
    final width = await pumpAt(tester, const Size(1280, 800));
    expect(find.byType(Sidebar), findsOneWidget);
    final rail = tester.getSize(find.byType(Sidebar)).width;
    expect(rail, lessThan(120));
    expect(width, 1280 - rail);
  });

  testWidgets('1440 : la barre complète, sous-menu choisi', (tester) async {
    final width = await pumpAt(tester, const Size(1440, 900));
    final bar = tester.getSize(find.byType(Sidebar)).width;
    expect(bar, greaterThan(200));
    expect(width, 1440 - bar);
    expect(find.text('Première inscription'), findsOneWidget);
  });

  // Recette v2.2 : l'œil de la liste ouvrait le dossier, qui se refermait
  // aussitôt — la sélection initiale du sous-menu passait pour un clic.
  testWidgets('1440 sous un routeur : la page reste ouverte', (tester) async {
    final auth = _MockAuthBloc();
    const state = AuthState(
      status: AuthStatus.authenticated,
      permissions: ['enrollment.read', 'finance.charge.read'],
    );
    when(() => auth.state).thenReturn(state);
    whenListen(auth, const Stream<AuthState>.empty(), initialState: state);
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/dossier',
      routes: [
        GoRoute(
          path: '/dossier',
          builder: (_, _) => const ShellSideMenuFrame(
            subMenuId: MenuConstants.premiereInscriptionId,
            child: Text('dossier'),
          ),
        ),
        GoRoute(path: '/:rest(.*)', builder: (_, _) => const Text('ailleurs')),
      ],
    );
    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: auth,
        child: MaterialApp.router(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/dossier');
    expect(find.text('dossier'), findsOneWidget);
  });
}

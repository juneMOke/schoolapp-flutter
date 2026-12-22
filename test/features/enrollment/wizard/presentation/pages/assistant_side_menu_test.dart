import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/pages/assistant_view.dart';
import 'package:school_app_flutter/features/home/presentation/widget/sidebar.dart';

import '../../assistant_harness.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

/// Spec v2.2 : le menu de l'école reste à gauche de l'assistant, et un clic
/// en pleine saisie pose d'abord la question de sortie.
void main() {
  AuthBloc auth() {
    final bloc = _MockAuthBloc();
    const state = AuthState(
      status: AuthStatus.authenticated,
      permissions: ['enrollment.read', 'finance.charge.read'],
    );
    when(() => bloc.state).thenReturn(state);
    whenListen(bloc, const Stream<AuthState>.empty(), initialState: state);
    return bloc;
  }

  const typed = AssistantIdentity(
    lastName: 'KABONGO',
    surname: 'MWAMBA',
    gender: 'MALE',
  );
  final other = find.descendant(
    of: find.byType(Sidebar),
    matching: find.textContaining(RegExp('^(Réinscription|Ré-inscription)')),
  );

  Future<AssistantHarness> open(WidgetTester tester, Size size) async {
    final h = AssistantHarness();
    addTearDown(h.cubit.close);
    await h.pump(tester, window: size, sideMenu: auth());
    return h;
  }

  testWidgets('en pleine saisie, le menu demande avant de quitter', (
    tester,
  ) async {
    final h = await open(tester, const Size(1920, 1080));
    h.cubit.updateIdentity(typed);
    await tester.pumpAndSettle();

    await tester.tap(other.first);
    await tester.pumpAndSettle();
    expect(find.text('Quitter l’inscription ?'), findsOneWidget);
    expect(find.byType(AssistantView), findsOneWidget);

    await tester.tap(find.text('Continuer la saisie'));
    await tester.pumpAndSettle();
    expect(find.byType(AssistantView), findsOneWidget);
    expect(h.cubit.state.form.identity.lastName, 'KABONGO');

    await tester.tap(other.first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Quitter, '));
    await tester.pumpAndSettle();
    expect(find.byType(AssistantView), findsNothing);
    expect(find.textContaining('écran '), findsOneWidget);
  });

  testWidgets('sans saisie, le menu quitte sans question', (tester) async {
    await open(tester, const Size(1920, 1080));
    await tester.tap(other.first);
    await tester.pumpAndSettle();
    expect(find.text('Quitter l’inscription ?'), findsNothing);
    expect(find.byType(AssistantView), findsNothing);
  });
}

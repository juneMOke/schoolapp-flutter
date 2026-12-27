import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/auth/data/services/auth_session_manager.dart';
import 'package:school_app_flutter/features/auth/data/services/school_switcher.dart';
import 'package:school_app_flutter/features/auth/domain/entities/auth_session.dart';
import 'package:school_app_flutter/features/auth/domain/entities/authenticated_user.dart';
import 'package:school_app_flutter/features/auth/domain/repositories/auth_repository.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/check_auth_status_use_case.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/login_use_case.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/logout_use_case.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/reset_password_use_case.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';

class _MockLogin extends Mock implements LoginUseCase {}

class _MockCheck extends Mock implements CheckAuthStatusUseCase {}

class _MockLogout extends Mock implements LogoutUseCase {}

class _MockReset extends Mock implements ResetPasswordUseCase {}

class _MockRepository extends Mock implements AuthRepository {}

class _MockSessionManager extends Mock implements AuthSessionManager {}

class _MockSwitcher extends Mock implements SchoolSwitcher {}

AuthenticatedUser _user(String school) => AuthenticatedUser(
  id: 'u1',
  email: 'promoteur@ecole.test',
  firstName: 'P',
  lastName: 'T',
  role: 'PROMOTER',
  schoolId: school,
);

/// La bascule vue de l'écran : l'école de départ se ferme AVANT que l'autre
/// s'ouvre, et un échec y ramène.
void main() {
  late _MockSwitcher switcher;
  late List<String> order;

  final inA = AuthState(
    status: AuthStatus.authenticated,
    user: _user('A'),
    permissions: const ['a'],
  );
  const entry = SchoolEntry(schoolId: 'B', generation: 1);

  setUpAll(() => registerFallbackValue(entry));
  setUp(() {
    switcher = _MockSwitcher();
    order = [];
  });

  AuthBloc build() => AuthBloc(
    loginUseCase: _MockLogin(),
    checkAuthStatusUseCase: _MockCheck(),
    logoutUseCase: _MockLogout(),
    resetPasswordUseCase: _MockReset(),
    repository: _MockRepository(),
    sessionManager: _MockSessionManager(),
    schoolSwitcher: switcher,
    screensClosed: () async => order.add('écrans fermés'),
  );

  blocTest<AuthBloc, AuthState>(
    'switching, puis l autre école avec ses droits',
    build: () {
      when(() => switcher.enter(any())).thenAnswer((_) async {
        order.add('école ouverte');
        return Right(
          AuthSession(
            accessToken: 'x',
            tokenType: 'Bearer',
            expiresIn: 1,
            permissions: const ['b'],
            user: _user('B'),
          ),
        );
      });
      return build();
    },
    seed: () => inA,
    act: (bloc) => bloc.add(const AuthSchoolEntered(entry)),
    expect: () => [
      isA<AuthState>().having((s) => s.status, 'statut', AuthStatus.switching),
      isA<AuthState>()
          .having((s) => s.status, 'statut', AuthStatus.authenticated)
          .having((s) => s.user?.schoolId, 'école', 'B')
          .having((s) => s.permissions, 'droits', ['b']),
    ],
    verify: (_) => expect(order, ['écrans fermés', 'école ouverte']),
  );

  blocTest<AuthBloc, AuthState>(
    'base illisible : retour dans l école de départ, avec le motif',
    build: () {
      when(
        () => switcher.enter(any()),
      ).thenAnswer((_) async => const Left(StorageFailure()));
      return build();
    },
    seed: () => inA,
    act: (bloc) => bloc.add(const AuthSchoolEntered(entry)),
    skip: 1,
    expect: () => [
      isA<AuthState>()
          .having((s) => s.status, 'statut', AuthStatus.authenticated)
          .having((s) => s.user?.schoolId, 'école', 'A')
          .having((s) => s.permissions, 'droits', ['a'])
          .having(
            (s) => s.errorKind,
            'motif',
            AuthErrorKind.schoolSwitchFailed,
          ),
    ],
  );
}

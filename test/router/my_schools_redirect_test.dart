import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/router/app_router.dart';

/// Devant la liste des écoles, aucun écran d'école ne s'atteint ; dans une
/// école, la liste ne s'atteint pas par son adresse.
void main() {
  String? redirect(
    AuthStatus status,
    String at, {
    String? landing,
    bool yearBlocks = false,
  }) {
    final uri = Uri.parse(at);
    return AppRouter.resolveRedirect(
      authStatus: status,
      permissions: const [],
      academicYearBlocksNavigation: yearBlocks,
      academicYearHasBlockingFailure: false,
      matchedLocation: uri.path,
      location: uri,
      landing: landing,
    );
  }

  test('après la connexion, devant la liste', () {
    expect(redirect(AuthStatus.choosingSchool, '/login'), '/ecoles');
    expect(redirect(AuthStatus.choosingSchool, '/splash'), '/ecoles');
    expect(redirect(AuthStatus.choosingSchool, '/ecoles'), isNull);
  });

  test('aucun écran d école, même par son adresse ou un lien gardé', () {
    expect(redirect(AuthStatus.choosingSchool, '/home/eleves'), '/ecoles');
    expect(
      redirect(AuthStatus.choosingSchool, '/splash?from=%2Fhome%2Feleves'),
      '/ecoles',
    );
  });

  test('la liste n attend pas l année d une école', () {
    expect(
      redirect(AuthStatus.choosingSchool, '/ecoles', yearBlocks: true),
      isNull,
    );
  });

  test('sans session, la liste renvoie à la connexion', () {
    expect(
      redirect(AuthStatus.unauthenticated, '/ecoles'),
      startsWith('/login'),
    );
  });

  test('dans une école, son adresse ramène à l accueil', () {
    expect(redirect(AuthStatus.authenticated, '/ecoles'), '/home');
  });

  test('pendant la bascule : l attente, puis l adresse demandée', () {
    expect(
      redirect(AuthStatus.switching, '/ecoles', landing: '/home/depenses'),
      '/splash?from=%2Fhome%2Fdepenses',
    );
    // L'adresse de l'école quittée ne suit pas dans l'autre.
    expect(redirect(AuthStatus.switching, '/home/eleves'), '/splash');
    expect(redirect(AuthStatus.switching, '/splash'), isNull);
  });
}

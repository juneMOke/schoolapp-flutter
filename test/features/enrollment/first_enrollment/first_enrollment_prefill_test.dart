import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_intent.dart';

/// I9, A10 : « Inscrire cet élève » ouvre l'assistant avec les noms saisis,
/// et un rechargement de la page les retrouve dans l'adresse.
void main() {
  test('les noms de la recherche survivent à l’adresse', () {
    const intent = EnrollmentDetailIntent.newFirstRegistration(
      prefillLastName: 'KABONGO',
      prefillSurname: 'MWAMBA',
      prefillFirstName: 'Daniel',
    );
    final back = EnrollmentDetailIntent.fromRouteContext(
      enrollmentId: intent.enrollmentId,
      queryParameters: intent.toQueryParameters(),
    );
    expect(back, intent);
    expect(back.hasPrefill, isTrue);
  });

  test('sans recherche, l’assistant reste vierge', () {
    const intent = EnrollmentDetailIntent.newFirstRegistration();
    expect(intent.hasPrefill, isFalse);
    expect(
      intent.toQueryParameters().keys,
      isNot(contains(EnrollmentDetailIntent.prefillLastNameQueryParameter)),
    );
  });
}

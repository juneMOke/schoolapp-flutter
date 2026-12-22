import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_list_launch.dart';

/// Avenant U8 : un point du tableau de bord ouvre Première inscription sur
/// sa liste, une seule fois (le retour sur la page repart de son adresse).
void main() {
  test('la question demandée est rendue, puis oubliée', () {
    final launch = EnrollmentListLaunch();
    const query = FirstEnrollmentQuery(
      list: FirstEnrollmentList.incomplete,
      missing: DossierGap.guardian,
    );
    launch.requestFirstEnrollment(query);
    expect(launch.takeFirstEnrollment(), query);
    expect(launch.takeFirstEnrollment(), isNull);
  });

  test('I19 : le retour d’une inscription est rendu une fois', () {
    final launch = EnrollmentListLaunch();
    launch.requestFirstEnrollmentArrival(
      const FirstEnrollmentArrival(
        levelName: '1ère maternelle',
        enrollmentId: 'e1',
      ),
    );
    final arrival = launch.takeFirstEnrollmentArrival();
    expect(arrival?.levelName, '1ère maternelle');
    expect(arrival?.enrollmentId, 'e1');
    expect(launch.takeFirstEnrollmentArrival(), isNull);
  });
}

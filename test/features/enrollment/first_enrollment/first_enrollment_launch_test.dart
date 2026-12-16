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
}

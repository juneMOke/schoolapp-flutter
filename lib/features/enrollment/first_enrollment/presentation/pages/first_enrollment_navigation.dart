import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/enrollment_constants.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_intent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_navigation_helper.dart';

/// Les sorties de la liste : l'assistant vierge (I9), la reprise d'un
/// brouillon à son étape (I8) et le dossier d'un élève (I7). Les deux
/// dernières se terminent au retour : la liste se relit alors.
class FirstEnrollmentNavigation {
  final BuildContext context;

  const FirstEnrollmentNavigation(this.context);

  /// L'assistant, pré-rempli des noms lancés dans la recherche (I9, A10).
  /// L'intention voyage aussi dans la requête : un rechargement relirait
  /// sinon `/new` comme une pré-inscription.
  void newEnrollment(FirstEnrollmentQuery query) {
    final intent = EnrollmentDetailIntent.newFirstRegistration(
      prefillLastName: query.lastName,
      prefillSurname: query.surname,
      prefillFirstName: query.firstName,
    );
    context.go(intent.toLocation(), extra: intent);
  }

  Future<void> open(FirstEnrollmentRow row) =>
      row.isDraft ? _resume(row) : _dossier(row);

  Future<void> _dossier(FirstEnrollmentRow row) =>
      EnrollmentNavigationHelper.openStudentFile(
        context,
        enrollmentId: row.enrollmentId,
        studentId: row.studentId,
      );

  Future<void> _resume(FirstEnrollmentRow row) {
    final intent = EnrollmentDetailIntent.localDraftResume(
      enrollmentId: row.enrollmentId,
      studentId: row.studentId,
      enrollmentType: row.enrollmentType,
      resumeStage: row.draftStage,
    );
    return context.push(
      Uri(
        path:
            '${EnrollmentConstants.enrollmentDetailRoute}/${row.enrollmentId}',
        queryParameters: intent.toQueryParameters(),
      ).toString(),
      extra: intent,
    );
  }
}

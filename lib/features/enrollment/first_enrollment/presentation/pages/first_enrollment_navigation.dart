import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/enrollment_constants.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_intent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_navigation_helper.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_launch.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Les sorties de la liste : l'assistant vierge (I9), la reprise d'un
/// brouillon à son étape (I8) et le dossier d'un élève (I7). Les deux
/// dernières se terminent au retour : la liste se relit alors.
class FirstEnrollmentNavigation {
  final BuildContext context;

  const FirstEnrollmentNavigation(this.context);

  /// L'assistant v2, pré-rempli des noms lancés dans la recherche (I9,
  /// A10) ; les noms voyagent dans l'adresse (un rechargement les garde).
  void newEnrollment(FirstEnrollmentQuery query) => context.go(
    AssistantLaunch(
      prefillLastName: query.lastName,
      prefillSurname: query.surname,
      prefillFirstName: query.firstName,
    ).toLocation(AppRoutesNames.premiereInscriptionAssistant),
  );

  Future<void> open(FirstEnrollmentRow row) =>
      row.isDraft ? _resume(row) : _dossier(row);

  Future<void> _dossier(FirstEnrollmentRow row) =>
      EnrollmentNavigationHelper.openStudentFile(
        context,
        enrollmentId: row.enrollmentId,
        studentId: row.studentId,
      );

  /// Un brouillon de première inscription se reprend dans l'assistant, à
  /// l'étape qui suit la dernière franchie ; les autres (réinscription,
  /// pré-inscription) gardent le parcours v1.
  Future<void> _resume(FirstEnrollmentRow row) async {
    if (row.enrollmentType == EnrollmentType.newEnrollment.apiValue) {
      context.go(
        AssistantLaunch(
          resumeEnrollmentId: row.enrollmentId,
        ).toLocation(AppRoutesNames.premiereInscriptionAssistant),
      );
      return;
    }
    final intent = EnrollmentDetailIntent.localDraftResume(
      enrollmentId: row.enrollmentId,
      studentId: row.studentId,
      enrollmentType: row.enrollmentType,
      resumeStage: row.draftStage,
    );
    await context.push(
      Uri(
        path:
            '${EnrollmentConstants.enrollmentDetailRoute}/${row.enrollmentId}',
        queryParameters: intent.toQueryParameters(),
      ).toString(),
      extra: intent,
    );
  }
}

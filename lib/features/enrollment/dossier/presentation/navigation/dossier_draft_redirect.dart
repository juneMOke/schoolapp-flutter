import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/enrollment_constants.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_intent.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_launch.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Un brouillon ouvert à `?vue=dossier` (adresse tapée, tableau de bord) se
/// reprend comme depuis la liste (`FirstEnrollmentNavigation`) : l'assistant
/// pour une première inscription, le parcours v1 pour les autres.
abstract final class DossierDraftRedirect {
  static void resume(BuildContext context, LocalEnrollment enrollment) {
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    if (enrollment.enrollmentType == EnrollmentType.newEnrollment) {
      router.go(
        AssistantLaunch(
          resumeEnrollmentId: enrollment.id,
        ).toLocation(AppRoutesNames.premiereInscriptionAssistant),
      );
      return;
    }
    final intent = EnrollmentDetailIntent.localDraftResume(
      enrollmentId: enrollment.id,
      studentId: enrollment.studentId,
      enrollmentType: enrollment.enrollmentType.apiValue,
      resumeStage: enrollment.draftStage,
    );
    router.pushReplacement(
      Uri(
        path: '${EnrollmentConstants.enrollmentDetailRoute}/${enrollment.id}',
        queryParameters: intent.toQueryParameters(),
      ).toString(),
      extra: intent,
    );
  }
}

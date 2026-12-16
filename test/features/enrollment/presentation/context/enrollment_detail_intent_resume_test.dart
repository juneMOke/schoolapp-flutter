import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_intent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';

/// « Reprendre » un brouillon rouvre l'étape qui suit la dernière enregistrée
/// (Première inscription v2, F1, A5), et l'adresse la retient.
void main() {
  test('l’étape de reprise survit à l’adresse', () {
    const intent = EnrollmentDetailIntent.localDraftResume(
      enrollmentId: 'e1',
      studentId: 's1',
      resumeStage: DraftStage.target,
    );

    final back = EnrollmentDetailIntent.fromRouteContext(
      enrollmentId: 'e1',
      queryParameters: intent.toQueryParameters(),
    );

    expect(back, intent);
    expect(back.resumeStage, DraftStage.target);
  });

  test('l’étape rouverte suit la dernière enregistrée', () {
    expect(
      EnrollmentWizardStepX.resumeAfter(null),
      EnrollmentWizardStep.personalInfo,
    );
    expect(
      EnrollmentWizardStepX.resumeAfter(DraftStage.identity),
      EnrollmentWizardStep.address,
    );
    expect(
      EnrollmentWizardStepX.resumeAfter(DraftStage.target),
      EnrollmentWizardStep.guardian,
    );
    expect(
      EnrollmentWizardStepX.resumeAfter(DraftStage.guardians),
      EnrollmentWizardStep.attachments,
    );
  });
}

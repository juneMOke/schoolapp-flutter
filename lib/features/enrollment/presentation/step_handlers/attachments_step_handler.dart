import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:school_app_flutter/features/enrollment/presentation/step_handlers/enrollment_step_handler.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachments_step.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_stepper_state_helper.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape « Pièces » (R10) : facultative, sans enregistrement — chaque pièce
/// s'écrit à l'ajout. « Continuer » reste toujours ouvert ; les pièces ne
/// comptent pas dans la complétude (R3).
class AttachmentsStepHandler extends BaseEnrollmentStepHandler {
  @override
  EnrollmentWizardStep get step => EnrollmentWizardStep.attachments;

  @override
  int get order => step.index;

  @override
  String title(AppLocalizations l10n) => l10n.attachmentsStepTitle;

  @override
  String subtitle(AppLocalizations l10n) => l10n.attachmentsStepSubtitle;

  @override
  String saveLabel(AppLocalizations l10n, SaveLabelContext context) =>
      l10n.attachmentsStepTitle;

  @override
  bool showSaveAction(HandlerFlowContext context) => false;

  @override
  StepFormState initialState(HandlerInitialStateContext context) =>
      const StepFormState(dirty: false, saving: false, valid: true);

  @override
  StepValidationResult validate(HandlerValidationContext context) =>
      const StepValidationResult.valid();

  @override
  Future<StepSubmitResult> submit(HandlerSubmitContext context) async =>
      const StepSubmitResult.noop();

  @override
  Widget buildContent(HandlerBuildContext context) {
    final yearId = context.detail.enrollmentDetail.academicYearId.trim();
    // Le niveau visé (étape 4), sinon celui de l'élève.
    final levelId = context.detail.enrollmentDetail.schoolLevelId.trim();
    final fallbackLevelId = context.detail.studentDetail.schoolLevel.id.trim();
    return AttachmentsStep(
      studentId: resolveStudentId(context),
      academicYearId: yearId.isEmpty ? null : yearId,
      targetLevelId: levelId.isNotEmpty
          ? levelId
          : (fallbackLevelId.isEmpty ? null : fallbackLevelId),
      editable: !context.detailPolicy.isReadOnlyConsultation,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/address/assistant_address_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/attachments/assistant_attachments_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/fees/assistant_fees_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/review/assistant_review_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_step_hooks.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/guardians/assistant_guardians_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/assistant_identity_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_previous_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/target/assistant_target_step.dart';

/// Le contenu de la carte selon l'étape.
class AssistantStepBody extends StatelessWidget {
  final AssistantStep step;
  final AssistantStepHooks hooks;

  const AssistantStepBody({super.key, required this.step, required this.hooks});

  @override
  Widget build(BuildContext context) => switch (step) {
    AssistantStep.identity => AssistantIdentityStep(hooks: hooks),
    AssistantStep.address => const AssistantAddressStep(),
    AssistantStep.previousYear => const AssistantPreviousStep(),
    AssistantStep.target => AssistantTargetStep(
      // R5, REACTIVATE : la classe du dossier repris ne se change pas ici.
      frozen: context.select<AssistantCubit, bool>(
        (c) => c.state.returning.attached?.targetFrozen ?? false,
      ),
    ),
    AssistantStep.guardians => AssistantGuardiansStep(hooks: hooks),
    AssistantStep.attachments => const AssistantAttachmentsStep(),
    AssistantStep.fees => const AssistantFeesStep(),
    AssistantStep.review => const AssistantReviewStep(),
  };
}

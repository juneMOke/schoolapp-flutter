import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/address/assistant_address_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_section.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_step_hooks.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/attachments/assistant_attachments_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/fees/assistant_fees_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/guardians/assistant_guardians_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/assistant_identity_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_previous_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/review/assistant_review_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/target/assistant_target_step.dart';

/// Le contenu de la carte selon l'écran (v2.2, R1) : Identité & adresse et
/// Scolarité réunissent deux sections, séparées d'un trait pointillé.
class AssistantStepBody extends StatelessWidget {
  final AssistantScreen screen;
  final AssistantStepHooks hooks;

  const AssistantStepBody({
    super.key,
    required this.screen,
    required this.hooks,
  });

  @override
  Widget build(BuildContext context) {
    return switch (screen) {
      AssistantScreen.identity => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AssistantIdentityStep(hooks: hooks),
          const AssistantSectionDivider(),
          const AssistantSection(
            section: AssistantStep.address,
            required: false,
            child: AssistantAddressStep(),
          ),
        ],
      ),
      AssistantScreen.schooling => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AssistantSection(
            section: AssistantStep.previousYear,
            required: false,
            child: AssistantPreviousStep(),
          ),
          const AssistantSectionDivider(),
          AssistantSection(
            section: AssistantStep.target,
            required: true,
            child: AssistantTargetStep(
              // R5, REACTIVATE : la classe du dossier repris ne se change
              // pas ici.
              frozen: context.select<AssistantCubit, bool>(
                (c) => c.state.returning.attached?.targetFrozen ?? false,
              ),
            ),
          ),
        ],
      ),
      AssistantScreen.attachments => const AssistantAttachmentsStep(),
      AssistantScreen.guardians => AssistantGuardiansStep(hooks: hooks),
      AssistantScreen.fees => const AssistantFeesStep(),
      AssistantScreen.review => const AssistantReviewStep(),
    };
  }
}

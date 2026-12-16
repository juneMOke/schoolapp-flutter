import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/address/assistant_address_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/assistant_identity_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/previous/assistant_previous_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/target/assistant_target_step.dart';

/// Le contenu de la carte selon l'étape.
class AssistantStepBody extends StatelessWidget {
  final AssistantStep step;

  const AssistantStepBody({super.key, required this.step});

  @override
  Widget build(BuildContext context) => switch (step) {
    AssistantStep.identity => const AssistantIdentityStep(),
    AssistantStep.address => const AssistantAddressStep(),
    AssistantStep.previousYear => const AssistantPreviousStep(),
    AssistantStep.target => const AssistantTargetStep(),
    _ => const SizedBox.shrink(),
  };
}

import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';

/// Le contenu de la carte selon l'étape.
class AssistantStepBody extends StatelessWidget {
  final AssistantStep step;

  const AssistantStepBody({super.key, required this.step});

  @override
  Widget build(BuildContext context) => switch (step) {
    _ => const SizedBox.shrink(),
  };
}

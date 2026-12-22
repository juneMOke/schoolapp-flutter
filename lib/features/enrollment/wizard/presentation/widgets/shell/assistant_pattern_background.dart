import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';

/// Le fond des écrans de l'assistant (maquette v2.2) : papier clair et
/// filigrane Kuba, immobile derrière ce qui défile.
class AssistantPatternBackground extends StatelessWidget {
  final Widget child;

  const AssistantPatternBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.surface,
    child: Stack(
      fit: StackFit.expand,
      children: [const KubaPatternLayer(), child],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/app_bars/dark_bar_parts.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';

/// Le filet or en tête des surfaces sombres (maquette v2.2) : plein à gauche,
/// fondu avant le milieu ; [centered] (écran de fin), fondu aux deux bouts.
class AssistantGoldAccent extends StatelessWidget {
  final bool centered;

  const AssistantGoldAccent({super.key, this.centered = false});

  @override
  Widget build(BuildContext context) {
    final clear = AppColors.orDoux.withValues(alpha: 0);
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: GoldDivider(
        height: AppDimensions.asstPreviewAccent,
        colors: centered
            ? [clear, AppColors.orDoux, clear]
            : [AppColors.orDoux, clear, clear],
      ),
    );
  }
}

class AssistantDarkSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const AssistantDarkSurface({
    super.key,
    required this.child,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.brCard,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.bleuProfond, AppColors.bleuArdoise],
        ),
      ),
      child: Stack(
        children: [
          const KubaPatternLayer(),
          const AssistantGoldAccent(),
          Padding(padding: padding, child: child),
        ],
      ),
    ),
  );
}

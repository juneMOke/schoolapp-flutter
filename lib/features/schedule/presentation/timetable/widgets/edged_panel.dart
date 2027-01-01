import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/color_mix.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// Un cadre arrondi au liseré gauche coloré, sur un voile pâle de sa teinte :
/// la séance, le cours à placer, la carte de répartition, le bandeau d'un jour
/// sans cours.
class EdgedPanel extends StatelessWidget {
  final Color tone;
  final Widget child;
  final BorderRadius radius;
  final double edge;

  /// Le voile de la teinte sur le fond ; faux : fond blanc.
  final bool tinted;

  /// Le bord prend la teinte pleine (cours repéré).
  final bool strong;

  const EdgedPanel({
    super.key,
    required this.tone,
    required this.child,
    this.radius = AppRadius.brMd,
    this.edge = AppDimensions.timetableCardEdge,
    this.tinted = true,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: strong
          ? tone
          : ColorMix.mix(
              AppColors.surfaceRaised,
              tinted ? tone : AppColors.border,
              tinted ? 0.4 : 1,
            ),
      borderRadius: radius,
    ),
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        // Le liseré : la teinte pleine, à gauche, dans l'arrondi du cadre.
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: radius.topLeft.x * 2,
          child: DecoratedBox(
            decoration: BoxDecoration(color: tone, borderRadius: radius),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            edge,
            strong ? AppDimensions.timetableLinkedRingWidth : 1,
            strong ? AppDimensions.timetableLinkedRingWidth : 1,
            strong ? AppDimensions.timetableLinkedRingWidth : 1,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              color: AppColors.surfaceRaised,
              gradient: tinted
                  ? LinearGradient(
                      colors: [
                        ColorMix.mix(
                          AppColors.surfaceRaised,
                          tone,
                          AppDimensions.timetableToneSurfaceShare,
                        ),
                        ColorMix.mix(AppColors.surfaceRaised, tone, 0.04),
                      ],
                    )
                  : null,
            ),
            child: child,
          ),
        ),
      ],
    ),
  );
}

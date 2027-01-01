import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// La carte d'un écran de l'assistant (maquette v2.2, D3) : en-tête teinté
/// qui s'efface vers la droite, bordé à gauche par la couleur de l'étape ;
/// médaillon, « Étape n sur 6 · … », question et phrase d'aide.
class AssistantStepCard extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final Color tone;
  final IconData icon;
  final Widget child;

  const AssistantStepCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      borderRadius: AppRadius.brCard,
      boxShadow: AppElevation.shadowStepCard,
    ),
    child: Container(
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.stepCardBody),
            child: child,
          ),
        ],
      ),
    ),
  );

  Widget _header() => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [tone.withValues(alpha: 0.12), tone.withValues(alpha: 0)],
        stops: const [0, 0.7],
      ),
      border: const Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Stack(
      children: [
        Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          width: AppDimensions.asstCardRail,
          child: ColoredBox(color: tone),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.stepCardBody,
            vertical: AppSpacing.lg,
          ),
          child: Row(
            children: [
              _medallion(),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow,
                      style: AppTypography.labelMedium.copyWith(
                        color: tone,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      title,
                      style: AppTypography.titleLarge.copyWith(
                        fontFamily: 'Lora',
                        fontWeight: FontWeight.w600,
                        color: AppColors.bleuProfond,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs / 2),
                      Text(
                        subtitle,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _medallion() => Container(
    width: AppDimensions.asstCardMedallion,
    height: AppDimensions.asstCardMedallion,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [tone, Color.lerp(tone, AppColors.bleuProfond, 0.35)!],
      ),
      borderRadius: AppRadius.brMd,
      boxShadow: [
        BoxShadow(
          color: tone.withValues(alpha: 0.35),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Icon(icon, color: AppColors.textOnDark),
  );
}

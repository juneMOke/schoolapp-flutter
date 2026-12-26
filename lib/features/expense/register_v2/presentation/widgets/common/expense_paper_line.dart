import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une pièce de papier dans une popin : sa vignette, son nom, une phrase, et
/// un geste à droite — dessous quand la place manque.
class ExpensePaperLine extends StatelessWidget {
  final Widget thumb;
  final InlineSpan title;
  final String hint;
  final Color? hintColor;
  final Widget? action;

  const ExpensePaperLine({
    super.key,
    required this.thumb,
    required this.title,
    required this.hint,
    this.hintColor,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final words = Row(
      spacing: AppSpacing.md,
      children: [
        thumb,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                title,
                style: AppTypography.depAction.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.bleuProfond,
                ),
              ),
              Text(
                hint,
                style: AppTypography.bodySmall.copyWith(
                  color: hintColor ?? AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final action = this.action;
    if (action == null) return words;
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth <
              MediaQuery.textScalerOf(
                context,
              ).scale(AppDimensions.depPaySourceStack)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [words, action],
            )
          : Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(child: words),
                action,
              ],
            ),
    );
  }
}

/// Un carré clair à icône, ou l'image elle-même.
class ExpensePaperThumb extends StatelessWidget {
  final double size;
  final IconData icon;
  final Color color;
  final Color fill;
  final Widget? image;

  const ExpensePaperThumb({
    super.key,
    required this.icon,
    this.size = AppDimensions.depSheetThumb,
    this.color = AppColors.textMuted,
    this.fill = AppColors.depDialogBody,
    this.image,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: fill,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.depDialogLine),
    ),
    child:
        image ?? Icon(icon, size: AppDimensions.depMedallionIcon, color: color),
  );
}

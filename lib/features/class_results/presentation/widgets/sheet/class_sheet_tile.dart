import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une carte blanche de la fiche, avec son titre et une précision à droite.
class ClassSheetCard extends StatelessWidget {
  final String title;
  final String hint;
  final Widget child;

  const ClassSheetCard({
    super.key,
    required this.title,
    required this.hint,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => _Frame(
    padding: const EdgeInsets.all(AppDimensions.rdTilePad),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          children: [
            Text(
              title,
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.bleuProfond,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
            Text(
              hint,
              style: AppTypography.rdMicro.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.rdFriseGap),
        child,
      ],
    ),
  );
}

/// Un des trois chiffres de la fiche.
class ClassSheetTile extends StatelessWidget {
  final String label;
  final String value;
  final Color ink;

  const ClassSheetTile({
    super.key,
    required this.label,
    required this.value,
    required this.ink,
  });

  @override
  Widget build(BuildContext context) => _Frame(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppDimensions.rdFriseGap - 1,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.rdMicro.copyWith(color: AppColors.textMutedAa),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTypography.rdFriseValue.copyWith(
              fontSize: AppTypography.titleLarge.fontSize,
              color: ink,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Frame extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _Frame({required this.padding, required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppDimensions.rdFigureRadius),
      border: Border.all(color: AppColors.rdNeutralCell),
    ),
    child: Padding(padding: padding, child: child),
  );
}

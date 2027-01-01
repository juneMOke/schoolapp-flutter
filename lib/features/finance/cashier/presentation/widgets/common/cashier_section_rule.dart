import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Le filet sous la tête d'un panneau : gris-bleu à gauche, effacé à droite.
class CashierSectionRule extends StatelessWidget {
  const CashierSectionRule({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      vertical: AppSpacing.sm + AppSpacing.xs,
    ),
    child: SizedBox(
      height: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.finBillRule,
              AppColors.finBillRule.withValues(alpha: 0),
            ],
            stops: const [AppDimensions.insSectionFiletFadeStop / 2, 1],
          ),
        ),
      ),
    ),
  );
}

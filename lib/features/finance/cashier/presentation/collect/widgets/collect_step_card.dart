import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';

/// Une étape numérotée de l'encaissement : pastille, titre en Lora, consigne.
class CollectStepCard extends StatelessWidget {
  final int number;
  final String title;
  final String hint;
  final Widget child;

  const CollectStepCard({
    super.key,
    required this.number,
    required this.title,
    required this.hint,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
      border: Border.all(color: AppColors.border),
      boxShadow: AppElevation.shadowCard,
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppDimensions.finCollectHeadPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Row(
              children: [
                CircleAvatar(
                  radius: AppDimensions.finCollectStepBadge / 2,
                  backgroundColor: AppColors.financeInk,
                  child: Text(
                    '$number',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.orDoux,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + AppSpacing.xs / 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: CollectLook.serif(
                          AppColors.financeInk,
                          AppDimensions.finCollectStepTitle,
                        ),
                      ),
                      Text(
                        hint,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    ),
  );
}

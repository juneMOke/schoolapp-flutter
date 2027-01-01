import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le pied d'un tableau : « Total · 12 agents », et ses montants. Il passe à la
/// ligne quand la place manque.
class PaymentTableTotal extends StatelessWidget {
  final String label;
  final String muted;
  final String? strong;

  const PaymentTableTotal({
    super.key,
    required this.label,
    required this.muted,
    this.strong,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Container(
      width: double.infinity,
      color: AppColors.surfaceAlt,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.xs,
          children: [
            Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text.rich(
              TextSpan(
                text: muted,
                children: [
                  if (strong case final strong?)
                    TextSpan(
                      text: ' · $strong',
                      style: style.copyWith(
                        color: AppColors.financeInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              style: style,
            ),
          ],
        ),
      ),
    );
  }
}

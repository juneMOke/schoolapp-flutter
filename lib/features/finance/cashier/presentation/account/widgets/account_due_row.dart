import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une tranche de « Où en est… » : la bande du frais, son titre, la date (en
/// rouge si elle est en retard) et le montant qui reste.
class AccountDueRow extends StatelessWidget {
  final String title;
  final String detail;
  final String amount;
  final Color edge;
  final bool late;

  const AccountDueRow({
    super.key,
    required this.title,
    required this.detail,
    required this.amount,
    required this.edge,
    this.late = false,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$title, $detail, $amount',
    excludeSemantics: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: late
              ? AppColors.finBillAccountLateBorder
              : AppColors.finBillCardBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + AppSpacing.xs / 2,
          vertical: AppSpacing.sm + AppSpacing.xs / 4,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: edge,
                  borderRadius: AppRadius.brSm,
                ),
                child: const SizedBox(width: AppDimensions.finBillDueEdge),
              ),
              const SizedBox(width: AppSpacing.sm + AppSpacing.xs / 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: AppTypography.finance.copyWith(
                        color: AppColors.financeInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs / 2),
                    Text(
                      detail,
                      style: AppTypography.labelSmall.copyWith(
                        fontWeight: FontWeight.w400,
                        color: late ? AppColors.error : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Center(
                child: Text(
                  amount,
                  style: AppTypography.finance.copyWith(
                    color: late ? AppColors.error : AppColors.financeInk,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

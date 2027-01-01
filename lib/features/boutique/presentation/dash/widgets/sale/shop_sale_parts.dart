import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une section blanche de la fiche.
class ShopSaleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color border;
  final Color ink;
  final List<Widget> children;

  const ShopSaleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
    this.border = AppColors.border,
    this.ink = AppColors.financeInk,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brCard,
      border: Border.all(color: border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: AppDimensions.finFeesEditIcon,
              color: ink == AppColors.financeInk ? AppColors.bleuArdoise : ink,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: AppTypography.titleSmall.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        ...children,
      ],
    ),
  );
}

/// « Mode      Espèces, comptant ».
class ShopSaleField extends StatelessWidget {
  final String label;
  final String value;

  const ShopSaleField(this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.finance.copyWith(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Un bandeau rouge : vente annulée, geste refusé.
class ShopSaleNotice extends StatelessWidget {
  final String text;
  final String detail;

  const ShopSaleNotice.danger(this.text, {super.key, this.detail = ''});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.finDashCancelSoft,
        borderRadius: AppRadius.brMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.block_rounded,
            size: AppDimensions.finFeesEditIcon,
            color: AppColors.finDashCancel,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: AppTypography.finance.copyWith(
                    color: AppColors.finDashCancel,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.financeBodyInk,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

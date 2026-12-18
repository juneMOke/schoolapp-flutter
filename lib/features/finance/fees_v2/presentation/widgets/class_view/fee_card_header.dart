import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_tone.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête d'une carte de frais : nom, pastille de devise, « en une fois »
/// ou « n échéances », total, chevron (M8) et crayon.
class FeeCardHeader extends StatelessWidget {
  final ClassFee fee;
  final Color amountInk;
  final bool collapsed;
  final VoidCallback onToggle;
  final VoidCallback? onEdit;

  const FeeCardHeader({
    super.key,
    required this.fee,
    required this.amountInk,
    required this.collapsed,
    required this.onToggle,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (pillBg, pillInk) = FinFeesTone.ofCurrency(fee.item.currency);
    final count = fee.installments.length;
    final onEdit = this.onEdit;
    final amount = Text(
      FinFeesText.money(fee.total),
      style: AppTypography.titleMedium.copyWith(
        color: amountInk,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    // Sous [AppDimensions.finFeesInstallmentStackMax], le total passe sous le
    // nom : les deux boutons gardent leur place (360, texte ×1,3).
    return LayoutBuilder(
      builder: (context, c) {
        final stacked = c.maxWidth < AppDimensions.finFeesInstallmentStackMax;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fee.item.name,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppDimensions.finFeesPillPadV,
                        ),
                        decoration: BoxDecoration(
                          color: pillBg,
                          borderRadius: AppRadius.brPill,
                        ),
                        child: Text(
                          FinFeesText.currencyWord(fee.item.currency, l10n),
                          style: AppTypography.labelSmall.copyWith(
                            color: pillInk,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        count <= 1
                            ? l10n.finFeesOnce
                            : l10n.finFeesInstallmentCount(count),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (stacked) ...[
                    const SizedBox(height: AppSpacing.xs),
                    amount,
                  ],
                ],
              ),
            ),
            if (!stacked) ...[const SizedBox(width: AppSpacing.sm), amount],
            IconButton(
              tooltip: l10n.finFeesFoldA11y(fee.item.name),
              onPressed: onToggle,
              icon: AnimatedRotation(
                turns: collapsed ? AppDimensions.finFeesChevronHalfTurn : 0,
                duration: etDuration(context, AppMotion.chevronTurn),
                child: const Icon(
                  Icons.keyboard_arrow_up_rounded,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            if (onEdit != null)
              IconButton(
                tooltip: l10n.finFeesEditFeeA11y(fee.item.name),
                onPressed: onEdit,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.terreCuiteSoft,
                  side: const BorderSide(color: AppColors.finFeesNextBorder),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.brMd,
                  ),
                ),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: AppDimensions.finFeesEditIcon,
                  color: AppColors.terreCuite,
                ),
              ),
          ],
        );
      },
    );
  }
}

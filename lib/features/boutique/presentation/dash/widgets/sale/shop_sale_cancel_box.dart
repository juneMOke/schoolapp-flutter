import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_labels.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/sale/shop_sale_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/boutique_choice_chip.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:flutter/services.dart';

/// « Annuler cette vente » : ses effets, le motif obligatoire, une précision.
class ShopSaleCancelBox extends StatelessWidget {
  final List<Money> amounts;

  /// La monnaie rendue, à reprendre au parent.
  final Money? changeGiven;
  final SaleCancelReason? reason;
  final TextEditingController note;
  final bool enabled;
  final ValueChanged<SaleCancelReason> onReason;

  const ShopSaleCancelBox({
    super.key,
    required this.amounts,
    required this.changeGiven,
    required this.reason,
    required this.note,
    required this.enabled,
    required this.onReason,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EtRiseIn(
      duration: AppMotion.entrance,
      offset: const Offset(0, -AppDimensions.boutiqueStockDropBlock),
      child: ShopSaleCard(
        icon: Icons.warning_amber_rounded,
        title: l10n.shopSaleCancelTitle,
        ink: AppColors.finDashCancel,
        border: AppColors.finDashCancel,
        children: [
          Text(
            l10n.shopSaleCancelBody(ShopDashLabels.collected(amounts)),
            style: AppTypography.finance.copyWith(
              color: AppColors.financeBodyInk,
            ),
          ),
          if (changeGiven case final change?)
            Text(
              l10n.shopSaleCancelChange(MoneyFormat.compact(change)),
              style: AppTypography.finance.copyWith(
                color: AppColors.financeBodyInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          Text(
            l10n.shopSaleCancelReason,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final r in SaleCancelReason.values)
                BoutiqueChoiceChip(
                  label: l10n.shopSaleReason(r.wire),
                  selected: r == reason,
                  fill: AppColors.finDashCancel,
                  onTap: enabled ? () => onReason(r) : null,
                ),
            ],
          ),
          EteeloTextInput(
            controller: note,
            label: l10n.shopSaleCancelNote,
            placeholder: l10n.shopSaleCancelNote,
            hideLabel: true,
            enabled: enabled,
            minLines: 2,
            maxLines: 4,
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                AppConstants.shopCancelNoteMaxLength,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

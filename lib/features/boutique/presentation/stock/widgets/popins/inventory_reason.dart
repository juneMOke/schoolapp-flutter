import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/boutique_choice_chip.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le motif d'un écart, obligatoire (BOU-03).
class InventoryReason extends StatelessWidget {
  final InventoryGapReason? selected;
  final ValueChanged<InventoryGapReason>? onSelected;

  const InventoryReason({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onSelected = this.onSelected;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.orDoux),
        boxShadow: AppElevation.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PopinCardTitle(
            icon: Icons.warning_amber_rounded,
            label: l10n.boutiqueStockReason,
            iconColor: AppColors.gestureWarn,
            color: AppColors.gestureWarn,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.tight,
            runSpacing: AppSpacing.xs,
            children: [
              for (final reason in InventoryGapReason.values)
                BoutiqueChoiceChip(
                  label: BoutiqueStockText.reason(reason, l10n),
                  selected: selected == reason,
                  fill: AppColors.gestureWarn,
                  onTap: onSelected == null ? null : () => onSelected(reason),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

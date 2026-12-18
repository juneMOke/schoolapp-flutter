import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_date_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une échéance de la fenêtre : rang, date, montant, corbeille. Étroite
/// (Q6) : la date sur une ligne, le montant et la corbeille dessous.
class FeeEditorInstallmentRow extends StatelessWidget {
  final int index;
  final DateTime? day;
  final TextEditingController amount;
  final String amountLabel;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool narrow;

  /// Les libellés ne se dessinent qu'au-dessus de la première ligne (en-tête
  /// de colonnes) ; les lecteurs d'écran les lisent partout.
  final bool showLabels;
  final ValueChanged<DateTime> onDay;
  final VoidCallback? onRemove;

  const FeeEditorInstallmentRow({
    super.key,
    required this.index,
    required this.day,
    required this.amount,
    required this.amountLabel,
    required this.firstDate,
    required this.lastDate,
    required this.narrow,
    required this.showLabels,
    required this.onDay,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = showLabels || narrow;
    final date = EteeloDateInput(
      label: l10n.finFeesEditorDueDate,
      hideLabel: !labels,
      placeholder: l10n.dateHint,
      value: day,
      firstDate: firstDate,
      lastDate: lastDate,
      onChanged: (d) {
        if (d != null) onDay(d);
      },
    );
    final money = EteeloTextInput(
      controller: amount,
      label: amountLabel,
      hideLabel: !labels,
      placeholder: '0',
      keyboardType: EteeloTextInputType.number,
    );
    final remove = Padding(
      padding: EdgeInsets.only(
        top: labels ? AppDimensions.finFeesEditorLabelOffset : 0,
      ),
      child: IconButton(
        tooltip: l10n.finFeesEditorRemoveInstallment(index + 1),
        onPressed: onRemove,
        style: IconButton.styleFrom(
          side: BorderSide(
            color: onRemove == null
                ? AppColors.border
                : AppColors.finFeesDueBorder,
          ),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
        ),
        icon: Icon(
          Icons.delete_outline_rounded,
          color: onRemove == null
              ? AppColors.finFeesDueBorder
              : AppColors.finFeesDueInk,
        ),
      ),
    );
    final badge = Padding(
      padding: EdgeInsets.only(
        top: labels ? AppDimensions.finFeesEditorLabelOffset : 0,
      ),
      child: Container(
        width: AppDimensions.finFeesRankBadge,
        height: AppDimensions.minTouchTarget,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.bleuArdoiseSoft,
          borderRadius: AppRadius.brSm,
        ),
        child: Text(
          '${index + 1}',
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.bleuArdoise,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
    if (narrow) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          badge,
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              children: [
                date,
                const SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: money),
                    const SizedBox(width: AppSpacing.sm),
                    remove,
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        badge,
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: date),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: money),
        const SizedBox(width: AppSpacing.sm),
        remove,
      ],
    );
  }
}

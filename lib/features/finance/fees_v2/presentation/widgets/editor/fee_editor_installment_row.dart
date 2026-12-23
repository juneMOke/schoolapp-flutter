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
    required this.onDay,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = EteeloDateInput(
      label: l10n.finFeesEditorDueDate,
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
      placeholder: '0',
      keyboardType: EteeloTextInputType.number,
    );
    final remove = Padding(
      padding: const EdgeInsets.only(
        top: AppDimensions.finFeesEditorLabelOffset,
      ),
      child: IconButton(
        tooltip: l10n.finFeesEditorRemoveInstallment(index + 1),
        onPressed: onRemove,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(AppDimensions.finFeesPencil),
          minimumSize: const Size.square(AppDimensions.finFeesPencil),
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.standard,
          tapTargetSize: MaterialTapTargetSize.padded,
          backgroundColor: AppColors.surfaceRaised,
          side: BorderSide(
            color: onRemove == null
                ? AppColors.border
                : AppColors.finFeesDueBorder,
          ),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
        ),
        icon: Icon(
          Icons.delete_outline_rounded,
          size: AppDimensions.finFeesEditIcon,
          color: onRemove == null
              ? AppColors.finFeesDueBorder
              : AppColors.finFeesDueInk,
        ),
      ),
    );
    final badge = Padding(
      padding: const EdgeInsets.only(
        top: AppDimensions.finFeesEditorLabelOffset,
      ),
      child: SizedBox(
        height: AppDimensions.minTouchTarget,
        child: Center(
          child: Container(
            width: AppDimensions.finFeesRankBadge,
            height: AppDimensions.finFeesRankBadge,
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
        ),
      ),
    );
    if (narrow) {
      return Padding(
        padding: _pad,
        child: Row(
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
        ),
      );
    }
    return Padding(
      padding: _pad,
      child: Row(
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
      ),
    );
  }

  static const _pad = EdgeInsets.only(
    top: AppSpacing.sm,
    bottom: AppDimensions.finFeesMarkerGap,
  );
}

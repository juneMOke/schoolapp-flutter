import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La barre de sélection (spec B14) : « n sélectionnés », imprimer la
/// sélection, la marquer comme remise (ou annuler la remise du jour).
/// Apparaît en fondu.
class BulletinsSelectionBar extends StatelessWidget {
  final int count;
  final VoidCallback? onPrint;
  final VoidCallback? onDeliver;
  final VoidCallback? onCancelDelivery;
  final VoidCallback onClear;
  final bool printing;
  final bool delivering;

  const BulletinsSelectionBar({
    super.key,
    required this.count,
    required this.onPrint,
    required this.onDeliver,
    required this.onCancelDelivery,
    required this.onClear,
    this.printing = false,
    this.delivering = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visible = count > 0;
    final bar = Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spacingM),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingM,
        vertical: AppDimensions.spacingS,
      ),
      decoration: BoxDecoration(
        color: AppColors.rtbCurrentSoft,
        borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
        border: Border.all(color: AppColors.rtbCurrentBorder),
      ),
      child: Wrap(
        spacing: AppDimensions.spacingS,
        runSpacing: AppDimensions.spacingS,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            l10n.bulletinsSelectedCount(count),
            style: AppTextStyles.bodyStrong.copyWith(
              color: AppColors.rtbCurrentText,
            ),
          ),
          EteeloButton.secondary(
            label: l10n.bulletinsPrintSelection,
            icon: Icons.print_outlined,
            size: EteeloButtonSize.compact,
            fullWidth: false,
            isLoading: printing,
            onPressed: onPrint,
          ),
          if (onDeliver != null)
            EteeloButton.success(
              label: l10n.bulletinsMarkDelivered,
              icon: Icons.check,
              size: EteeloButtonSize.compact,
              fullWidth: false,
              isLoading: delivering,
              onPressed: onDeliver,
            ),
          if (onCancelDelivery != null)
            EteeloButton.ghost(
              label: l10n.bulletinsCancelDelivery,
              icon: Icons.undo,
              size: EteeloButtonSize.compact,
              fullWidth: false,
              onPressed: delivering ? null : onCancelDelivery,
            ),
          EteeloButton.ghost(
            label: l10n.bulletinsClearSelection,
            size: EteeloButtonSize.compact,
            fullWidth: false,
            onPressed: onClear,
          ),
        ],
      ),
    );
    return AnimatedSize(
      duration: resultsMotion(context) ? AppMotion.standard : Duration.zero,
      curve: AppMotion.outCurve,
      alignment: Alignment.topCenter,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: resultsMotion(context) ? AppMotion.layout : Duration.zero,
        child: visible ? bar : const SizedBox(width: double.infinity),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La sélection (R12) : combien, l'imprimer, la marquer comme remise — ou
/// annuler la remise du jour.
class BulletinsSelectionBar extends StatelessWidget {
  final int count;
  final VoidCallback? onPrint;

  /// `null` : pas le droit, ou rien à remettre dans la sélection.
  final VoidCallback? onDeliver;
  final VoidCallback? onCancelDelivery;
  final VoidCallback onClear;

  const BulletinsSelectionBar({
    super.key,
    required this.count,
    required this.onPrint,
    required this.onDeliver,
    required this.onCancelDelivery,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final motion = resultsMotion(context);
    return AnimatedSize(
      duration: motion ? AppMotion.selectionBar : Duration.zero,
      curve: AppMotion.outCurve,
      alignment: Alignment.topCenter,
      child: count == 0
          ? const SizedBox(width: double.infinity)
          : EtRiseIn(child: _bar(context)),
    );
  }

  Widget _bar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppDimensions.rdFriseGap),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: const BoxDecoration(
        color: AppColors.rdAlertBlue,
        borderRadius: AppRadius.brMd,
      ),
      child: Wrap(
        spacing: AppDimensions.rdFriseGap,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            l10n.bulletinsSelectedCount(count),
            style: AppTypography.resultsBannerControl.copyWith(
              color: AppColors.bleuProfond,
            ),
          ),
          ResultsBoardButton(
            icon: Icons.print_outlined,
            label: l10n.bulletinsPrintSelection,
            height: AppDimensions.rdFilterHeight,
            onPressed: onPrint,
          ),
          if (onDeliver != null)
            ResultsBoardButton(
              icon: Icons.check_rounded,
              label: l10n.bulletinsMarkDelivered,
              height: AppDimensions.rdFilterHeight,
              onPressed: onDeliver,
            ),
          if (onCancelDelivery != null)
            ResultsBoardButton(
              icon: Icons.undo_rounded,
              label: l10n.bulletinsCancelDelivery,
              height: AppDimensions.rdFilterHeight,
              onPressed: onCancelDelivery,
            ),
          TextButton(
            onPressed: onClear,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.bleuArdoise,
              minimumSize: Size(
                0,
                pointerTarget(context, AppDimensions.rdFilterHeight),
              ),
              textStyle: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
              ),
            ),
            child: Text(l10n.bulletinsClearSelection),
          ),
        ],
      ),
    );
  }
}

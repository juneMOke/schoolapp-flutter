import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Supprimer ce frais » (R6), puis la confirmation dans la fenêtre : ce
/// qui reste (les paiements reçus) et ce qui change pour les élèves (U6,
/// U11) ; « Garder le frais » / « Supprimer ».
class FeeEditorDelete extends StatelessWidget {
  final String feeName;
  final String levelName;
  final bool confirming;
  final bool busy;
  final VoidCallback onAsk;
  final VoidCallback onKeep;
  final VoidCallback onConfirm;

  const FeeEditorDelete({
    super.key,
    required this.feeName,
    required this.levelName,
    required this.confirming,
    required this.busy,
    required this.onAsk,
    required this.onKeep,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!confirming) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: busy ? null : onAsk,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.finFeesDueInk,
            textStyle: FinFeesType.strong,
            minimumSize: const Size(0, AppDimensions.minTouchTarget),
          ),
          icon: const Icon(
            Icons.delete_outline_rounded,
            size: AppDimensions.finFeesEditIcon,
          ),
          label: Text(l10n.finFeesEditorDelete),
        ),
      );
    }
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.finFeesDueRow,
          borderRadius: AppRadius.brLg,
          border: Border.all(color: AppColors.finFeesDueBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.finFeesEditorDeleteTitle(feeName, levelName),
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.finFeesDueInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.finFeesEditorDeleteMessage,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.financeInk,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.finFeesEditorDeleteRetro,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                EteeloButton.secondary(
                  label: l10n.finFeesEditorKeep,
                  fullWidth: false,
                  onPressed: busy ? null : onKeep,
                ),
                EteeloButton.danger(
                  label: l10n.finFeesEditorConfirmDelete,
                  icon: Icons.delete_outline_rounded,
                  fullWidth: false,
                  isLoading: busy,
                  onPressed: busy ? null : onConfirm,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

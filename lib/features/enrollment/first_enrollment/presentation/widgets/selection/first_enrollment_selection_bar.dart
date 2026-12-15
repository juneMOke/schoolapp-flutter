import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un geste de la barre : `null` le masque (droit absent) ; [enabled] faux
/// le grise avec [reason] au survol (plafond, hors ligne).
class FeSelectionGesture {
  final VoidCallback onPressed;
  final bool enabled;
  final String? reason;

  const FeSelectionGesture(this.onPressed, {this.enabled = true, this.reason});
}

/// La barre de la sélection (R10, img36) : bleu profond, « {n} élèves
/// sélectionnés », puis Imprimer les fiches · Excel · Désactiver ({n}) en or
/// · Annuler. Sur deux lignes au téléphone.
class FirstEnrollmentSelectionBar extends StatelessWidget {
  final int count;

  /// « Désactiver ({n}) » ne compte pas les déjà désactivés (A7).
  final int deactivatable;
  final FeSelectionGesture? print;
  final FeSelectionGesture? excel;
  final FeSelectionGesture? deactivate;
  final VoidCallback onCancel;

  const FirstEnrollmentSelectionBar({
    super.key,
    required this.count,
    required this.deactivatable,
    required this.print,
    required this.excel,
    required this.deactivate,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    KubaBannerAction gesture(
      FeSelectionGesture g,
      String label,
      IconData icon, {
      bool gold = false,
    }) => KubaBannerAction(
      label: label,
      icon: icon,
      onPressed: g.enabled ? g.onPressed : null,
      tooltip: g.enabled ? null : g.reason,
      fill: gold ? AppColors.rtbGold : null,
      ink: gold ? AppColors.bleuProfond : null,
    );
    final print = this.print;
    final excel = this.excel;
    final deactivate = this.deactivate;
    final actions = [
      if (print != null)
        gesture(print, l10n.feSelectionPrint, Icons.print_outlined),
      if (excel != null)
        gesture(excel, l10n.exportExcel, Icons.download_outlined),
      if (deactivate != null && deactivatable > 0)
        gesture(
          deactivate,
          l10n.feSelectionDeactivate(deactivatable),
          Icons.person_remove_outlined,
          gold: true,
        ),
      KubaBannerAction(
        label: l10n.feSelectionCancel,
        icon: Icons.close,
        onPressed: onCancel,
      ),
    ];
    final title = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.check_circle_outline,
          color: AppColors.rtbGold,
          size: AppDimensions.kubaBannerActionIcon,
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            l10n.feSelectedCount(count),
            style: AppTypography.titleSmall.copyWith(
              color: AppColors.kubaBannerOn,
            ),
          ),
        ),
      ],
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: Material(
        color: AppColors.bleuProfond,
        elevation: AppDimensions.feSelectionBarElevation,
        borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              final wrap = Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                alignment: WrapAlignment.end,
                children: actions,
              );
              if (box.maxWidth < AppBreakpoints.searchUnfoldMin) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    title,
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: wrap,
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: title),
                  const SizedBox(width: AppSpacing.md),
                  wrap,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/panels/bulletins_prep_missing.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/panels/bulletins_seal_first.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Avant de sceller » (spec B8) : combien de bulletins sont complets,
/// le bouton de scellement (ou l'étape à sceller d'abord), la saisie des
/// notes ; à droite, ce qui manque encore.
class BulletinsPrepPanel extends StatelessWidget {
  final BulletinUnite unite;
  final BulletinsPreparation? preparation;
  final bool loading;

  /// L'étape à sceller avant celle-ci, si ce n'est pas elle.
  final BulletinUnite? blockedBy;

  /// `null` : pas le droit de sceller, ou rien à sceller.
  final VoidCallback? onSeal;
  final VoidCallback onGoToNext;
  final VoidCallback? onOpenEntry;
  final bool sealing;

  /// L'état d'erreur partagé, quand la préparation n'a pu être lue.
  final Widget? error;

  const BulletinsPrepPanel({
    super.key,
    required this.unite,
    required this.preparation,
    required this.loading,
    required this.blockedBy,
    required this.onSeal,
    required this.onGoToNext,
    required this.onOpenEntry,
    this.sealing = false,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = preparation;
    final ready = p != null && p.bulletinsIncomplets == 0;
    return ResultsPanel(
      icon: Icons.checklist_rtl,
      tone: AppColors.terreCuite,
      toneSoft: AppColors.terreCuiteSoft,
      title: l10n.bulletinsPrepTitle(BulletinsFormat.unite(l10n, unite)),
      subtitle: p == null
          ? null
          : ready
          ? l10n.bulletinsPrepSubtitleReady
          : l10n.bulletinsPrepSubtitle,
      child: loading && p == null
          ? const EteeloSkeletonBox(
              height: AppDimensions.bulletinsStepHeight * 2,
            )
          : p == null && error != null
          ? error!
          : p == null
          ? Text(
              l10n.bulletinsPrepUnavailable,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final left = _Summary(
                  unite: unite,
                  preparation: p,
                  blockedBy: blockedBy,
                  onSeal: onSeal,
                  onGoToNext: onGoToNext,
                  onOpenEntry: onOpenEntry,
                  sealing: sealing,
                );
                final right = ready
                    ? _ReadyNote(total: p.total)
                    : BulletinsPrepMissing(preparation: p);
                if (constraints.maxWidth <
                    AppBreakpoints.classResultsCardsMax) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      left,
                      const SizedBox(height: AppDimensions.spacingL),
                      right,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: left),
                    const SizedBox(width: AppDimensions.spacingXL),
                    Expanded(flex: 3, child: right),
                  ],
                );
              },
            ),
    );
  }
}

class _Summary extends StatelessWidget {
  final BulletinUnite unite;
  final BulletinsPreparation preparation;
  final BulletinUnite? blockedBy;
  final VoidCallback? onSeal;
  final VoidCallback onGoToNext;
  final VoidCallback? onOpenEntry;
  final bool sealing;

  const _Summary({
    required this.unite,
    required this.preparation,
    required this.blockedBy,
    required this.onSeal,
    required this.onGoToNext,
    required this.onOpenEntry,
    required this.sealing,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = preparation;
    final ready = p.bulletinsIncomplets == 0;
    final blocked = blockedBy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppDimensions.spacingS,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            ResultsCount(
              value: p.complets.toDouble(),
              format: (v) => '${v.round()}',
              style: AppTextStyles.pageTitle.copyWith(
                fontSize: AppDimensions.bulletinsBigNumber,
                color: AppColors.bleuProfond,
                height: 1,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.spacingXS),
              child: Text(
                l10n.bulletinsPrepCompleteOf(p.total),
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingS),
        ResultsGauge(
          percent: p.total == 0 ? 0 : p.complets * 100 / p.total,
          color: ready ? AppColors.vertSavane : AppColors.warning,
          height: AppDimensions.bulletinsGauge,
        ),
        const SizedBox(height: AppDimensions.spacingL),
        if (blocked != null)
          BulletinsSealFirst(etape: blocked, onGo: onGoToNext)
        else if (onSeal != null || sealing)
          EteeloButton.primary(
            label: l10n.bulletinsPrepSeal(BulletinsFormat.unite(l10n, unite)),
            icon: Icons.lock_outline,
            fullWidth: true,
            isLoading: sealing,
            onPressed: onSeal,
          ),
        if (onOpenEntry != null) ...[
          const SizedBox(height: AppDimensions.spacingS),
          EteeloButton.ghost(
            label: l10n.bulletinsPrepOpenEntry,
            icon: Icons.edit_outlined,
            fullWidth: true,
            onPressed: onOpenEntry,
          ),
        ],
      ],
    );
  }
}

class _ReadyNote extends StatelessWidget {
  final int total;

  const _ReadyNote({required this.total});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppDimensions.spacingM),
    decoration: BoxDecoration(
      color: AppColors.rtbReadySurface,
      borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
      border: Border.all(color: AppColors.rtbReadyBorder),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.check_circle_outline,
          size: AppDimensions.detailMiniIconSize,
          color: AppColors.vertSavane,
        ),
        const SizedBox(width: AppDimensions.spacingS),
        Expanded(
          child: Text(
            AppLocalizations.of(context)!.bulletinsPrepAllReady(total),
            style: AppTextStyles.body.copyWith(color: AppColors.rtbUpInk),
          ),
        ),
      ],
    ),
  );
}

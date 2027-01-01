import 'package:school_app_flutter/features/bulletins/presentation/widgets/panels/bulletins_seal_first.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/panels/bulletins_prep_missing.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Avant de sceller » (R8) : combien de bulletins sont complets, le bouton
/// de scellement ou l'étape à sceller d'abord, et ce qui manque encore.
class BulletinsPrepPanel extends StatelessWidget {
  final BulletinUnite unite;
  final BulletinsPreparation? preparation;

  /// L'étape à sceller avant celle-ci, si ce n'est pas elle.
  final BulletinUnite? blockedBy;
  final bool canSeal;
  final bool sealing;
  final VoidCallback onSeal;
  final VoidCallback onGoToNext;

  /// `null` : sans le droit de saisir.
  final VoidCallback? onOpenEntry;

  /// L'état d'erreur, quand la préparation n'a pu être lue.
  final Widget? error;

  const BulletinsPrepPanel({
    super.key,
    required this.unite,
    required this.preparation,
    required this.blockedBy,
    required this.canSeal,
    required this.sealing,
    required this.onSeal,
    required this.onGoToNext,
    required this.onOpenEntry,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = preparation;
    final ready = p != null && p.bulletinsIncomplets == 0;
    return ResultsBoardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultsBoardHead(
            icon: Icons.checklist_rounded,
            ink: AppColors.terreCuite,
            soft: AppColors.rdAlertClay,
            line: AppColors.rdAlertClayLine,
            title: l10n.bulletinsPrepTitle(BulletinsFormat.unite(l10n, unite)),
            subtitle: unite.etat == BulletinUniteEtat.aVenir
                ? l10n.bulletinsPrepNotStarted
                : ready
                ? l10n.bulletinsPrepSubtitleReady
                : l10n.bulletinsPrepSubtitle,
          ),
          if (unite.etat == BulletinUniteEtat.aVenir)
            const SizedBox.shrink()
          else if (p == null)
            error ?? const EteeloBarRowsSkeleton(rows: 3)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final left = _Summary(panel: this, preparation: p);
                final right = ready
                    ? _ReadyNote(total: p.total)
                    : BulletinsPrepMissing(preparation: p);
                return constraints.maxWidth < AppBreakpoints.bulletinsTableMin
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppDimensions.rdTabPad,
                        children: [left, right],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.sectionGap,
                        children: [
                          Expanded(flex: 10, child: left),
                          Expanded(flex: 13, child: right),
                        ],
                      );
              },
            ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final BulletinsPrepPanel panel;
  final BulletinsPreparation preparation;

  const _Summary({required this.panel, required this.preparation});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = preparation;
    final blocked = panel.blockedBy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            ResultsCount(
              value: p.complets.toDouble(),
              format: (v) => '${v.round()}',
              style: AppTypography.rdRingFigure.copyWith(
                fontSize: AppDimensions.buBigNumber,
                color: AppColors.bleuProfond,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                l10n.bulletinsPrepCompleteOf(p.total),
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 0,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ResultsGauge(
          percent: p.total == 0 ? null : p.complets * 100 / p.total,
          color: p.bulletinsIncomplets == 0
              ? AppColors.rdReady
              : AppColors.rdTrackNow,
          track: AppColors.rdNeutralSoft,
          height: AppDimensions.buGauge,
          roundEnd: true,
        ),
        const SizedBox(height: AppDimensions.rdTilePad),
        if (blocked != null)
          BulletinsSealFirst(etape: blocked, onGo: panel.onGoToNext)
        else if (panel.canSeal)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ResultsBoardButton(
              primary: true,
              icon: Icons.lock_outline_rounded,
              label: panel.sealing
                  ? l10n.bulletinsRunningStarting
                  : l10n.bulletinsPrepSeal(
                      BulletinsFormat.unite(l10n, panel.unite),
                    ),
              onPressed: panel.sealing ? null : panel.onSeal,
            ),
          ),
        if (panel.onOpenEntry != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.tight),
              child: TextButton.icon(
                onPressed: panel.onOpenEntry,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.bleuArdoise,
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  textStyle: AppTypography.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                  ),
                ),
                icon: const Icon(Icons.edit_outlined, size: AppSpacing.lg),
                label: Text(l10n.bulletinsPrepOpenEntry),
              ),
            ),
          ),
      ],
    );
  }
}

class _ReadyNote extends StatelessWidget {
  final int total;

  const _ReadyNote({required this.total});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.rdRateWash,
      borderRadius: AppRadius.brMd,
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppDimensions.rdTilePad),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            size: AppDimensions.rdMedallionIcon,
            color: AppColors.rdReadyInk,
          ),
          const SizedBox(width: AppDimensions.rdFriseGap),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.bulletinsPrepAllReady(total),
              style: AppTypography.resultsBannerText.copyWith(
                color: AppColors.rdReadyInk,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_pill.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tabs.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_dash_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau : la question, l'effectif et l'ancienneté, « Ouvrir le
/// fichier », les tuiles et les deux onglets. Sans chiffres (chargement,
/// erreur, fichier vide), il ne garde que son titre et son bouton.
class HrDashBanner extends StatelessWidget {
  /// `null` pendant le chargement et en erreur.
  final HrStaffStats? stats;
  final String? yearName;
  final double width;

  /// Fiches et pièces qui n'ont pas quitté la tablette.
  final int pending;

  /// L'onglet affiché : la liste, ou la vue d'ensemble.
  final bool listShown;
  final HrRosterQuery query;

  /// Le nombre d'agents de la liste filtrée ; `null` tant qu'elle se lit.
  final int? listCount;
  final ValueChanged<bool> onTab;
  final HrDashAsk onAsk;
  final VoidCallback onOpenFile;

  const HrDashBanner({
    super.key,
    required this.stats,
    required this.yearName,
    required this.width,
    required this.pending,
    required this.listShown,
    required this.query,
    required this.listCount,
    required this.onTab,
    required this.onAsk,
    required this.onOpenFile,
  });

  static const _wide = EdgeInsets.fromLTRB(
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerTop,
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerInsetV,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = HrWindow.isNarrow(context);
    final figures = stats;
    final filled = figures != null && figures.headcount > 0 ? figures : null;
    return KubaBanner(
      stripe: false,
      goldFilet: true,
      child: Padding(
        padding: narrow ? EdgeInsets.zero : _wide,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(l10n, narrow),
            if (pending > 0) ...[
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Tooltip(
                  message: l10n.hrSyncPendingBody(stats?.source.name ?? ''),
                  triggerMode: TooltipTriggerMode.tap,
                  child: KubaBannerPill(
                    icon: Icons.cloud_off_outlined,
                    text: l10n.hrSyncPendingTitle(pending),
                  ),
                ),
              ),
            ],
            if (filled != null) ...[
              const SizedBox(height: AppSpacing.lg),
              HrDashTiles(
                stats: filled,
                width: width,
                active: listShown ? query : null,
                onAsk: onAsk,
              ),
              const SizedBox(height: AppSpacing.lg),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _tabs(l10n, narrow, filled),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tabs(AppLocalizations l10n, bool narrow, HrStaffStats filled) =>
      KubaBannerTabs<bool>(
        semanticsLabel: l10n.hrDashViewsA11y,
        expand: narrow,
        selected: listShown,
        onSelected: onTab,
        tabs: [
          KubaBannerTab(
            value: false,
            label: narrow
                ? l10n.hrDashViewOverviewShort
                : l10n.hrDashViewOverview,
            icon: Icons.grid_view_rounded,
          ),
          KubaBannerTab(
            value: true,
            label: narrow ? l10n.hrDashViewListShort : l10n.hrRosterTitle,
            icon: Icons.groups_outlined,
            count: query.isFiltering ? listCount : filled.headcount,
          ),
        ],
      );

  Widget _head(AppLocalizations l10n, bool narrow) {
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KubaBannerOvertitle(l10n.hrPersonnelEyebrow),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.hrDashTitle,
          style: AppTypography.serifTitle.copyWith(
            color: AppColors.kubaBannerOn,
            fontSize: narrow
                ? AppTypography.headlineMedium.fontSize
                : AppTypography.headlineLarge.fontSize,
          ),
        ),
        if (_intro(l10n) case final intro when intro.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            intro,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        ],
      ],
    );
    final button = KubaButton(
      label: l10n.hrDashboardActionOpenFile,
      icon: Icons.work_outline_rounded,
      height: AppDimensions.minTouchTarget,
      onPressed: onOpenFile,
    );
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          texts,
          const SizedBox(height: AppSpacing.md),
          button,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: texts),
        const SizedBox(width: AppSpacing.lg),
        button,
      ],
    );
  }

  /// Sans chiffres, pas de « 0 agent » qui se lirait comme un fichier vide.
  String _intro(AppLocalizations l10n) {
    final figures = stats;
    final average = figures?.averageSeniority;
    return [
      if (figures != null) l10n.hrAgentsCount(figures.headcount),
      if (yearName case final year?) l10n.hrDashYear(year),
      if (average != null)
        l10n.hrDashAverage(HrPersonnelLabels.decimal(l10n, average)),
    ].join(' · ');
  }
}

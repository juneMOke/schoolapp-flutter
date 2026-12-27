import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_segments.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tabs.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/dashboard/dashboard_period_tabs.dart';
import 'package:school_app_flutter/core/components/dashboard/dashboard_range_fields.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/entities/dashboard_period.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_dashboard_state.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_banner.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_network_pill.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau : la question, la période en toutes lettres, « Pointer », les
/// tuiles, les deux onglets et la période.
class DashBanner extends StatelessWidget {
  final HrPresenceDashboardState state;

  /// « Ce mois · septembre 2026 ».
  final String periodLabel;
  final double width;

  /// Faux au premier chargement, sur un premier échec et quand le fichier du
  /// personnel est vide : le bandeau ne garde que sa tête.
  final bool controls;
  final bool? deducted;
  final bool agentsShown;
  final DateTime? yearStart;
  final ValueChanged<bool> onTab;
  final ValueChanged<DashboardPeriod> onPeriod;
  final ValueChanged<DashboardWindow> onRange;

  /// `null` : le compte ne pointe pas.
  final VoidCallback? onMark;

  /// La tuile des non-pointés : le registre du premier jour à compléter.
  final VoidCallback onUnscored;
  final VoidCallback onRecap;

  const DashBanner({
    super.key,
    required this.state,
    required this.periodLabel,
    required this.width,
    required this.controls,
    required this.deducted,
    required this.agentsShown,
    required this.yearStart,
    required this.onTab,
    required this.onPeriod,
    required this.onRange,
    required this.onMark,
    required this.onUnscored,
    required this.onRecap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dashboard = state.dashboard;
    final window = state.window;
    // Sans jour de classe ni agent, « 0 » se lirait comme un résultat.
    final empty =
        dashboard != null &&
        (dashboard.classDays == 0 || dashboard.staffCount == 0);
    return HrPresenceBanner(
      title: l10n.hrPresDashTitle,
      intro: dashboard == null
          ? l10n.hrPresenceDashboardSubtitle(periodLabel)
          : l10n.hrPresDashIntro(periodLabel, dashboard.classDays),
      width: width,
      actions: [
        if (state.unsynced > 0) HrPresenceNetworkPill(pending: state.unsynced),
        if (onMark case final mark?)
          KubaButton(
            label: l10n.hrPresenceActionMark,
            icon: Icons.checklist_rounded,
            height: AppDimensions.minTouchTarget,
            onPressed: mark,
          ),
      ],
      children: [
        if (controls &&
            state.period == DashboardPeriod.custom &&
            window != null)
          _range(window),
        if (controls &&
            !empty &&
            state.status != HrPresenceDashboardStatus.failure)
          DashTiles(
            kpis: dashboard?.kpis,
            deducted: deducted,
            width: width,
            onLate: () => onTab(true),
            onUnjustified: onRecap,
            onUnscored: onUnscored,
          ),
        if (controls)
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [_tabs(context, l10n), _periods(l10n)],
          ),
      ],
    );
  }

  Widget _tabs(BuildContext context, AppLocalizations l10n) {
    final narrow = HrWindow.isNarrow(context);
    return KubaBannerTabs<bool>(
      semanticsLabel: l10n.hrPresDashViewsA11y,
      expand: narrow,
      selected: agentsShown,
      onSelected: onTab,
      tabs: [
        KubaBannerTab(
          value: false,
          label: narrow
              ? l10n.hrPresDashOverviewShort
              : l10n.hrPresDashOverview,
          icon: Icons.grid_view_rounded,
        ),
        KubaBannerTab(
          value: true,
          label: narrow ? l10n.hrPresDashAgentsShort : l10n.hrPresDashAgents,
          icon: Icons.groups_outlined,
          count: state.dashboard?.staff.length,
        ),
      ],
    );
  }

  /// Sur un téléphone, les périodes s'enroulent : la page ne glisse pas.
  Widget _periods(AppLocalizations l10n) => SegmentedTabFilter<DashboardPeriod>(
    semanticsLabel: l10n.dashboardPeriodA11y,
    wrap: true,
    style: kubaBannerSegments,
    selected: state.period,
    onSelected: onPeriod,
    options: [
      for (final period in DashboardPeriod.values)
        SegmentedTabOption(
          value: period,
          label: period == DashboardPeriod.year
              ? l10n.hrPresDashYear
              : DashboardPeriodTabs.labelOf(period, l10n),
        ),
    ],
  );

  Widget _range(DashboardWindow window) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.blancCasse,
        borderRadius: AppRadius.brMd,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: DashboardRangeFields(
          window: window,
          yearStart: yearStart,
          onChanged: onRange,
        ),
      ),
    ),
  );
}

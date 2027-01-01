import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/evolution_range.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/device/pointer_kind_scope.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/grid/eteelo_grid_view.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_evolution_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/register_balance_chart.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/states/treasury_results_error_state.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_note.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'évolution des caisses (A3) : les filtres de période, le bandeau qui dit
/// la plage, le nombre de jours de caisse et la granularité **retenue par le
/// serveur**, puis une courbe par caisse : côte à côte quand la largeur le
/// permet (poste), l'une sous l'autre sinon.
class EvolutionPanel extends StatelessWidget {
  /// Bornes du sélecteur de la période libre (R15).
  final DateTime firstDay;
  final DateTime today;

  /// Sans réseau, un point ne s'ouvre pas : son rapport vient du serveur.
  final bool online;

  /// L'heure déjà annoncée par la bande « hors ligne » de la page : la même
  /// ne se redit pas au-dessus des courbes.
  final DateTime? announcedAt;

  const EvolutionPanel({
    super.key,
    required this.firstDay,
    required this.today,
    this.online = true,
    this.announcedAt,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<TreasuryEvolutionCubit, TreasuryEvolutionState>(
      builder: (context, state) {
        final cubit = context.read<TreasuryEvolutionCubit>();
        // Libellés courts sur un écran étroit, comme le filtre de la
        // Clôture : les cinq périodes tiennent alors sur deux rangées.
        final short =
            MediaQuery.sizeOf(context).width <
            AppBreakpoints.periodFilterShortLabelsMax;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TreasurySectionHeader(
              icon: Icons.trending_up,
              title: l10n.treasuryEvolutionTitle,
              subtitle: l10n.treasuryEvolutionSubtitle,
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SegmentedTabFilter<EvolutionPeriod>(
                style: TreasuryTones.filterOf(short: short),
                semanticsLabel: l10n.treasuryEvolutionTitle,
                selected: state.period,
                onSelected: cubit.periodChanged,
                wrap: true,
                options: [
                  SegmentedTabOption(
                    label: short
                        ? l10n.treasuryScopeDayShort
                        : l10n.treasuryPeriodToday,
                    value: EvolutionPeriod.today,
                    icon: short ? null : Icons.schedule,
                  ),
                  SegmentedTabOption(
                    label: short
                        ? l10n.treasuryScopeWeekShort
                        : l10n.treasuryPeriodWeek,
                    value: EvolutionPeriod.week,
                    icon: short ? null : Icons.calendar_today_outlined,
                  ),
                  SegmentedTabOption(
                    label: short
                        ? l10n.treasuryScopeMonthShort
                        : l10n.treasuryPeriodMonth,
                    value: EvolutionPeriod.month,
                    icon: short ? null : Icons.date_range,
                  ),
                  SegmentedTabOption(
                    label: short
                        ? l10n.treasuryPeriodYearShort
                        : l10n.treasuryPeriodYear,
                    value: EvolutionPeriod.year,
                    icon: short ? null : Icons.event_available,
                  ),
                  SegmentedTabOption(
                    label: l10n.treasuryPeriodCustom,
                    value: EvolutionPeriod.custom,
                    icon: short ? null : Icons.filter_alt_outlined,
                  ),
                ],
              ),
            ),
            if (state.period == EvolutionPeriod.custom) ...[
              const SizedBox(height: AppSpacing.md),
              EvolutionCustomRange(
                state: state,
                firstDay: firstDay,
                today: today,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            _body(context, state),
          ],
        );
      },
    );
  }

  /// Les courbes se lisent juste après les soldes : à quelques minutes près,
  /// c'est la même photo, dite une seule fois.
  static const _sameReading = Duration(minutes: 5);

  bool _announced(DateTime at) {
    final said = announcedAt;
    return said != null && said.difference(at).abs() < _sameReading;
  }

  Widget _body(BuildContext context, TreasuryEvolutionState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.rangeError) {
      return Text(
        l10n.treasuryRangeChooseValid,
        style: AppTypography.bodySmall.copyWith(color: AppColors.error),
      );
    }
    final evolution = state.evolution;
    final snapshotAt = state.snapshotAt;
    // Une courbe d'avant la coupure se regarde, elle n'ouvre aucun rapport.
    final live = online && snapshotAt == null;
    return switch (state.status) {
      TreasuryEvolutionStatus.loading => EteeloListSkeleton(
        rowCount: 2,
        pillCount: 3,
        showAvatar: false,
        semanticsLabel: l10n.treasuryEvolutionLoading,
      ),
      TreasuryEvolutionStatus.failure => TreasuryResultsErrorState(
        failure: state.failure ?? const ServerFailure(),
        onRetry: context.read<TreasuryEvolutionCubit>().load,
      ),
      TreasuryEvolutionStatus.ready when evolution != null => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (snapshotAt != null && !_announced(snapshotAt)) ...[
            TreasuryNote(
              icon: Icons.cloud_off_outlined,
              tone: TreasuryTones.pending,
              text: TreasuryFormat.snapshotLead(l10n, snapshotAt),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          EvolutionBand(
            evolution: evolution,
            today: today,
            // Au doigt, un appui choisit le point ; à la souris, le clic
            // l'ouvre (SelectableBalanceLine).
            onPointHint: !live
                ? null
                : PointerKindScope.usesMouseOf(context)
                ? l10n.treasuryChartOpenHintMouse
                : l10n.treasuryChartOpenHint,
          ),
          const SizedBox(height: AppSpacing.md + 2),
          EteeloGridView(
            itemCount: evolution.series.length,
            padding: EdgeInsets.zero,
            minItemWidth: AppDimensions.treasuryChartMinWidth,
            spacing: AppSpacing.md + 2,
            itemBuilder: (context, index) => RegisterBalanceChart(
              series: evolution.series[index],
              granularity: evolution.granularity,
              period: evolution.period,
              onOpenPoint: !live
                  ? null
                  : (point) =>
                        openPointReport(context, evolution.granularity, point),
            ),
          ),
        ],
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

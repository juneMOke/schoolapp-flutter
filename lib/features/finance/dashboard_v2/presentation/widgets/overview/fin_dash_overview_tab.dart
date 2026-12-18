import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_dashboard_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_fee_items_panel.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_highlights_panel.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_latest_panel.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_rhythm_panel.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_settled_panel.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_to_process_panel.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_two_up.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/states/fin_dash_empty_state.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/states/fin_dash_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la vue d'ensemble demande à la page (I2-I6).
class FinDashOverviewActions {
  final VoidCallback onRetry;
  final VoidCallback onSchoolYear;
  final VoidCallback onNoReason;
  final VoidCallback onCancelled;
  final void Function(String currency, DateTime day, FinRhythmStep step) onDay;
  final void Function(String currency, FinFeeItemShare item) onFeeItem;
  final VoidCallback onJournal;
  final ValueChanged<FinJournalLine> onLine;

  const FinDashOverviewActions({
    required this.onRetry,
    required this.onSchoolYear,
    required this.onNoReason,
    required this.onCancelled,
    required this.onDay,
    required this.onFeeItem,
    required this.onJournal,
    required this.onLine,
  });
}

/// Blocs B à D, sous le bandeau.
class FinDashOverviewTab extends StatelessWidget {
  final double width;
  final FinDashOverviewActions actions;

  const FinDashOverviewTab({
    super.key,
    required this.width,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<FinDashboardCubit, FinDashboardState>(
      builder: (context, state) {
        final d = state.dashboard;
        if (d == null) {
          final failure = state.failure;
          if (failure != null) {
            return FinDashResultsErrorState(
              failure: failure,
              onRetry: actions.onRetry,
            );
          }
          return _Skeleton(width: width);
        }
        if (d.isEmpty) {
          return FinDashEmptyState(
            period: FinDashLabels.window(d, l10n),
            onSchoolYear: d.period == FinDashPeriod.schoolYear
                ? null
                : actions.onSchoolYear,
          );
        }
        final wide = width >= AppBreakpoints.sideBySideMin;
        final panels = <Widget>[
          FinDashToProcessPanel(
            toProcess: d.toProcess,
            width: width,
            onNoReason: actions.onNoReason,
            onCancelled: actions.onCancelled,
          ),
          FinDashRhythmPanel(
            dashboard: d,
            width: width,
            onBar: (c, p) => actions.onDay(c, p.date, d.step),
          ),
          FinDashTwoUp(
            width: width,
            children: [
              for (final c in const ['USD', 'CDF'])
                FinDashFeeItemsPanel(
                  currency: c,
                  items: d.byFeeItem[c] ?? const [],
                  onItem: (item) => actions.onFeeItem(c, item),
                ),
            ],
          ),
          FinDashTwoUp(
            width: width,
            children: [
              if (d.feesSettled.isNotEmpty)
                FinDashSettledPanel(settled: d.feesSettled, sideBySide: wide),
              FinDashHighlightsPanel(
                highlights: d.highlights,
                onBestDay: (c, day) => actions.onDay(c, day, FinRhythmStep.day),
              ),
            ],
          ),
          if (d.latest.isNotEmpty)
            FinDashLatestPanel(
              lines: d.latest,
              width: width,
              onJournal: actions.onJournal,
              onLine: actions.onLine,
            ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (d.fromCache) ...[
              DashboardOfflineNote(
                message: l10n.finDashOfflineNote(
                  formatSchoolDateTime(d.generatedAt),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            for (final (i, p) in panels.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sectionGap),
              DashboardArrival(index: i, child: p),
            ],
          ],
        );
      },
    );
  }
}

/// Les panneaux fantômes du premier chargement (M1, §5).
class _Skeleton extends StatelessWidget {
  final double width;

  const _Skeleton({required this.width});

  @override
  Widget build(BuildContext context) {
    Widget box(double h) =>
        EteeloSkeletonBox(height: h, borderRadius: AppRadius.brCard);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        box(AppDimensions.finDashTileMinHeight * 1.6),
        const SizedBox(height: AppSpacing.sectionGap),
        FinDashTwoUp(
          width: width,
          children: [
            box(AppDimensions.finDashRhythmHeight),
            box(AppDimensions.finDashRhythmHeight),
          ],
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        box(AppDimensions.finDashRhythmHeight),
      ],
    );
  }
}

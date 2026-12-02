import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/fees_currency_pair.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_dashboard_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_payments_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_dashboard_address.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_labels.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/fees_dashboard_location.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_period.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/fees_daily_chart.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/fees_fee_code_cards.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/fees_kpi_band.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/states/finance_stats_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les chiffres : tuiles, progression USD puis CDF, rubriques côte à côte.
/// La liste puis les encarts sont posés par la page, sous ce bloc.
class FeesDashboardBody extends StatelessWidget {
  const FeesDashboardBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeesDashboardCubit, FeesDashboardState>(
      buildWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.dashboard != curr.dashboard ||
          prev.failure != curr.failure,
      builder: (context, state) => switch (state.status) {
        FeesDashboardStatus.initial ||
        FeesDashboardStatus.loading => const _Skeleton(),
        FeesDashboardStatus.failure => FinanceStatsResultsErrorState(
          failure: state.failure ?? const ServerFailure('unknown'),
          onRetry: context.read<FeesDashboardCubit>().retry,
        ),
        FeesDashboardStatus.success => _Figures(dashboard: state.dashboard!),
      },
    );
  }
}

class _Figures extends StatelessWidget {
  final FeesDashboard dashboard;

  const _Figures({required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final blocks = FeesLabels.inCurrencyOrder(
      dashboard.currencies,
      (b) => b.currency,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FeesKpiBand(dashboard: dashboard),
        const SizedBox(height: AppDimensions.spacingL),
        if (dashboard.isEmpty)
          // Les tuiles restent, à zéro : le repère « les deux devises de
          // l'école » ne disparaît pas au moment où l'on doute.
          EteeloEmptyResult(
            label: l10n.feesEmptyTitle,
            description: l10n.feesEmptyMessage,
            primaryAction: _widen(context, l10n),
          )
        else ...[
          FeesCurrencyPair(
            children: [
              for (final block in blocks)
                FeesDailyChart(
                  block: block,
                  granularity: dashboard.granularity,
                  dayWindow: dashboard.context.period == 'day',
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingL),
          FeesFeeCodeCards(blocks: blocks),
        ],
      ],
    );
  }
}

/// L'issue d'une fenêtre vide : la fenêtre plus large, par l'adresse comme
/// tout autre geste. Rien au-delà de l'année.
Widget? _widen(BuildContext context, AppLocalizations l10n) {
  final period = context.read<FeesDashboardCubit>().state.window.period;
  final (TillWindow window, String label)? next = switch (period) {
    TillPeriod.day => (const TillWindow.week(), l10n.feesEmptyWidenWeek),
    TillPeriod.week => (const TillWindow.month(), l10n.feesEmptyWidenMonth),
    TillPeriod.month => (const TillWindow.year(), l10n.feesEmptyWidenYear),
    _ => null,
  };
  if (next == null) return null;
  return FilledButton(
    onPressed: () => FeesDashboardLocation.ask(
      context,
      FeesDashboardAddress(
        window: next.$1,
        filter: context.read<FeesPaymentsCubit>().state.filter,
      ),
    ),
    child: Text(next.$2),
  );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      label: l10n.feesLoading,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EteeloKpiBandSkeleton(count: 3),
          SizedBox(height: AppDimensions.spacingL),
          EteeloChartSkeleton(),
          SizedBox(height: AppDimensions.spacingL),
          EteeloChartSkeleton(),
          SizedBox(height: AppDimensions.spacingL),
          EteeloBarRowsSkeleton(rows: 4),
        ],
      ),
    );
  }
}

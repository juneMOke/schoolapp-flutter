import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/period_reports.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_reports_cubit.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_page_numbers.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_panel.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/reports_table.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/states/treasury_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les rapports de caisse (A5) : Journaliers · Hebdomadaires · Mensuels ·
/// Annuels listés par le serveur, huit par page ; « Période » générée à la
/// demande et gardée le temps de la session.
class ReportsPanel extends StatelessWidget {
  /// Bornes du sélecteur de « Période ».
  final DateTime firstDay;
  final DateTime today;

  final bool online;

  const ReportsPanel({
    super.key,
    required this.firstDay,
    required this.today,
    this.online = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<CashReportsCubit, CashReportsState>(
      builder: (context, state) {
        final cubit = context.read<CashReportsCubit>();
        final short =
            MediaQuery.sizeOf(context).width <
            AppBreakpoints.periodFilterShortLabelsMax;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TreasurySectionHeader(
              icon: Icons.description_outlined,
              title: l10n.treasuryReportsTitle,
              subtitle: l10n.treasuryReportsSubtitle,
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SegmentedTabFilter<CashReportKind>(
                style: TreasuryTones.filterOf(short: short),
                semanticsLabel: l10n.treasuryReportsTitle,
                selected: state.kind,
                onSelected: cubit.kindChanged,
                wrap: true,
                options: [
                  SegmentedTabOption(
                    label: short
                        ? l10n.treasuryScopeDayShort
                        : l10n.treasuryReportKindDaily,
                    value: CashReportKind.daily,
                    icon: short ? null : Icons.schedule,
                  ),
                  SegmentedTabOption(
                    label: short
                        ? l10n.treasuryScopeWeekShort
                        : l10n.treasuryReportKindWeekly,
                    value: CashReportKind.weekly,
                    icon: short ? null : Icons.calendar_today_outlined,
                  ),
                  SegmentedTabOption(
                    label: short
                        ? l10n.treasuryScopeMonthShort
                        : l10n.treasuryReportKindMonthly,
                    value: CashReportKind.monthly,
                    icon: short ? null : Icons.date_range,
                  ),
                  SegmentedTabOption(
                    label: short
                        ? l10n.treasuryPeriodYearShort
                        : l10n.treasuryReportKindYearly,
                    value: CashReportKind.yearly,
                    icon: short ? null : Icons.event_available,
                  ),
                  SegmentedTabOption(
                    label: l10n.treasuryReportKindPeriod,
                    value: CashReportKind.period,
                    icon: short ? null : Icons.filter_alt_outlined,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (!online) ...[
              Text(
                l10n.treasuryReportNeedsNetwork,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            if (state.kind == CashReportKind.period)
              PeriodReports(
                state: state,
                firstDay: firstDay,
                today: today,
                online: online,
              )
            else
              _listed(context, state),
          ],
        );
      },
    );
  }

  Widget _listed(BuildContext context, CashReportsState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<CashReportsCubit>();
    final page = state.page;
    return switch (state.status) {
      CashReportsStatus.loading => EteeloListSkeleton(
        rowCount: 3,
        pillCount: 2,
        showAvatar: false,
        semanticsLabel: l10n.treasuryReportsLoading,
      ),
      CashReportsStatus.failure => TreasuryResultsErrorState(
        failure: state.failure ?? const ServerFailure(),
        onRetry: () => cubit.load(state.requestedPage),
      ),
      CashReportsStatus.ready when page == null || page.items.isEmpty => Text(
        l10n.treasuryReportsEmpty,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      _ => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportsTable(reports: page!.items, today: today, online: online),
          if (page.totalPages > 1) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                if (page.totalElements case final total?)
                  Text(
                    l10n.treasuryReportsRange(
                      page.number * AppConstants.treasuryReportsPageSize + 1,
                      page.number * AppConstants.treasuryReportsPageSize +
                          page.items.length,
                      total,
                    ),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                EteeloPageNumbers(
                  currentPage: page.number + 1,
                  totalPages: page.totalPages,
                  onPageSelected: (p) => cubit.load(p - 1),
                ),
              ],
            ),
          ],
        ],
      ),
    };
  }
}

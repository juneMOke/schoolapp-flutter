import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:school_app_flutter/core/components/results/results_filter_chip.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_journal_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_filters.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_footer.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_status_bar.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_table.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/states/fin_dash_results_error_state.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que le journal demande à la page.
class FinJournalActions {
  final ValueChanged<FinJournalFilter> onFilter;
  final ValueChanged<int> onPage;
  final ValueChanged<FinJournalLine> onLine;
  final ValueChanged<CashReportFormat> onExport;
  final VoidCallback onRetry;

  const FinJournalActions({
    required this.onFilter,
    required this.onPage,
    required this.onLine,
    required this.onExport,
    required this.onRetry,
  });
}

/// L'onglet « Journal de caisse » (FtbJournal, R9).
class FinJournalTab extends StatelessWidget {
  final FinJournalFilter filter;
  final List<FinFilterOption> classrooms;
  final List<FinFilterOption> feeItems;
  final FinJournalActions actions;
  final String? flashPaymentId;
  final Object? flashTrigger;

  const FinJournalTab({
    super.key,
    required this.filter,
    required this.classrooms,
    required this.feeItems,
    required this.actions,
    this.flashPaymentId,
    this.flashTrigger,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<FinJournalCubit, FinJournalState>(
      builder: (context, state) {
        final page = state.page;
        // Le compte et le total sont ceux des lignes retenues par le filtre,
        // toutes pages (avenant C11) : en « tous », annulées comprises.
        final listed = page?.totalElements ?? 0;
        final exportable = state.fresh && (page?.totalElements ?? 0) > 0;
        return ResultsPanel(
          icon: Icons.receipt_long_outlined,
          tone: AppColors.finDashPartialInk,
          toneSoft: AppColors.finDashPartialFill,
          title: l10n.finDashViewJournal,
          subtitle: page == null
              ? null
              : l10n.finDashJournalSubtitle(
                  listed,
                  formatCount(listed),
                  l10n.finDashJournalTotals(switch (filter.status) {
                    FinJournalStatus.valid => 'valid',
                    FinJournalStatus.cancelled ||
                    FinJournalStatus.noReason => 'cancelled',
                    FinJournalStatus.all => 'all',
                  }, FinDashLabels.amounts(page.totals, l10n)),
                ),
          action: Wrap(
            spacing: AppSpacing.sm,
            children: [
              EteeloExportButton.pdf(
                label: l10n.finDashExportPdf,
                onPressed: exportable
                    ? () => actions.onExport(CashReportFormat.pdf)
                    : null,
              ),
              EteeloExportButton.excel(
                label: l10n.finDashExportExcel,
                plain: true,
                onPressed: exportable
                    ? () => actions.onExport(CashReportFormat.xlsx)
                    : null,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FinJournalStatusBar(
                selected: filter.status,
                counts: page?.counts ?? const {},
                onSelected: (s) => actions.onFilter(filter.copyWith(status: s)),
              ),
              const SizedBox(height: AppSpacing.md),
              _Note(
                text:
                    filter.status == FinJournalStatus.cancelled ||
                        filter.status == FinJournalStatus.noReason
                    ? l10n.finDashJournalCancelledNote
                    : l10n.finDashJournalNote,
              ),
              const SizedBox(height: AppSpacing.md),
              if (filter.method == FinPaymentMethod.mobileMoney) ...[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ResultsFilterChip(
                    label: l10n.finDashMethodFilterMm,
                    clearLabel: l10n.finDashClearFilters,
                    onClear: () => actions.onFilter(
                      filter.copyWith(method: FinPaymentMethod.cash),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              FinJournalFilters(
                filter: filter,
                classrooms: classrooms,
                feeItems: feeItems,
                onChanged: actions.onFilter,
              ),
              if (filter.hasCriteria)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => actions.onFilter(filter.cleared()),
                    icon: const Icon(Icons.filter_alt_off_outlined),
                    label: Text(l10n.finDashClearFilters),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              if (page?.cachedAt case final at?) ...[
                DashboardOfflineNote(
                  message: l10n.finDashJournalOffline(formatSchoolDateTime(at)),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              _results(context, state),
            ],
          ),
        );
      },
    );
  }

  Widget _results(BuildContext context, FinJournalState state) {
    final l10n = AppLocalizations.of(context)!;
    final page = state.page;
    if (state.firstLoad || (page == null && state.failure == null)) {
      return EteeloListSkeleton(
        rowCount: 10,
        semanticsLabel: l10n.finDashJournalLoading,
      );
    }
    if (page == null) {
      return FinDashResultsErrorState(
        failure: state.failure!,
        onRetry: actions.onRetry,
      );
    }
    if (page.lines.isEmpty) {
      return EteeloEmptyResult(
        label: filter.hasCriteria
            ? l10n.finDashJournalEmpty
            : filter.status == FinJournalStatus.cancelled
            ? l10n.finDashJournalEmptyCancelled
            : l10n.finDashJournalEmptyAll,
        medallionIcon: Icons.receipt_long_outlined,
        fullWidthCard: true,
        primaryAction: filter.hasCriteria
            ? TextButton(
                onPressed: () => actions.onFilter(filter.cleared()),
                child: Text(l10n.finDashClearFilters),
              )
            : null,
      );
    }
    // M4 : l'ancienne page reste, à 35 %, le temps de la relecture.
    return AnimatedOpacity(
      opacity: state.loading ? AppDimensions.finDashJournalFadedOpacity : 1,
      duration: AppMotion.selectionBar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinJournalTable(
            lines: page.lines,
            onLine: actions.onLine,
            flashPaymentId: flashPaymentId,
            flashTrigger: flashTrigger,
          ),
          const SizedBox(height: AppSpacing.md),
          FinJournalFooter(
            page: page,
            enabled: !state.loading,
            onPage: actions.onPage,
          ),
        ],
      ),
    );
  }
}

/// « Chaque reçu compte au jour où l'argent est perçu… » (bandeau d'aide).
class _Note extends StatelessWidget {
  final String text;

  const _Note({required this.text});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: const BoxDecoration(
      color: AppColors.finDashUsdWash,
      borderRadius: AppRadius.brSm,
    ),
    child: Row(
      children: [
        const Icon(
          Icons.info_outline_rounded,
          size: AppDimensions.detailMiniIconSize,
          color: AppColors.bleuArdoise,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}

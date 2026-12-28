import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/fin_dash_pill_button.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_status_button.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/results/results_filter_chip.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_journal_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_bits.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_filters.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_results.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_status_bar.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que le journal demande à la page.
class FinJournalActions {
  final ValueChanged<FinJournalFilter> onFilter;
  final ValueChanged<int> onPage;
  final ValueChanged<FinJournalLine> onLine;

  /// `true` si un fichier est arrivé.
  final Future<bool> Function(CashReportFormat format) onExport;
  final VoidCallback onRetry;

  const FinJournalActions({
    required this.onFilter,
    required this.onPage,
    required this.onLine,
    required this.onExport,
    required this.onRetry,
  });
}

/// L'onglet « Journal de caisse » (FtbJournal, R9). Ses pièces arrivent en
/// cascade (M3) ; changer de page remonte doucement en haut de la liste (M4).
class FinJournalTab extends StatefulWidget {
  final FinJournalFilter filter;
  final List<FinFilterOption> classrooms;
  final List<FinFilterOption> feeItems;
  final FinJournalActions actions;
  final Map<String, Color> feeColors;
  final FinLineFlash? flash;

  const FinJournalTab({
    super.key,
    required this.filter,
    required this.classrooms,
    required this.feeItems,
    required this.actions,
    this.feeColors = const {},
    this.flash,
  });

  @override
  State<FinJournalTab> createState() => _FinJournalTabState();
}

class _FinJournalTabState extends State<FinJournalTab> {
  final _listTop = GlobalKey();

  FinJournalFilter get filter => widget.filter;
  FinJournalActions get actions => widget.actions;

  void _page(int page) {
    actions.onPage(page);
    final target = _listTop.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.layout,
      curve: AppMotion.glide,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<FinJournalCubit, FinJournalState>(
      builder: (context, state) {
        final page = state.page;
        // Le compte et le total sont ceux des lignes retenues par le filtre,
        // toutes pages (avenant C11) : en « tous », annulées comprises.
        final listed = page?.totalElements ?? 0;
        final exportable = state.fresh && listed > 0;
        final pieces = <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FinJournalStatusBar(
                  selected: filter.status,
                  counts: page?.counts ?? const {},
                  onSelected: (s) =>
                      actions.onFilter(filter.copyWith(status: s)),
                ),
              ),
              if (filter.hasCriteria) ...[
                const SizedBox(width: AppSpacing.sm),
                FinDashPillButton(
                  label: l10n.finDashClearFilters,
                  icon: Icons.close_rounded,
                  onPressed: () => actions.onFilter(filter.cleared()),
                ),
              ],
            ],
          ),
          FinJournalNote(
            text:
                filter.status == FinJournalStatus.cancelled ||
                    filter.status == FinJournalStatus.noReason
                ? l10n.finDashJournalCancelledNote
                : l10n.finDashJournalNote,
            cancelled:
                filter.status == FinJournalStatus.cancelled ||
                filter.status == FinJournalStatus.noReason,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                classrooms: widget.classrooms,
                feeItems: widget.feeItems,
                onChanged: actions.onFilter,
              ),
            ],
          ),
          Column(
            key: _listTop,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (page?.cachedAt case final at?) ...[
                DashboardOfflineNote(
                  message: l10n.finDashJournalOffline(formatSchoolDateTime(at)),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              FinJournalResults(
                state: state,
                filter: filter,
                feeColors: widget.feeColors,
                flash: widget.flash,
                onLine: actions.onLine,
                onPage: _page,
                onFilter: actions.onFilter,
                onRetry: actions.onRetry,
              ),
            ],
          ),
        ];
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
            runSpacing: AppSpacing.xs,
            children: [
              EteeloExportStatusButton.pdf(
                label: l10n.finDashExportPdf,
                busyLabel: l10n.finDashExportPdfBusy,
                doneLabel: l10n.finDashExportPdfDone,
                outlined: true,
                onPressed: exportable
                    ? () => actions.onExport(CashReportFormat.pdf)
                    : null,
              ),
              EteeloExportStatusButton.excel(
                label: l10n.finDashExportExcel,
                busyLabel: l10n.finDashExportExcelBusy,
                doneLabel: l10n.finDashExportExcelDone,
                plain: true,
                outlined: true,
                onPressed: exportable
                    ? () => actions.onExport(CashReportFormat.xlsx)
                    : null,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, p) in pieces.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                DashboardArrival(index: i, child: p),
              ],
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_status_button.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/controls/status_chips.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/sale_status.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_journal_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_labels.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/journal/shop_journal_bits.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/journal/shop_journal_export.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/journal/shop_journal_filters.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/journal/shop_journal_results.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que le journal demande à la page.
class ShopJournalActions {
  final ValueChanged<ShopJournalFilter> onFilter;
  final VoidCallback onPlainWindow;

  /// Retire les critères et les jours ensemble.
  final VoidCallback onClear;
  final ValueChanged<int> onPage;
  final ValueChanged<String> onOpen;

  /// `true` si un fichier est arrivé.
  final Future<bool> Function(ShopExport export) onExport;
  final VoidCallback onRetry;

  const ShopJournalActions({
    required this.onFilter,
    required this.onPlainWindow,
    required this.onClear,
    required this.onPage,
    required this.onOpen,
    required this.onExport,
    required this.onRetry,
  });
}

/// L'onglet « Journal des ventes » (bloc G). Changer de page remonte
/// doucement en haut de la liste (M4).
class ShopJournalTab extends StatefulWidget {
  final ShopJournalFilter filter;
  final ShopDashWindow window;
  final String? articleLabel;
  final ShopRowFlash? flash;

  /// Les ventes de cet appareil que le journal ne connaît pas encore.
  final String? unsentNote;
  final ShopJournalActions actions;

  const ShopJournalTab({
    super.key,
    required this.filter,
    required this.window,
    required this.articleLabel,
    required this.flash,
    required this.unsentNote,
    required this.actions,
  });

  @override
  State<ShopJournalTab> createState() => _ShopJournalTabState();
}

class _ShopJournalTabState extends State<ShopJournalTab> {
  final _listTop = GlobalKey();

  ShopJournalFilter get filter => widget.filter;
  ShopJournalActions get actions => widget.actions;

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
    return BlocBuilder<ShopJournalCubit, ShopJournalState>(
      builder: (context, state) {
        final page = state.page;
        final pieces = <Widget>[
          _statusAndView(l10n, state.stale ? null : page),
          ShopJournalFilters(
            filter: filter,
            window: widget.window,
            articleLabel: widget.articleLabel,
            onFilter: actions.onFilter,
            onPlainWindow: actions.onPlainWindow,
          ),
          Column(
            key: _listTop,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.unsentNote case final note?) ...[
                DashboardOfflineNote(message: note),
                const SizedBox(height: AppSpacing.md),
              ],
              if (page != null && page.fromCache) ...[
                DashboardOfflineNote(
                  message: l10n.shopDashOffline(
                    formatSchoolDateTime(page.situationAt),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              ShopJournalResults(
                state: state,
                filter: filter,
                hasDays: widget.window.hasDays,
                flash: widget.flash,
                onOpen: actions.onOpen,
                onPage: _page,
                onClear: actions.onClear,
                onRetry: actions.onRetry,
              ),
            ],
          ),
        ];
        return ResultsPanel(
          icon: Icons.receipt_long_outlined,
          tone: AppColors.terreCuite,
          toneSoft: AppColors.finDashCancelSoft,
          title: l10n.shopDashJournal,
          subtitle: page == null || state.stale ? null : _subtitle(l10n, page),
          action: _exports(l10n, state),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, piece) in pieces.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                DashboardArrival(index: i, child: piece),
              ],
            ],
          ),
        );
      },
    );
  }

  String _subtitle(AppLocalizations l10n, ShopJournalPage page) {
    final detail = ShopDashLabels.journal(widget.window, page, l10n);
    final count = page.totalElements;
    return filter.view == ShopJournalView.student
        ? l10n.shopJournalSubtitleStudents(detail, count, formatCount(count))
        : l10n.shopJournalSubtitle(
            detail,
            count,
            formatCount(count),
            ShopDashLabels.collected(page.collected),
          );
  }

  Widget _statusAndView(AppLocalizations l10n, ShopJournalPage? page) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.sm,
    children: [
      StatusChips<SaleStatus?>(
        semanticsLabel: l10n.shopJournalStatusA11y,
        selected: filter.status,
        counts: page?.counts ?? const {},
        fills: const {
          SaleStatus.toDeliver: AppColors.finDashFeePartialInk,
          SaleStatus.cancelled: AppColors.finDashCancel,
        },
        // Quitter « À remettre » retire « depuis plus de 7 jours ».
        onSelected: (s) => actions.onFilter(
          filter.copyWith(
            status: s,
            overdue: s == SaleStatus.toDeliver && filter.overdue,
          ),
        ),
        options: [
          for (final (status, label) in [
            (null, l10n.shopJournalAll),
            (SaleStatus.delivered, l10n.shopJournalDelivered),
            (SaleStatus.toDeliver, l10n.shopJournalToDeliver),
            (SaleStatus.cancelled, l10n.shopJournalCancelled),
          ])
            (value: status, label: label, icon: null, alarm: false),
        ],
      ),
      SegmentedTabFilter<ShopJournalView>(
        semanticsLabel: l10n.shopJournalViewA11y,
        wrap: true,
        selected: filter.view,
        onSelected: (v) => actions.onFilter(filter.copyWith(view: v)),
        options: [
          SegmentedTabOption(
            value: ShopJournalView.sale,
            label: l10n.shopJournalBySale,
          ),
          SegmentedTabOption(
            value: ShopJournalView.student,
            label: l10n.shopJournalByStudent,
          ),
        ],
      ),
    ],
  );

  Widget _exports(AppLocalizations l10n, ShopJournalState state) {
    final page = state.page;
    final ready =
        state.fresh && page != null && !page.fromCache && page.rows.isNotEmpty;
    Future<bool> Function()? run(ShopExport export) =>
        ready ? () => actions.onExport(export) : null;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        EteeloExportStatusButton.pdf(
          label: l10n.shopJournalReport,
          busyLabel: l10n.shopJournalBusy,
          doneLabel: l10n.shopJournalReportDone,
          onPressed: run(ShopExport.report),
        ),
        EteeloExportStatusButton.pdf(
          label: l10n.finDashExportPdf,
          busyLabel: l10n.shopJournalBusy,
          doneLabel: l10n.finDashExportPdfDone,
          onPressed: run(ShopExport.pdf),
        ),
        EteeloExportStatusButton.excel(
          label: l10n.finDashExportExcel,
          busyLabel: l10n.shopJournalBusy,
          doneLabel: l10n.finDashExportExcelDone,
          plain: true,
          onPressed: run(ShopExport.excel),
        ),
      ],
    );
  }
}

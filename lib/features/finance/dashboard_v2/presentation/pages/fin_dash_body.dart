import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/repositories/fin_dashboard_repository.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_dashboard_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_journal_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_address.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_v1_correction.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_bits.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/receipt_from_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/pages/fin_dash_targets.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_export.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_filters.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/journal/fin_journal_tab.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_overview_tab.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/show_receipt_sheet.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_catalog_cubit.dart';

/// Le contenu de l'onglet affiché : la vue d'ensemble ou le journal, et la
/// fiche du reçu qu'ils ouvrent tous deux.
class FinDashBody extends StatefulWidget {
  final FinDashAddress address;
  final double width;
  final bool canJournal;
  final ValueChanged<FinDashAddress> onAddress;
  final Future<void> Function() onReload;
  final Future<void> Function() onReloadJournal;

  const FinDashBody({
    super.key,
    required this.address,
    required this.width,
    required this.canJournal,
    required this.onAddress,
    required this.onReload,
    required this.onReloadJournal,
  });

  @override
  State<FinDashBody> createState() => _FinDashBodyState();
}

class _FinDashBodyState extends State<FinDashBody> {
  /// M6 : à la fermeture de la fiche, la ligne reçoit un éclat, rouge si
  /// le versement vient d'y être annulé (M8).
  FinLineFlash? _flash;

  FinDashAddress get _a => widget.address;

  void _go(FinDashAddress next) {
    if (!widget.canJournal && next.view == FinDashView.journal) return;
    widget.onAddress(next);
  }

  Future<void> _openLine(FinJournalLine line) async {
    final model = receiptFromJournalLine(
      line,
      siblings: [
        ...?context.read<FinJournalCubit>().state.page?.lines,
        ...?context.read<FinDashboardCubit>().state.dashboard?.latest,
      ],
    );
    final result = await showReceiptSheet(
      context,
      model: model,
      onCorrect: finDashV1Correction(context, model),
    );
    if (!mounted) return;
    setState(
      () => _flash = FinLineFlash(
        paymentId: line.paymentId,
        cancelled: result.cancelled,
      ),
    );
    if (!result.cancelled) return;
    // La photo du serveur ne sait l'annulation qu'après la synchronisation :
    // on relit quand même, la ligne passera « Annulé » dès qu'il l'aura.
    await widget.onReload();
  }

  List<FinFilterOption> _feeItems(FinDashboardState s) {
    final seen = <String>{};
    return [
      for (final list
          in s.dashboard?.byFeeItem.values ?? const <List<FinFeeItemShare>>[])
        for (final item in list)
          if (item.feeItemId case final id?
              when seen.add(id) && item.name != null)
            (value: id, label: item.name!),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final feeColors = FinDashLook.feeItemColors(
      context.select<FinDashboardCubit, Map<String, List<FinFeeItemShare>>>(
        (c) => c.state.dashboard?.byFeeItem ?? const {},
      ),
    );
    if (_a.view == FinDashView.journal && widget.canJournal) {
      final classrooms = context
          .select<RecoveryCatalogCubit, List<FinFilterOption>>(
            (c) => [
              for (final r in c.state.classrooms) (value: r.id, label: r.name),
            ],
          );
      final feeItems = context.select<FinDashboardCubit, List<FinFilterOption>>(
        (c) => _feeItems(c.state),
      );
      return FinJournalTab(
        filter: _a.filter,
        classrooms: classrooms,
        feeItems: feeItems,
        feeColors: feeColors,
        flash: _flash,
        actions: FinJournalActions(
          onFilter: (f) => _go(_a.copyWith(filter: f, pageIndex: 0)),
          onPage: (p) => _go(_a.copyWith(pageIndex: p)),
          onLine: _openLine,
          onExport: (format) => openFinJournalExport(
            context,
            repository: GetIt.instance<FinDashboardRepository>(),
            window: _a.window,
            filter: _a.filter,
            format: format,
          ),
          onRetry: widget.onReloadJournal,
        ),
      );
    }
    return FinDashOverviewTab(
      width: widget.width,
      flash: _flash,
      canJournal: widget.canJournal,
      actions: FinDashOverviewActions(
        onRetry: widget.onReload,
        onSchoolYear: () => _go(_a.copyWith(window: FinDashWindow.schoolYear)),
        onNoReason: () =>
            _go(FinDashTargets.status(_a, FinJournalStatus.noReason)),
        onCancelled: () =>
            _go(FinDashTargets.status(_a, FinJournalStatus.cancelled)),
        onDay: (currency, day, step) => _go(
          FinDashTargets.day(
            _a,
            currency,
            day,
            step,
            periodEnd: context
                .read<FinDashboardCubit>()
                .state
                .dashboard
                ?.periodEnd,
          ),
        ),
        onFeeItem: (currency, item) =>
            _go(FinDashTargets.feeItem(_a, currency, item)),
        onJournal: () => _go(_a.copyWith(view: FinDashView.journal)),
        onLine: _openLine,
      ),
    );
  }
}

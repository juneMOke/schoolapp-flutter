import 'dart:async';

import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_labels.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/dashboard/provisional_sales.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard_repository.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_dashboard_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_address.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/pages/open_shop_sale.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/journal/shop_journal_bits.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/journal/shop_journal_export.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/journal/shop_journal_tab.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/overview/shop_dash_overview_tab.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/overview/shop_todo_panel.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_navigation.dart';

/// Le contenu de l'onglet affiché, et la fiche de vente qu'il ouvre.
class ShopDashBody extends StatefulWidget {
  final ShopDashAddress address;
  final double width;
  final bool canStock;
  final VoidCallback? onNewSale;
  final ValueChanged<ShopDashAddress> onAddress;

  /// Comme [onAddress], en remontant au bandeau.
  final ValueChanged<ShopDashAddress> onOpen;
  final Future<void> Function() onReload;
  final Future<void> Function() onReloadJournal;

  const ShopDashBody({
    super.key,
    required this.address,
    required this.width,
    required this.canStock,
    required this.onNewSale,
    required this.onAddress,
    required this.onOpen,
    required this.onReload,
    required this.onReloadJournal,
  });

  @override
  State<ShopDashBody> createState() => _ShopDashBodyState();
}

class _ShopDashBodyState extends State<ShopDashBody> {
  ShopRowFlash? _flash;

  ShopDashAddress get _a => widget.address;

  String? get _year =>
      context.read<AcademicYearContextBloc>().state.context?.academicYear.id;

  /// La fiche, puis l'éclat de sa ligne ; un geste relit les chiffres et la
  /// liste.
  Future<void> _openSale(String saleId) async {
    final outcome = await openShopSale(context, saleId);
    if (!mounted) return;
    if (outcome.touched) await widget.onReload();
    if (!mounted) return;
    setState(
      () => _flash = ShopRowFlash(saleId: saleId, cancelled: outcome.cancelled),
    );
  }

  Future<void> _anomalies() async {
    final year = _year;
    if (year == null) return;
    final saleId = await openShopAnomalies(context, year, _a.dashPeriod);
    if (mounted && saleId != null) await _openSale(saleId);
  }

  Future<bool> _export(ShopExport export) async {
    final year = _year;
    if (year == null) return false;
    final repository = GetIt.instance<ShopDashboardRepository>();
    return openShopExport(
      context,
      export: export,
      load: ({required excel}) =>
          repository.export(year, _a.window, _a.filter, excel: excel),
    );
  }

  /// Le nom de l'article filtré, quand le classement le connaît.
  String? _articleLabel() {
    final id = _a.filter.articleId;
    if (id == null) return null;
    return context.select<ShopDashboardCubit, String?>(
      (c) => c.state.dashboard?.topArticles
          .where((a) => a.articleId == id)
          .firstOrNull
          ?.label,
    );
  }

  @override
  Widget build(BuildContext context) => _a.view == ShopDashView.journal
      ? ShopJournalTab(
          filter: _a.filter,
          window: _a.window,
          articleLabel: _articleLabel(),
          flash: _flash,
          unsentNote: ShopDashLabels.unsent(
            context.select<ShopDashboardCubit, ProvisionalSales>(
              (c) => c.state.unsent,
            ),
            AppLocalizations.of(context)!,
          ),
          actions: ShopJournalActions(
            onFilter: (f) => widget.onAddress(_a.copyWith(filter: f)),
            onPlainWindow: () => widget.onAddress(
              _a.copyWith(window: ShopDashWindow(_a.dashPeriod)),
            ),
            onClear: () => widget.onAddress(
              _a.copyWith(
                filter: _a.filter.cleared(),
                window: ShopDashWindow(_a.dashPeriod),
              ),
            ),
            onPage: (p) => widget.onAddress(_a.copyWith(page: p)),
            onOpen: (id) => unawaited(_openSale(id)),
            onExport: _export,
            onRetry: widget.onReloadJournal,
          ),
        )
      : ShopDashOverviewTab(
          width: widget.width,
          actions: ShopOverviewActions(
            onRetry: widget.onReload,
            onYear: () => widget.onAddress(
              _a.copyWith(window: const ShopDashWindow(ShopPeriod.year)),
            ),
            onNewSale: widget.onNewSale,
            onBar: (currency, bar) => widget.onOpen(_a.openBar(currency, bar)),
            onFamily: (f) => widget.onOpen(_a.openFamily(f)),
            onArticle: (id) => widget.onOpen(_a.openArticle(id)),
            todo: ShopTodoActions(
              onOverdue: () => widget.onOpen(_a.openToDeliver(overdue: true)),
              onOutOfStock: widget.canStock
                  ? () => openBoutiqueStockWatch(context)
                  : null,
              onCancelled: () => widget.onOpen(_a.openCancelled()),
              onGaps: widget.canStock
                  ? () => openBoutiqueStockMovements(context)
                  : null,
              onAnomalies: () => unawaited(_anomalies()),
            ),
          ),
        );
}

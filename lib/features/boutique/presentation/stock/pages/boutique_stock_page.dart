import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/catalog_carry_over.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_movements_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_address.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_gestures.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_rights.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_runner.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/banner/boutique_stock_banner.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/boutique_stock_content.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/grid/price_edit_bar.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/carry_result_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/states/boutique_stock_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Boutique ▸ Articles et stock (v2, `bq-stock`). Le catalogue et le stock se
/// lisent sur la tablette ; recevoir et compter marchent hors ligne, le reste
/// demande le réseau (Q3).
class BoutiqueStockPage extends StatelessWidget {
  const BoutiqueStockPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<BoutiqueStockCubit>()),
      BlocProvider(create: (_) => getIt<PriceGridCubit>()),
      BlocProvider(create: (_) => getIt<StockMovementsCubit>()),
    ],
    child: const _BoutiqueStockView(),
  );
}

class _BoutiqueStockView extends StatefulWidget {
  const _BoutiqueStockView();

  @override
  State<_BoutiqueStockView> createState() => _BoutiqueStockViewState();
}

class _BoutiqueStockViewState extends State<_BoutiqueStockView> {
  bool _printing = false;

  BoutiqueStockCubit get _stock => context.read<BoutiqueStockCubit>();
  PriceGridCubit get _grid => context.read<PriceGridCubit>();

  @override
  void initState() {
    super.initState();
    // La page demande elle-même l'année : une adresse ouverte à froid (F5,
    // lien) n'a pas d'année encore chargée.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final year = context.read<AcademicYearContextBloc>();
      year.add(const AcademicYearContextRequested());
      _onYear(year.state);
    });
  }

  void _onYear(AcademicYearContextState year) {
    final ctx = year.context;
    if (ctx == null) return;
    // Les prix en cours de saisie sont ceux de l'année quittée.
    if (_grid.state.editing) _grid.quit();
    _stock.load(ctx);
    context.read<StockMovementsCubit>().load(ctx.academicYear.id);
  }

  Future<void> _refresh() => Future.wait([
    _stock.refresh(),
    context.read<StockMovementsCubit>().refresh(),
  ]);

  /// Joue un geste, relit, puis éclaire la carte touchée (A12). La fiche
  /// fermée sans geste n'a rien à relire.
  Future<void> _run(Future<StockGestureOutcome?> gesture) async {
    final done = await gesture;
    if (!mounted || done == null) return;
    await _refresh();
    if (!mounted) return;
    // La carte d'un article neuf doit exister avant de s'éclairer.
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) _stock.flash(done.$1, done.$2);
  }

  Future<void> _selectTab(BoutiqueStockTab tab) async {
    if (tab == _stock.state.tab) return;
    if (_grid.state.editing && !await _quitPrices()) return;
    if (mounted) _stock.setTab(tab);
  }

  Future<bool> _quitPrices() async {
    if (_grid.state.saving) return false;
    final leave = await BoutiqueStockRunner.leavePrices(context, _grid);
    if (mounted && leave) _grid.quit();
    return leave;
  }

  void _startPrices() {
    final s = _stock.state;
    final shelf = s.shelf;
    final year = s.year;
    if (shelf == null || year == null || _grid.state.editing) return;
    _grid.start(shelf.active, [
      for (final c in year.schoolLevelGroups)
        for (final l in c.levels) l.id,
    ]);
  }

  Future<void> _reviewPrices() async {
    final s = _stock.state;
    final saved = await BoutiqueStockRunner.reviewPrices(
      context,
      _grid,
      s.shelf!,
      s.year!,
    );
    if (!mounted || !saved) return;
    await _refresh();
    if (mounted) _grid.finish();
  }

  Future<void> _print() async {
    final year = _stock.state.year;
    if (_printing || year == null) return;
    setState(() => _printing = true);
    try {
      await BoutiqueStockRunner.print(context, year);
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  Future<void> _carried(CatalogCarryOver result) async {
    await _refresh();
    if (!mounted) return;
    await showKubaPopin<void>(
      context,
      CarryResultPopin(
        result: result,
        yearName: _stock.state.year?.academicYear.name ?? '',
      ),
    );
  }

  BoutiqueStockGestures _gestures(
    BoutiqueStockState s,
    BoutiqueStockRights rights,
    bool online,
  ) {
    final shelf = s.shelf!;
    final year = s.year!;
    return BoutiqueStockGestures(
      online: online,
      canOpenStock: rights.canAdjust,
      printing: _printing,
      open: (article) => _run(
        BoutiqueStockRunner.open(
          context,
          shelf,
          year,
          article,
          rights: rights,
          online: online,
        ),
      ),
      receive: !rights.canReceive
          ? null
          : (article) => _run(
              BoutiqueStockRunner.receive(
                context,
                shelf,
                article: article,
                online: online,
              ),
            ),
      count: !rights.canReceive
          ? null
          : (article) => _run(
              BoutiqueStockRunner.count(
                context,
                shelf,
                article: article,
                canAdjust: rights.canAdjust,
                online: online,
              ),
            ),
      create: rights.canManage
          ? () => _run(BoutiqueStockRunner.edit(context, shelf, year))
          : null,
      editPrices: rights.canManage ? _startPrices : null,
      print: _print,
    );
  }

  @override
  Widget build(BuildContext context) {
    final rights = BoutiqueStockRights.of(context);
    return BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
      listenWhen: (p, c) =>
          p.context?.academicYear.id != c.context?.academicYear.id,
      listener: (_, year) => _onYear(year),
      child: BlocBuilder<BoutiqueStockCubit, BoutiqueStockState>(
        builder: (context, s) => LocationParamsSync(
          current: BoutiqueStockAddress.toParams(s),
          quietKeys: BoutiqueStockAddress.quietKeys,
          onLocation: (v) => BoutiqueStockAddress.apply(_stock, v),
          child: PageRefreshScope(
            onRefresh: _refresh,
            refreshOnSynced: true,
            child: OnlineOnly(
              builder: (context, online) {
                final gestures = s.isReady
                    ? _gestures(s, rights, online)
                    : null;
                return _shortcuts(gestures, _guarded(s, gestures, online));
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _shortcuts(BoutiqueStockGestures? gestures, Widget child) =>
      PageActionShortcut(
        action: PageAction.create,
        isAllowed: () =>
            gestures != null &&
            gestures.online &&
            gestures.create != null &&
            !_grid.state.editing,
        onInvoke: () => gestures?.create?.call(),
        child: PageActionShortcut(
          action: PageAction.print,
          isAllowed: () =>
              gestures != null &&
              gestures.online &&
              !_printing &&
              !(_stock.state.shelf?.isEmpty ?? true),
          onInvoke: _print,
          child: child,
        ),
      );

  Widget _guarded(
    BoutiqueStockState s,
    BoutiqueStockGestures? gestures,
    bool online,
  ) => BlocBuilder<PriceGridCubit, PriceGridState>(
    builder: (context, grid) => RouteExitGuard(
      isBusy: () => _grid.state.saving,
      hasUnsavedWork: () => _grid.state.editing && _grid.state.isDirty,
      confirmExit: () => BoutiqueStockRunner.leavePrices(context, _grid),
      child: AppPageBackground(
        width: PageContentWidth.wide,
        bottomNavigationBar:
            gestures != null && grid.editing && s.tab == BoutiqueStockTab.prices
            ? PriceEditBar(
                grid: grid,
                online: online,
                onQuit: _quitPrices,
                onReview: _reviewPrices,
              )
            : null,
        child: _body(context, s, gestures),
      ),
    ),
  );

  /// Sans catalogue lu, le bandeau reste, sans tuiles, onglets ni gestes.
  static Widget _underBanner(Widget child) => LayoutBuilder(
    builder: (context, box) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoutiqueStockBanner(pageWidth: box.maxWidth),
        const SizedBox(height: AppSpacing.sectionGap),
        child,
      ],
    ),
  );

  Widget _body(
    BuildContext context,
    BoutiqueStockState s,
    BoutiqueStockGestures? gestures,
  ) {
    if (s.status == BoutiqueStockStatus.failure) {
      return _underBanner(
        BoutiqueStockResultsErrorState(
          failure: s.failure,
          onRetry: _refresh,
          onReconnect: () =>
              context.read<AuthBloc>().add(const AuthLogoutRequested()),
        ),
      );
    }
    if (gestures == null) {
      return _underBanner(
        EteeloListSkeleton(
          semanticsLabel: AppLocalizations.of(context)!.boutiqueStockLoading,
        ),
      );
    }
    return BoutiqueStockContent(
      state: s,
      gestures: gestures,
      canManage: gestures.create != null,
      onTab: _selectTab,
      onCarried: _carried,
    );
  }
}

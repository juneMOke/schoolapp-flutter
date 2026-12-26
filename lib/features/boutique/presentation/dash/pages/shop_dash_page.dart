import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_dashboard_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_journal_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_address.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/pages/shop_dash_body.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/banner/shop_dash_banner.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/banner/shop_dash_tiles.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_navigation.dart';

/// Boutique ▸ Tableau de bord (v2). L'onglet, la période et les filtres du
/// journal vivent dans l'adresse (Q2) ; F5, Ctrl+R ou la page tirée relisent
/// tout en les gardant.
class ShopDashPage extends StatefulWidget {
  const ShopDashPage({super.key});

  @override
  State<ShopDashPage> createState() => _ShopDashPageState();
}

class _ShopDashPageState extends State<ShopDashPage> {
  ShopDashAddress? _address;
  final _top = GlobalKey();

  ShopDashAddress get address => _address ?? const ShopDashAddress();

  String? _year() =>
      context.read<AcademicYearContextBloc>().state.context?.academicYear.id;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AcademicYearContextBloc>().add(
        const AcademicYearContextRequested(),
      );
      _load();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_address != null) return;
    final router = LocationQuery.ownedBy(context);
    _address = router == null
        ? const ShopDashAddress()
        : ShopDashAddress.fromParams({
            for (final key in ShopDashAddress.keys)
              key: LocationQuery.read(router, key),
          });
  }

  /// Relit les chiffres, et le journal s'il est affiché ; sans année connue,
  /// rien ne part (l'écouteur de l'année relancera).
  Future<void> _load({bool force = false}) async {
    final year = _year();
    if (year == null) return;
    final journalShown = address.view == ShopDashView.journal;
    if (force && !journalShown) context.read<ShopJournalCubit>().invalidate();
    await Future.wait([
      context.read<ShopDashboardCubit>().load(year, address.dashPeriod),
      if (journalShown) _loadJournal(force: force),
    ]);
  }

  Future<void> _loadJournal({bool force = false}) async {
    final year = _year();
    if (year == null) return;
    await context.read<ShopJournalCubit>().load(
      ShopJournalQuery(
        academicYearId: year,
        window: address.window,
        filter: address.filter,
        page: address.page,
      ),
      force: force,
    );
  }

  void _apply(ShopDashAddress next) {
    if (next == address) return;
    final periodChanged = next.dashPeriod != address.dashPeriod;
    setState(() => _address = next);
    final year = _year();
    if (periodChanged && year != null) {
      context.read<ShopDashboardCubit>().load(year, next.dashPeriod);
    }
    if (next.view == ShopDashView.journal) _loadJournal();
  }

  /// Une tuile, un point ou une barre : le journal s'ouvre, la page remonte
  /// au bandeau (M3).
  void _open(ShopDashAddress next) {
    _apply(next);
    final top = _top.currentContext;
    if (top == null) return;
    Scrollable.ensureVisible(
      top,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.layout,
      curve: AppMotion.glide,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canStock = PermissionGate.allows(context, const [
      Perm.boutiqueCatalogRead,
    ]);
    final canCollect = PermissionGate.allowsAccess(
      context,
      kBoutiqueCollectAccess,
    );
    final onNewSale = canCollect ? () => openBoutiqueTill(context) : null;
    return BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
      listenWhen: (p, c) =>
          p.context?.academicYear.id != c.context?.academicYear.id,
      listener: (context, _) => _load(force: true),
      child: LocationParamsSync(
        current: address.toParams(),
        quietKeys: const {
          ShopDashAddress.queryParam,
          ShopDashAddress.pageParam,
        },
        onLocation: (values) => _apply(ShopDashAddress.fromParams(values)),
        child: PageRefreshScope(
          onRefresh: () => _load(force: true),
          refreshOnSynced: true,
          child: DashboardMotionScope(
            motion: DashboardMotion.v21,
            child: AppPageBackground(
              width: PageContentWidth.wide,
              scrollable: true,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BlocBuilder<ShopDashboardCubit, ShopDashboardState>(
                        key: _top,
                        buildWhen: (p, c) => p.dashboard != c.dashboard,
                        builder: (context, state) => DashboardArrival(
                          index: 0,
                          child: ShopDashBanner(
                            dashboard: state.dashboard,
                            address: address,
                            width: width,
                            onPeriod: (p) => _apply(
                              address.copyWith(window: ShopDashWindow(p)),
                            ),
                            onView: (v) => _apply(address.copyWith(view: v)),
                            onNewSale: onNewSale,
                            actions: ShopTileActions(
                              onSales: () => _open(address.openSales()),
                              onStudents: () => _open(address.openStudents()),
                              onToDeliver: () => _open(address.openToDeliver()),
                              onStock: canStock
                                  ? () => openBoutiqueStockWatch(context)
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionGap),
                      // Le contenu d'un onglet monte de 12 px (Q13).
                      EteeloEntrance(
                        key: ValueKey(address.view),
                        index: 0,
                        duration: AppMotion.tabContent,
                        offsetY: AppDimensions.tabContentRise,
                        curve: AppMotion.glide,
                        child: ShopDashBody(
                          address: address,
                          width: width,
                          canStock: canStock,
                          onNewSale: onNewSale,
                          onAddress: _apply,
                          onOpen: _open,
                          onReload: () => _load(force: true),
                          onReloadJournal: () => _loadJournal(force: true),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

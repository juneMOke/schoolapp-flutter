import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_dashboard_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_journal_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_address.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/pages/fin_dash_body.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/banner/fin_dash_banner.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/pages/fin_dash_targets.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_catalog_cubit.dart';

/// Finances ▸ Tableau de bord (v2). L'onglet, la période et les filtres du
/// journal vivent dans l'adresse (Q2) ; F5, Ctrl+R ou la page tirée relisent
/// tout en les gardant. La page demande elle-même l'année.
class FinDashPage extends StatefulWidget {
  const FinDashPage({super.key});

  @override
  State<FinDashPage> createState() => _FinDashPageState();
}

class _FinDashPageState extends State<FinDashPage> {
  FinDashAddress? _address;

  final DashboardMotion _motion = DashboardMotion.v21;

  FinDashAddress get address => _address ?? const FinDashAddress();

  String? _year() =>
      context.read<AcademicYearContextBloc>().state.context?.academicYear.id;

  bool get _canJournal =>
      PermissionGate.allows(context, const [Perm.financePaymentRead]);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Le v1 ne la demandait pas : ouverte d'un lien, la page attendait.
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
        ? const FinDashAddress()
        : FinDashAddress.fromParams({
            for (final key in FinDashAddress.keys)
              key: LocationQuery.read(router, key),
          });
  }

  /// Relit le tableau de bord, et le journal s'il est affiché ; sans année
  /// connue, rien ne part (l'écouteur de l'année relancera).
  Future<void> _load({bool force = false}) async {
    final year = _year();
    if (year == null) return;
    final catalog = context.read<RecoveryCatalogCubit>();
    final journalShown = address.view == FinDashView.journal;
    if (force && !journalShown) context.read<FinJournalCubit>().invalidate();
    await Future.wait([
      context.read<FinDashboardCubit>().load(year, address.window),
      if (journalShown) _loadJournal(force: force),
      if (force || catalog.state.classrooms.isEmpty) catalog.load(year),
    ]);
  }

  Future<void> _loadJournal({bool force = false}) async {
    final year = _year();
    if (year == null || !_canJournal) return;
    final a = address;
    await context.read<FinJournalCubit>().load(
      FinJournalQuery(
        academicYearId: year,
        window: a.window,
        filter: a.filter,
        pageIndex: a.pageIndex,
      ),
      force: force,
    );
  }

  void _apply(FinDashAddress next) {
    if (!_canJournal && next.view == FinDashView.journal) {
      next = next.copyWith(view: FinDashView.overview);
    }
    if (next == address) return;
    final windowChanged = next.window != address.window;
    setState(() => _address = next);
    final year = _year();
    if (windowChanged && year != null) {
      context.read<FinDashboardCubit>().load(year, next.window);
    }
    if (next.view == FinDashView.journal) _loadJournal();
  }

  @override
  Widget build(BuildContext context) {
    final years = context.watch<AcademicYearContextBloc>().state.context;
    final canJournal = _canJournal;
    return BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
      listenWhen: (p, c) =>
          p.context?.academicYear.id != c.context?.academicYear.id,
      listener: (context, _) => _load(force: true),
      child: LocationParamsSync(
        current: address.toParams(),
        // La recherche suit la frappe, la page suit les flèches : elles
        // remplacent l'entrée au lieu d'en empiler une.
        quietKeys: const {FinDashAddress.queryParam, FinDashAddress.pageParam},
        onLocation: (values) => _apply(FinDashAddress.fromParams(values)),
        child: PageRefreshScope(
          onRefresh: () => _load(force: true),
          child: DashboardMotionScope(
            motion: _motion,
            child: AppPageBackground(
              width: PageContentWidth.wide,
              scrollable: true,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BlocBuilder<FinDashboardCubit, FinDashboardState>(
                        buildWhen: (p, c) =>
                            p.dashboard != c.dashboard ||
                            p.failure != c.failure,
                        builder: (context, state) {
                          final journal = context
                              .watch<FinJournalCubit>()
                              .state
                              .page;
                          // À l'arrivée (M1), le bandeau monte en fondu
                          // pendant que ses chiffres défilent.
                          return DashboardArrival(
                            index: 0,
                            child: FinDashBanner(
                              dashboard: state.dashboard,
                              failed: state.failure != null,
                              schoolYear: years?.academicYear.name ?? '',
                              yearStart: years?.academicYear.startDate,
                              window: address.window,
                              view: address.view,
                              width: width,
                              showJournal: canJournal,
                              journalCount:
                                  state.dashboard?.journalCount ??
                                  journal?.countOf(FinJournalStatus.all),
                              onWindow: (FinDashWindow w) => _apply(
                                address.copyWith(window: w, pageIndex: 0),
                              ),
                              onView: (v) => _apply(address.copyWith(view: v)),
                              // Sans le journal, les tuiles ne mènent nulle
                              // part : elles ne se touchent pas.
                              onTill: !canJournal
                                  ? null
                                  : (currency) => _apply(
                                      FinDashTargets.till(address, currency),
                                    ),
                              onMobileMoney: !canJournal
                                  ? null
                                  : () => _apply(
                                      FinDashTargets.mobileMoney(address),
                                    ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.sectionGap),
                      // Le contenu d'un onglet monte de 12 px en apparaissant,
                      // pendant que le curseur glisse.
                      EteeloEntrance(
                        key: ValueKey(address.view),
                        index: 0,
                        duration: AppMotion.tabContent,
                        offsetY: AppDimensions.tabContentRise,
                        curve: AppMotion.glide,
                        child: FinDashBody(
                          address: address,
                          width: width,
                          canJournal: canJournal,
                          onAddress: _apply,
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

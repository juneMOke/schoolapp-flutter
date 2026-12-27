import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tabs.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_reports_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_evolution_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_overview_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_location.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_navigation.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_window.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/banner/treasury_banner.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/banner/treasury_offline_band.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/banner/treasury_tiles.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/dashboard_views.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/states/treasury_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Trésorerie ▸ Tableau de bord (v2.1) : combien chaque caisse détient, dans
/// le bandeau ; puis, par onglet, leur évolution ou les rapports. Chaque
/// caisse dans sa devise, jamais additionnées.
class TreasuryDashboardScreen extends StatefulWidget {
  /// La clôture du jour, à la hauteur d'une caisse (R22) ; sans caisse, pour
  /// la tuile de la journée.
  final ValueChanged<String?> onOpenClosing;

  /// La configuration des caisses (état vide). `null` sans le droit.
  final VoidCallback? onConfigure;
  final bool online;

  /// Coutures de test : fabriquent les cubits à partir du jour du serveur.
  final TreasuryEvolutionCubit Function(DateTime today)? evolutionCubit;
  final CashReportsCubit Function(DateTime today)? reportsCubit;

  const TreasuryDashboardScreen({
    super.key,
    required this.onOpenClosing,
    this.onConfigure,
    this.online = true,
    this.evolutionCubit,
    this.reportsCubit,
  });

  @override
  State<TreasuryDashboardScreen> createState() =>
      _TreasuryDashboardScreenState();
}

class _TreasuryDashboardScreenState extends State<TreasuryDashboardScreen> {
  final _top = GlobalKey();
  bool _reports = false;

  /// L'onglet demandé par un autre écran (la tuile de Clôture) s'écrit dans
  /// l'adresse après le premier rendu : sans cela, le premier filtre touché
  /// relirait une adresse sans onglet et refermerait les rapports.
  bool _tabInLocation = true;

  /// Les rapports « Période » de la session : le serveur ne les garde pas
  /// (D31), et les vues se remontent après une panne ou un nouveau jour.
  List<CashReport> _periodReports = const [];

  @override
  void initState() {
    super.initState();
    _reports = TreasuryNavigation.takeReports();
    if (!_reports) return;
    _tabInLocation = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _tabInLocation = true);
    });
  }

  void _show(bool reports) {
    if (reports != _reports) setState(() => _reports = reports);
  }

  /// La tuile « Rapports provisoires » : l'onglet s'ouvre, la page remonte.
  void _openReports() {
    _show(true);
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
  Widget build(BuildContext context) => LocationParamsSync(
    current: {
      TreasuryLocation.tabParam: _reports && _tabInLocation
          ? TreasuryLocation.reportsTabValue
          : null,
    },
    onLocation: (read) => _show(
      read[TreasuryLocation.tabParam] == TreasuryLocation.reportsTabValue,
    ),
    child: BlocBuilder<TreasuryOverviewCubit, TreasuryOverviewState>(
      builder: (context, state) {
        final overview = state.overview;
        final hasRegisters = overview?.registers.isNotEmpty ?? false;
        final readAt = state.readAt;
        final offline = !widget.online || state.snapshotAt != null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DashboardArrival(
              key: _top,
              index: 0,
              child: _banner(state, offline: offline),
            ),
            if (offline && readAt != null) ...[
              const SizedBox(height: AppSpacing.md),
              TreasuryOfflineBand(readAt: readAt, pending: state.pending),
            ],
            const SizedBox(height: AppSpacing.sectionGap),
            if (state.status == TreasuryOverviewStatus.failure)
              TreasuryResultsErrorState(
                notFoundMeansNoYear: true,
                failure: state.failure ?? const ServerFailure(),
                onRetry: context.read<TreasuryOverviewCubit>().load,
              )
            else if (overview == null)
              EteeloListSkeleton(
                rowCount: 3,
                pillCount: 2,
                showAvatar: false,
                semanticsLabel: AppLocalizations.of(
                  context,
                )!.treasuryDashboardLoading,
              )
            else if (!hasRegisters)
              _empty(context)
            else
              TreasuryDashboardViews(
                // Un nouveau jour du serveur repart de ses propres bornes.
                key: ValueKey(overview.businessDate),
                overview: overview,
                readAt: state.snapshotAt == null ? readAt : null,
                reportsShown: _reports,
                online: !offline,
                announcedAt: offline ? readAt : null,
                periodReports: _periodReports,
                onPeriodReports: (reports) => _periodReports = reports,
                evolutionCubit: widget.evolutionCubit,
                reportsCubit: widget.reportsCubit,
              ),
          ],
        );
      },
    ),
  );

  Widget _banner(TreasuryOverviewState state, {required bool offline}) {
    final l10n = AppLocalizations.of(context)!;
    final overview = state.overview;
    final hasRegisters = overview?.registers.isNotEmpty ?? false;
    return TreasuryBanner(
      title: l10n.treasuryDashboardTitle,
      subtitle: overview == null
          ? null
          : l10n.treasuryDashboardSubtitle(overview.businessDate),
      yearName: overview?.academicYear.name,
      offline: offline,
      readAt: state.readAt,
      tiles: overview == null || !hasRegisters
          ? null
          : LayoutBuilder(
              builder: (context, box) => TreasuryTiles(
                overview: overview,
                width: box.maxWidth,
                offline: offline,
                onRegister: widget.onOpenClosing,
                onDay: () => widget.onOpenClosing(null),
                onReports: _openReports,
              ),
            ),
      tabs: state.status == TreasuryOverviewStatus.failure
          ? null
          : _tabs(l10n, overview: hasRegisters ? overview : null),
    );
  }

  Widget _tabs(AppLocalizations l10n, {required TreasuryOverview? overview}) {
    final narrow = TreasuryWindow.isNarrow(context);
    return KubaBannerTabs<bool>(
      semanticsLabel: l10n.treasuryTabsA11y,
      expand: narrow,
      selected: _reports,
      onSelected: _show,
      tabs: [
        KubaBannerTab(
          value: false,
          label: narrow
              ? l10n.treasuryTabOverviewShort
              : l10n.treasuryTabOverview,
          icon: Icons.trending_up,
        ),
        KubaBannerTab(
          value: true,
          label: narrow
              ? l10n.treasuryTabReportsShort
              : l10n.treasuryTabReports,
          icon: Icons.description_outlined,
          count: overview?.unclosedPastDays,
        ),
      ],
    );
  }

  Widget _empty(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final configure = widget.onConfigure;
    return EteeloEmptyResult(
      label: l10n.treasuryEmptyTitle,
      description: l10n.treasuryEmptyDashboard,
      medallionIcon: Icons.payments_outlined,
      fullWidthCard: true,
      primaryAction: configure == null
          ? null
          : EteeloButton.primary(
              label: l10n.treasuryCreateRegister,
              icon: Icons.add,
              onPressed: configure,
              fullWidth: false,
            ),
    );
  }
}

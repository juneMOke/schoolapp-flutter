import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_member_row.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/dashboard/hr_staff_list_report_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/dashboard/hr_staff_members_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/dashboard/hr_staff_stats_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_state.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/context/hr_agent_intent.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_query_location.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_dash_banner.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_dash_body.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_roster_table.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// RH · Personnel ▸ Tableau de bord (v2) — combien d'agents, qui ils sont,
/// dans quels rôles, depuis combien de temps, quels dossiers sont incomplets.
///
/// Chiffres, liste et PDF viennent du serveur sur la même question ; sans
/// réseau, la tablette compte elle-même et le dit. Le fichier local ne sert
/// sinon qu'à dire ce qui n'est pas encore parti.
class HrDashboardPage extends StatelessWidget {
  const HrDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => TightTextTheme(
    child: MultiBlocProvider(
      providers: [
        BlocProvider<HrPersonnelCubit>(
          create: (_) => getIt<HrPersonnelCubit>()..load(),
        ),
        BlocProvider<HrStaffStatsCubit>(
          create: (_) => getIt<HrStaffStatsCubit>()..load(),
        ),
        BlocProvider<HrStaffMembersCubit>(
          create: (_) => getIt<HrStaffMembersCubit>()..load(),
        ),
        BlocProvider<HrStaffListReportCubit>(
          create: (_) => getIt<HrStaffListReportCubit>(),
        ),
      ],
      child: const HrDashboardScreen(),
    ),
  );
}

class HrDashboardScreen extends StatefulWidget {
  const HrDashboardScreen({super.key});

  @override
  State<HrDashboardScreen> createState() => _HrDashboardScreenState();
}

class _HrDashboardScreenState extends State<HrDashboardScreen> {
  /// La valeur d'adresse de l'onglet « Qui sont-ils ».
  static const _listTab = 'liste';

  final _top = GlobalKey();
  bool _listShown = false;
  HrRowFlash? _flash;

  /// Le serveur a pu recevoir quelque chose : les chiffres et la page se
  /// relisent, sans fantômes.
  void _rereadServer() {
    unawaited(context.read<HrStaffStatsCubit>().load());
    unawaited(context.read<HrStaffMembersCubit>().reload());
  }

  Future<void> _reload() async {
    _rereadServer();
    await context.read<HrPersonnelCubit>().reload();
  }

  void _retry() {
    unawaited(context.read<HrStaffStatsCubit>().load());
    unawaited(context.read<HrStaffMembersCubit>().retry());
  }

  void _showTab(bool list) {
    if (list != _listShown) setState(() => _listShown = list);
  }

  void _onLocation(HrLocationFilters filters) {
    _showTab(filters.tab == _listTab);
    unawaited(context.read<HrStaffMembersCubit>().applyLocation(filters));
  }

  void _ask(HrRosterQuery query) =>
      unawaited(context.read<HrStaffMembersCubit>().ask(query));

  /// Une tuile ou une ligne : la liste s'ouvre sur ce seul critère — l'ordre
  /// choisi reste —, la page remonte au bandeau.
  void _openList(HrRosterQuery query) {
    final sort = context.read<HrStaffMembersCubit>().state.query.sort;
    _ask(query.withSort(sort));
    _showTab(true);
    final top = _top.currentContext;
    if (top == null) return;
    unawaited(
      Scrollable.ensureVisible(
        top,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.layout,
        curve: AppMotion.glide,
      ),
    );
  }

  /// Ouvre la fiche ; à sa fermeture, relit le fichier de la tablette et fait
  /// luire la ligne. Le serveur se relit de lui-même si le fichier a bougé.
  Future<void> _openAgent(HrStaffMemberRow row) async {
    await HrAgentIntent.open(
      context,
      subMenuId: MenuConstants.hrPersonnelDashboardId,
      agentId: row.id,
    );
    if (!mounted) return;
    setState(() => _flash = HrRowFlash(row.id));
    await context.read<HrPersonnelCubit>().refresh();
  }

  Future<void> _createAgent() async {
    await HrAgentIntent.openNew(
      context,
      subMenuId: MenuConstants.hrPersonnelDashboardId,
    );
    if (!mounted) return;
    await context.read<HrPersonnelCubit>().refresh();
  }

  /// Dans la coquille, comme un choix du menu : une route seule afficherait la
  /// page nue, sans barre ni retour.
  void _openFile() => context.read<NavigationBloc>().add(
    SubMenuItemSelected(
      menuId: MenuConstants.hrPersonnelMenuId,
      subMenuId: MenuConstants.hrPersonnelFileId,
      title: AppLocalizations.of(context)!.subMenuHrPersonnelFile,
    ),
  );

  /// Fiches et pièces en attente ; les pièces ne se comptent que pour qui les
  /// voit. Zéro tant que le fichier n'est pas lu : rien ne le prétend.
  int _pending(HrPersonnelState local, {required bool documentsVisible}) =>
      local.status != HrPersonnelStatus.ready
      ? 0
      : StaffFileView.build(
          local.snapshot,
          query: StaffFileQuery.none,
          today: local.today,
          documentsVisible: documentsVisible,
        ).pending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = context.select<HrStaffMembersCubit, HrRosterQuery>(
      (cubit) => cubit.state.query,
    );
    final listCount = context.select<HrStaffMembersCubit, int?>(
      (cubit) => cubit.state.page?.totalElements,
    );
    final yearName = context.select<AcademicYearContextBloc, String?>(
      (bloc) => bloc.state.context?.academicYear.name,
    );
    final documentsVisible = PermissionGate.allows(context, const [
      Perm.hrDocumentRead,
    ]);
    return HrQueryLocation(
      query: query,
      acceptsUnknownCategory: false,
      tab: _listShown ? _listTab : null,
      onLocation: _onLocation,
      child: PageRefreshScope(
        onRefresh: _reload,
        child: DashboardMotionScope(
          motion: DashboardMotion.v21,
          child: AppPageBackground(
            width: PageContentWidth.wide,
            scrollable: true,
            // Dans la coquille, sa barre d'en-tête nomme déjà l'écran.
            appBar: ShellChrome.wraps(context)
                ? null
                : ModuleTopBar(
                    eyebrow: l10n.hrPersonnelEyebrow,
                    title: l10n.subMenuDashboard,
                  ),
            // Un envoi achevé change ce que le serveur sait : relire.
            child: BlocConsumer<HrPersonnelCubit, HrPersonnelState>(
              listenWhen: (previous, current) =>
                  previous.status == HrPersonnelStatus.ready &&
                  current.status == HrPersonnelStatus.ready &&
                  previous.snapshot != current.snapshot,
              listener: (_, _) => _rereadServer(),
              buildWhen: (previous, current) =>
                  previous.status != current.status ||
                  previous.snapshot != current.snapshot,
              builder: (context, local) =>
                  BlocBuilder<HrStaffStatsCubit, HrStaffStatsState>(
                    builder: (context, stats) => LayoutBuilder(
                      builder: (context, box) => _content(
                        width: box.maxWidth,
                        query: query,
                        listCount: listCount,
                        yearName: yearName,
                        pending: _pending(
                          local,
                          documentsVisible: documentsVisible,
                        ),
                        local: local,
                        stats: stats,
                      ),
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content({
    required double width,
    required HrRosterQuery query,
    required int? listCount,
    required String? yearName,
    required int pending,
    required HrPersonnelState local,
    required HrStaffStatsState stats,
  }) {
    final known = local.status == HrPersonnelStatus.ready;
    final syncById = {
      for (final member in local.snapshot.members) member.id: member.syncState,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardArrival(
          key: _top,
          index: 0,
          child: HrDashBanner(
            stats: stats.stats,
            yearName: yearName,
            width: width,
            pending: pending,
            listShown: _listShown,
            query: query,
            listCount: listCount,
            onTab: _showTab,
            onAsk: _openList,
            onOpenFile: _openFile,
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        // Le contenu d'un onglet monte de 12 px.
        EteeloEntrance(
          key: ValueKey(_listShown),
          index: 0,
          duration: AppMotion.tabContent,
          offsetY: AppDimensions.tabContentRise,
          curve: AppMotion.glide,
          child: HrDashBody(
            stats: stats,
            width: width,
            listShown: _listShown,
            pending: pending,
            syncOf: (id) =>
                known ? syncById[id] ?? RecordSyncState.synced : null,
            flash: _flash,
            onAsk: _ask,
            onOpenList: _openList,
            onOpen: (row) => unawaited(_openAgent(row)),
            onCreate: () => unawaited(_createAgent()),
            onRetry: _retry,
          ),
        ),
      ],
    );
  }
}

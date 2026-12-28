import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/cubit/classes_dash_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_view.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/pages/classes_dash_blocks.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/pages/classes_dash_windows.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_banner.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_freshness.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_states.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_tiles.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_year_picker.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class ClassesDashScreen extends StatefulWidget {
  final DateTime Function() now;

  const ClassesDashScreen({super.key, this.now = DateTime.now});

  @override
  State<ClassesDashScreen> createState() => _ClassesDashScreenState();
}

class _ClassesDashScreenState extends State<ClassesDashScreen> {
  final _blocks = GlobalKey<ClassesDashBlocksState>();

  /// Un seul tirage des classes par montage.
  bool _pullRequested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AcademicYearContextBloc>().add(
        const AcademicYearContextRequested(),
      );
      _open();
    });
  }

  bool get _allowed =>
      PermissionGate.allows(context, const [Perm.classroomStatsRead]);

  /// L'année à l'écran : celle choisie, sinon l'année en cours.
  void _open() {
    final current = context
        .read<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .id;
    if (current == null || current.isEmpty || !_allowed) return;
    final dash = context.read<ClassesDashCubit>();
    dash.loadYears(current);
    context.read<ClassesBoardCubit>().open(
      ClassesBoardScope(
        academicYearId: dash.state.yearId ?? current,
        isCurrent: dash.state.isCurrentYear,
      ),
    );
    if (_pullRequested) return;
    _pullRequested = true;
    context.read<ClassroomOfflineBloc>().add(const ClassroomsSyncRequested());
  }

  Future<void> _reload() async {
    context.read<AcademicYearContextBloc>().add(
      const AcademicYearContextRequested(),
    );
    context.read<ClassroomOfflineBloc>().add(const ClassroomsSyncRequested());
    unawaited(context.read<ClassesDashCubit>().retryLastYear());
    final board = context.read<ClassesBoardCubit>();
    if (board.state.status == ClassesBoardStatus.failure) return _open();
    await board.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dash = context.watch<ClassesDashCubit>();
    return MultiBlocListener(
      listeners: [
        BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
          listenWhen: (before, now) => before.context != now.context,
          listener: (_, _) => _open(),
        ),
        BlocListener<ClassesDashCubit, ClassesDashState>(
          listenWhen: (before, now) => before.yearId != now.yearId,
          listener: (_, _) => _open(),
        ),
      ],
      child: LocationParamsSync(
        current: ClassesDashCubit.locationOf(dash.state),
        quietKeys: const {
          ClassesDashCubit.searchParam,
          ClassesDashCubit.pageParam,
        },
        onLocation: dash.applyLocation,
        child: PageRefreshScope(
          onRefresh: _reload,
          child: DashboardMotionScope(
            motion: DashboardMotion.v21,
            child: AppPageBackground(
              width: PageContentWidth.wide,
              // Dans la coquille, sa barre nomme déjà l'écran.
              appBar: ShellChrome.wraps(context)
                  ? null
                  : ModuleTopBar(
                      eyebrow: l10n.clsDashEyebrow,
                      title: l10n.subMenuDashboard,
                    ),
              child: _content(context, dash),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, ClassesDashCubit dash) {
    final year = context.watch<AcademicYearContextBloc>().state;
    final board = context.watch<ClassesBoardCubit>().state;
    final view = ClassDashView.of(
      allowed: _allowed,
      year: year,
      board: board,
      sync: context.watch<SyncStatusCubit?>()?.state,
    );
    final figures = view is ClassDashReady ? view.figures : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        _banner(year, board, dash, figures),
        switch (view) {
          ClassDashLoading() => const ClassDashSkeleton(),
          ClassDashNothing() => const ClassDashEmpty(),
          ClassDashFailed(:final type, :final failure) => ClassDashErrorState(
            type: type,
            failure: failure,
            onRetry: _reload,
          ),
          ClassDashReady(:final figures) => ClassesDashBlocks(
            key: _blocks,
            figures: figures,
            onClass: (row) => _openClass(figures, row),
          ),
        },
      ],
    );
  }

  Widget _banner(
    AcademicYearContextState year,
    ClassesBoardState board,
    ClassesDashCubit dash,
    ClassDashFigures? figures,
  ) {
    final name = year.context?.academicYear.name;
    final state = dash.state;
    return ClassDashBanner(
      year: name == null || !_allowed
          ? null
          : ClassDashYearPicker(
              currentName: name,
              pastYears: state.pastYears,
              selected: state.yearId,
              onSelected: dash.selectYear,
            ),
      figures: figures,
      freshness: ClassDashFreshness(
        now: widget.now,
        isCurrentYear: state.isCurrentYear,
        keptSince: board.staleSince,
      ),
      tiles: figures == null
          ? null
          : ClassDashTiles(
              figures: figures,
              isCurrentYear: state.isCurrentYear,
              lastYearStudents: state.lastYearStudents,
              onTable: () => _blocks.currentState?.showTable(),
              onInactives: () => _openInactives(figures),
            ),
    );
  }

  void _openClass(
    ClassDashFigures figures,
    ClassDashRow row, {
    bool onInactives = false,
  }) => ClassesDashWindows.openClass(
    context,
    figures: figures,
    row: row,
    question: context.read<ClassesDashCubit>().state.question,
    isCurrentYear: context.read<ClassesDashCubit>().state.isCurrentYear,
    onInactives: onInactives,
  );

  Future<void> _openInactives(ClassDashFigures figures) async {
    final row = await ClassesDashWindows.openInactives(context, figures);
    if (row == null || !mounted) return;
    // La lecture a pu changer pendant que la fenêtre était ouverte.
    final board = context.read<ClassesBoardCubit>().state.board;
    final now = board == null ? figures : ClassDashFigures.of(board);
    final fresh = now.rows.where((r) => r.id == row.id).firstOrNull;
    if (fresh != null) _openClass(now, fresh, onInactives: true);
  }
}

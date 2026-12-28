import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_rights.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/screen_back_scope.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/class_distribution_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/level_movements_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_toast.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/distribution_states.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/home_banner.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/level_workspace.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/levels_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'accueil des niveaux et l'espace d'un niveau, dans une même page : le
/// niveau ouvert, la classe, le filtre et la recherche vivent dans l'adresse.
class ClassesDistributionScreen extends StatefulWidget {
  final String? yearName;

  /// L'année courante n'a pas pu se lire.
  final EteeloErrorType? yearError;
  final VoidCallback onRetryYear;

  const ClassesDistributionScreen({
    super.key,
    required this.yearName,
    required this.onRetryYear,
    this.yearError,
  });

  @override
  State<ClassesDistributionScreen> createState() =>
      _ClassesDistributionScreenState();
}

class _ClassesDistributionScreenState extends State<ClassesDistributionScreen> {
  static const _levelKey = 'level';
  static const _classKey = 'class';
  static const _filterKey = 'filter';
  static const _queryKey = 'q';

  final _panel = GlobalKey();
  String? _level;
  String? _class;
  String _query = '';
  LevelFilter _filter = LevelFilter.toTreat;

  void _onLocation(Map<String, String?> values) {
    final level = values[_levelKey];
    if (level != _level) _leaveLevel();
    setState(() {
      _level = level;
      _class = values[_classKey];
      _query = values[_queryKey] ?? '';
      _filter =
          LevelFilter.fromParam(values[_filterKey]) ?? LevelFilter.toTreat;
    });
    _openHistory();
  }

  void _show(String? level) {
    _leaveLevel();
    setState(() {
      _level = level;
      _class = null;
      _query = '';
    });
    _openHistory();
    if (level == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToPanel();
      });
    }
  }

  /// Un calcul ouvert ne suit pas d'un niveau à l'autre.
  void _leaveLevel() => context.read<ClassDistributionCubit>()
    ..closePlan()
    ..forgetMoved();

  void _openHistory() {
    final yearId = context
        .read<ClassesBoardCubit>()
        .state
        .scope
        ?.academicYearId;
    if (yearId == null) return;
    unawaited(
      context.read<LevelMovementsCubit>().open(yearId: yearId, levelId: _level),
    );
  }

  void _onFilter(LevelFilter filter) {
    setState(() => _filter = filter);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToPanel();
    });
  }

  void _scrollToPanel() {
    final target = _panel.currentContext;
    if (target == null) return;
    unawaited(
      Scrollable.ensureVisible(
        target,
        duration: etDuration(context, AppMotion.layout),
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ),
    );
  }

  /// La lecture a changé : l'historique et le calcul ouvert suivent.
  void _onBoard(BuildContext context, ClassesBoardState state) {
    _openHistory();
    final level = _level;
    context.read<ClassDistributionCubit>().follow(
      level == null ? null : state.board?.level(level),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ScreenBackScope(
      canPop: _level == null,
      onBack: () => _show(null),
      child: LocationParamsSync(
        current: {
          _levelKey: _level,
          _classKey: _class,
          _filterKey: _filter == LevelFilter.toTreat ? null : _filter.param,
          _queryKey: _query.isEmpty ? null : _query,
        },
        quietKeys: const {_queryKey},
        onLocation: _onLocation,
        child: PageRefreshScope(
          onRefresh: context.read<ClassesBoardCubit>().refresh,
          child: DashboardMotionScope(
            motion: DashboardMotion.v21,
            child: TightTextTheme(
              child: AppPageBackground(
                width: PageContentWidth.wide,
                // Dans la coquille, sa barre d'en-tête nomme déjà l'écran.
                appBar: ShellChrome.wraps(context)
                    ? null
                    : ModuleTopBar(
                        eyebrow: l10n.clsRepOvertitle,
                        title: l10n.clsRepTitle,
                      ),
                child: MultiBlocListener(
                  listeners: [
                    BlocListener<ClassesBoardCubit, ClassesBoardState>(
                      listenWhen: (a, b) =>
                          b.status == ClassesBoardStatus.ready &&
                          (a.board != b.board || a.scope != b.scope),
                      listener: _onBoard,
                    ),
                    BlocListener<
                      ClassDistributionCubit,
                      ClassDistributionState
                    >(
                      listenWhen: (a, b) => a.noticeId != b.noticeId,
                      listener: (context, state) => showDistributionNotice(
                        context,
                        state.notice!,
                        context.read<ClassesBoardCubit>().state.board,
                      ),
                    ),
                  ],
                  child: BlocBuilder<ClassesBoardCubit, ClassesBoardState>(
                    builder: _content,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, ClassesBoardState state) {
    final board = state.board;
    final yearError = widget.yearError;
    if (yearError != null && board == null) {
      return _home(
        null,
        DistributionErrorState(type: yearError, onRetry: widget.onRetryYear),
      );
    }
    if (board == null) {
      return _home(
        null,
        state.status == ClassesBoardStatus.failure
            ? DistributionErrorState(
                type: EteeloErrorType.fromFailure(state.failure),
                onRetry: () =>
                    unawaited(context.read<ClassesBoardCubit>().refresh()),
              )
            : const DistributionSkeleton(),
      );
    }
    final complete = seesEnrollments(context);
    if (_level case final id?) return _workspace(board, id, complete);
    final counts = LevelCounts.of(board);
    final l10n = AppLocalizations.of(context)!;
    if (counts.levels.isEmpty) {
      return _home(
        null,
        DistributionEmptyState(
          title: l10n.clsRepEmptyTitle,
          text: l10n.clsRepEmptyText,
        ),
      );
    }
    return _home(
      complete ? counts : null,
      LevelsPanel(
        key: _panel,
        board: board,
        counts: counts,
        filter: _filter,
        onFilter: _onFilter,
        onOpen: _show,
        complete: complete,
      ),
    );
  }

  Widget _workspace(ClassesBoard board, String id, bool complete) {
    final l10n = AppLocalizations.of(context)!;
    for (final cycle in board.cycles) {
      for (final level in cycle.levels) {
        if (level.id != id) continue;
        return EtRiseIn(
          key: ValueKey('level-$id'),
          duration: AppMotion.stepSlide,
          offset: const Offset(AppDimensions.clsRepSlide, 0),
          child: LevelWorkspace(
            level: level,
            family: cycle.family,
            yearId: board.academicYearId,
            classId: _class,
            query: _query,
            onQuery: (value) => setState(() => _query = value),
            onBack: () => _show(null),
            complete: complete,
          ),
        );
      }
    }
    return DistributionEmptyState(
      title: l10n.clsRepLevelGoneTitle,
      text: l10n.clsRepLevelGoneText,
      onBack: () => _show(null),
    );
  }

  Widget _home(LevelCounts? counts, Widget content) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      DistributionHomeBanner(
        counts: counts,
        yearName: widget.yearName,
        filter: _filter,
        onFilter: _onFilter,
      ),
      content,
    ],
  );
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/navigation/screen_back_scope.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_roster.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_search.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_navigation.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/cubit/class_lists_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/export_popin.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/home/classes_panel.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/home/lists_home.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/homeroom/homeroom_popin.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/pages/lists_files.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/room/room_banner.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/room/room_view.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/student/student_popin.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_navigation_helper.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

typedef _Place = ({BoardCycle cycle, BoardLevel level, BoardClass classroom});

/// L'accueil ou la classe ouverte, et ce que leurs gestes déclenchent.
class ListsBody extends StatefulWidget {
  final ClassesBoard board;
  final ClassListsState view;
  final ListsEnv env;

  const ListsBody({
    super.key,
    required this.board,
    required this.view,
    required this.env,
  });

  @override
  State<ListsBody> createState() => _ListsBodyState();
}

class _ListsBodyState extends State<ListsBody> with ListsFiles<ListsBody> {
  @override
  ClassesBoard get board => widget.board;
  ClassListsState get view => widget.view;
  @override
  ListsEnv get env => widget.env;

  @override
  bool get atHome => view.classId == null;

  /// Une classe inconnue (lien ancien, classe retirée) ramène à l'accueil.
  _Place? get _open {
    for (final cycle in board.cycles) {
      for (final level in cycle.levels) {
        for (final classroom in level.classes) {
          if (classroom.id == view.classId) {
            return (cycle: cycle, level: level, classroom: classroom);
          }
        }
      }
    }
    return null;
  }

  /// Le cycle montré ; un niveau reçu sans son cycle le désigne.
  (BoardCycle, BoardLevel?) get _shown {
    for (final cycle in board.cycles) {
      for (final level in cycle.levels) {
        if (level.id == view.levelId) return (cycle, level);
      }
    }
    final cycle = board.cycles.firstWhere(
      (c) => c.levels.any((l) => l.cycleId == view.cycleId),
      orElse: () => board.cycles.firstWhere(
        (c) => c.levels.any((l) => l.classes.isNotEmpty),
      ),
    );
    return (cycle, null);
  }

  @override
  Widget build(BuildContext context) {
    final place = _open;
    return ScreenBackScope(
      canPop: place == null,
      onBack: () => _back(context),
      child: EtStepSwitcher(
        stepKey: place?.classroom.id ?? 'home',
        forward: view.forward,
        child: place == null ? _home(context) : _room(context, place),
      ),
    );
  }

  Widget _home(BuildContext context) {
    final cubit = context.read<ClassListsCubit>();
    final (cycle, level) = _shown;
    return ListsHome(
      board: board,
      env: env,
      onStudent: (hit) => unawaited(_student(context, hit, fromSearch: true)),
      onDistribution: () => ListsNavigation.openDistribution(context),
      panel: ClassesPanel(
        board: board,
        cycle: cycle,
        level: level,
        onCycle: cubit.pickCycle,
        onLevel: (id) => cubit.pickLevel(ListsText.cycleId(cycle), id),
        onOpen: (c) => _go(context, c, forward: true),
        onDownload: (c, format, retry) =>
            quick(context, c, format, onRetry: retry),
        onExport: () => unawaited(exportScope(context, cycle, level)),
      ),
    );
  }

  Widget _room(BuildContext context, _Place place) {
    final cubit = context.read<ClassListsCubit>();
    final classroom = place.classroom;
    return RoomView(
      classroom: classroom,
      env: env,
      query: view.query,
      focus: view.focus,
      onQuery: cubit.show,
      onSort: cubit.sortBy,
      onStudent: (student) => unawaited(
        _student(
          context,
          StudentHit(
            student: student,
            cycle: place.cycle,
            level: place.level,
            classroom: classroom,
          ),
        ),
      ),
      onDownload: () => unawaited(
        export(context, [
          ExportScope(classroom.name, [classroom.id]),
        ]),
      ),
      banner: RoomBanner(
        cycle: place.cycle,
        level: place.level,
        classroom: classroom,
        sequence: ClassSequence(board),
        env: env,
        filter: view.query.gender,
        onFilter: (gender) => cubit.show(view.query.copyWith(gender: gender)),
        onBack: () => _back(context),
        onGo: (c, {required forward}) => _go(context, c, forward: forward),
        onTeacher: () => unawaited(_teacher(context, classroom)),
      ),
    );
  }

  /// Le contenu change sous le même titre d'écran : on le dit (Q12).
  void _go(
    BuildContext context,
    BoardClass classroom, {
    required bool forward,
  }) {
    context.read<ClassListsCubit>().openClass(classroom.id, forward: forward);
    _toTop(context);
    SemanticsService.sendAnnouncement(
      View.of(context),
      AppLocalizations.of(context)!.clsListOpened(classroom.name),
      Directionality.of(context),
    );
  }

  /// Une autre page commence par son bandeau, pas à la hauteur de la carte
  /// qu'on vient de toucher.
  static void _toTop(BuildContext context) {
    final position = Scrollable.maybeOf(context)?.position;
    if (position != null && position.pixels > 0) position.jumpTo(0);
  }

  void _back(BuildContext context) {
    context.read<ClassListsCubit>().back();
    _toTop(context);
  }

  Future<void> _student(
    BuildContext context,
    StudentHit hit, {
    bool fromSearch = false,
  }) async {
    final way = await StudentPopin.open(
      context,
      hit: hit,
      env: env,
      fromSearch: fromSearch,
    );
    if (way == null || !context.mounted) return;
    switch (way) {
      case StudentWay.classroom:
        // La fiche est restée ouverte : l'élève a pu changer de classe.
        final now = StudentSearch.locate(board, hit.student.id);
        final classroom = now?.classroom;
        if (now == null || classroom == null) {
          AppSnackBar.showWarning(
            context,
            AppLocalizations.of(context)!.clsListStudentMoved,
          );
          return;
        }
        context.read<ClassListsCubit>().openAt(classroom, now.student);
        _toTop(context);
      case StudentWay.distribution:
        final now = StudentSearch.locate(board, hit.student.id) ?? hit;
        ListsNavigation.openDistribution(context, levelId: now.level.id);
      case StudentWay.file:
        await EnrollmentNavigationHelper.openStudentFile(
          context,
          enrollmentId: hit.student.enrollmentId!,
          studentId: hit.student.id,
        );
    }
  }

  Future<void> _teacher(BuildContext context, BoardClass classroom) async {
    final l10n = AppLocalizations.of(context)!;
    if (!env.canSetTeacher) {
      AppSnackBar.showWarning(context, l10n.clsListHomeroomDenied);
      return;
    }
    if (ListsEnv.isOffline(context)) {
      AppSnackBar.showWarning(context, l10n.clsListHomeroomOffline);
      return;
    }
    final boards = context.read<ClassesBoardCubit>();
    final offline = context.read<ClassroomOfflineBloc>();
    void reread() => offline.add(const ClassroomsSyncRequested());
    final saved = await HomeroomPopin.open(
      context,
      classroom,
      onReread: reread,
    );
    if (saved == null || !context.mounted) return;
    AppSnackBar.showSuccess(context, saved);
    // La tablette a déjà la réponse du serveur ; la descente la confirme.
    unawaited(boards.refresh());
    reread();
  }
}

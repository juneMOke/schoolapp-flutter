import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

/// Un choix de périmètre : un cycle, un niveau, une classe.
class ResultsScopeItem {
  final String id;
  final String label;
  final String? parentId;

  /// Une classe avec un barème : sans lui (maternelle), rien à montrer.
  final bool graded;

  const ResultsScopeItem({
    required this.id,
    required this.label,
    this.parentId,
    this.graded = false,
  });
}

/// Où se trouve le périmètre courant : le cycle, le niveau et la classe
/// choisis (chacun `null` au-dessus de lui).
typedef ResultsScopePath = ({
  String? cycleId,
  String? levelId,
  String? classroomId,
});

/// Les listes Cycle › Niveau › Classe, lues sur l'appareil (référentiel de
/// l'année, classes) : elles ne demandent pas le réseau. Le serveur nomme le
/// périmètre dans sa réponse ; ces listes ne servent qu'à le **choisir**.
class ResultsScopeCatalog {
  final List<ResultsScopeItem> cycles;
  final List<ResultsScopeItem> levels;
  final List<ResultsScopeItem> classrooms;

  const ResultsScopeCatalog({
    this.cycles = const [],
    this.levels = const [],
    this.classrooms = const [],
  });

  static const empty = ResultsScopeCatalog();

  factory ResultsScopeCatalog.of(
    AcademicYearContext? year,
    List<OfflineClassroom> rooms,
  ) {
    if (year == null) return empty;
    final groups = [...year.schoolLevelGroups]
      ..sort((a, b) => a.group.displayOrder.compareTo(b.group.displayOrder));
    final levelOrder = <String, int>{};
    final levels = <ResultsScopeItem>[];
    for (final bundle in groups) {
      final sorted = [...bundle.levels]
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      for (final level in sorted) {
        levelOrder[level.id] = levels.length;
        levels.add(
          ResultsScopeItem(
            id: level.id,
            label: level.name,
            parentId: bundle.group.id,
          ),
        );
      }
    }
    final classrooms =
        [
          for (final room in rooms)
            if (room.schoolLevelId != null &&
                levelOrder.containsKey(room.schoolLevelId))
              ResultsScopeItem(
                id: room.id,
                label: room.name,
                parentId: room.schoolLevelId,
                graded: room.grilleId != null,
              ),
        ]..sort((a, b) {
          final byLevel = levelOrder[a.parentId]!.compareTo(
            levelOrder[b.parentId]!,
          );
          return byLevel != 0 ? byLevel : a.label.compareTo(b.label);
        });
    return ResultsScopeCatalog(
      cycles: [
        for (final bundle in groups)
          ResultsScopeItem(id: bundle.group.id, label: bundle.group.name),
      ],
      levels: levels,
      classrooms: classrooms,
    );
  }

  /// La classe ouverte d'office parmi [among] (toutes, par défaut) : la
  /// première qui a un barème, sinon la première.
  ResultsScopeItem? firstClassroom([Iterable<ResultsScopeItem>? among]) {
    final rooms = among ?? classrooms;
    return rooms.where((room) => room.graded).firstOrNull ?? rooms.firstOrNull;
  }

  List<ResultsScopeItem> levelsOf(String? cycleId) => [
    for (final level in levels)
      if (level.parentId == cycleId) level,
  ];

  List<ResultsScopeItem> classroomsOf(String? levelId) => [
    for (final room in classrooms)
      if (room.parentId == levelId) room,
  ];

  ResultsScopeItem? _find(List<ResultsScopeItem> items, String? id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Remonte d'une classe à son niveau et son cycle.
  ResultsScopePath pathOfClassroom(String? classroomId) {
    final room = _find(classrooms, classroomId);
    final level = _find(levels, room?.parentId);
    return (
      cycleId: level?.parentId,
      levelId: room?.parentId,
      classroomId: room?.id,
    );
  }

  /// Remonte du périmètre à ses parents.
  ResultsScopePath pathOf(ResultsQuestion question) {
    switch (question.scope) {
      case ResultsScope.school:
        return (cycleId: null, levelId: null, classroomId: null);
      case ResultsScope.cycle:
        return (cycleId: question.scopeId, levelId: null, classroomId: null);
      case ResultsScope.level:
        final level = _find(levels, question.scopeId);
        return (
          cycleId: level?.parentId,
          levelId: question.scopeId,
          classroomId: null,
        );
      case ResultsScope.classroom:
        final room = _find(classrooms, question.scopeId);
        final level = _find(levels, room?.parentId);
        return (
          cycleId: level?.parentId,
          levelId: room?.parentId,
          classroomId: question.scopeId,
        );
    }
  }
}

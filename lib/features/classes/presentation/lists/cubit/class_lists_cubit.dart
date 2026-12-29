import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_roster.dart';

/// L'élève à montrer dans sa classe ; un nouvel objet rejoue l'éclat.
class RosterFocus {
  final String studentId;

  RosterFocus(this.studentId);
}

/// Où en est la page : le choix de l'accueil, ou la classe ouverte.
class ClassListsState extends Equatable {
  /// L'identifiant du cycle ; `null` : le premier de l'école.
  final String? cycleId;

  /// `null` : tous les niveaux du cycle.
  final String? levelId;

  /// `null` : l'accueil.
  final String? classId;
  final RosterQuery query;
  final RosterFocus? focus;

  /// Le sens du glissement : vrai vers la suite.
  final bool forward;

  const ClassListsState({
    this.cycleId,
    this.levelId,
    this.classId,
    this.query = const RosterQuery(),
    this.focus,
    this.forward = true,
  });

  @override
  List<Object?> get props => [cycleId, levelId, classId, query, focus, forward];
}

/// Tient ce que l'adresse retient : cycle, niveau, classe, filtres et page.
class ClassListsCubit extends Cubit<ClassListsState> {
  ClassListsCubit() : super(const ClassListsState());

  /// Pose tout l'état lu dans l'adresse.
  void restore({
    String? cycleId,
    String? levelId,
    String? classId,
    RosterQuery query = const RosterQuery(),
  }) => emit(
    ClassListsState(
      cycleId: cycleId,
      levelId: levelId,
      classId: classId,
      query: query,
      forward: classId != null,
    ),
  );

  void pickCycle(String cycleId) => emit(ClassListsState(cycleId: cycleId));

  void pickLevel(String cycleId, String? levelId) =>
      emit(ClassListsState(cycleId: cycleId, levelId: levelId));

  void openClass(String classId, {bool forward = true}) => emit(
    ClassListsState(
      cycleId: state.cycleId,
      levelId: state.levelId,
      classId: classId,
      forward: forward,
    ),
  );

  /// Ouvre la classe d'un élève à la bonne page. Désactivé, il ne s'y voit
  /// qu'avec les désactivés.
  void openAt(BoardClass classroom, BoardStudent student) {
    final query = RosterQuery(includeSuspended: student.isSuspended);
    emit(
      ClassListsState(
        cycleId: state.cycleId,
        levelId: state.levelId,
        classId: classroom.id,
        query: query.copyWith(
          page: ClassRoster.pageOf(classroom, student.id, query) ?? 0,
        ),
        focus: RosterFocus(student.id),
      ),
    );
  }

  void back() => emit(
    ClassListsState(
      cycleId: state.cycleId,
      levelId: state.levelId,
      forward: false,
    ),
  );

  void show(RosterQuery query) => emit(
    ClassListsState(
      cycleId: state.cycleId,
      levelId: state.levelId,
      classId: state.classId,
      query: query,
      forward: state.forward,
    ),
  );

  /// Un en-tête touché : le trier, ou renverser son sens.
  void sortBy(RosterSort sort) => show(
    state.query.copyWith(
      sort: sort,
      descending: state.query.sort == sort && !state.query.descending,
    ),
  );
}

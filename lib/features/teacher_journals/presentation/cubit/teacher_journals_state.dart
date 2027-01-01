part of 'teacher_journals_cubit.dart';

/// La tuile allumée.
enum JournalsView { all, toRemind, toSign, replies }

enum JournalsLoad { loading, ready, failure }

class TeacherJournalsState extends Equatable {
  final JournalsLoad load;
  final Failure? failure;
  final JournalsView view;

  /// La semaine demandée ; nulle, celle en cours.
  final DateTime? monday;
  final TeacherJournalsWeek? week;
  final String search;

  const TeacherJournalsState({
    this.load = JournalsLoad.loading,
    this.failure,
    this.view = JournalsView.all,
    this.monday,
    this.week,
    this.search = '',
  });

  TeacherJournalsState copyWith({
    JournalsLoad? load,
    Failure? Function()? failure,
    JournalsView? view,
    DateTime? Function()? monday,
    TeacherJournalsWeek? Function()? week,
    String? search,
  }) => TeacherJournalsState(
    load: load ?? this.load,
    failure: failure == null ? this.failure : failure(),
    view: view ?? this.view,
    monday: monday == null ? this.monday : monday(),
    week: week == null ? this.week : week(),
    search: search ?? this.search,
  );

  @override
  List<Object?> get props => [load, failure, view, monday, week, search];
}

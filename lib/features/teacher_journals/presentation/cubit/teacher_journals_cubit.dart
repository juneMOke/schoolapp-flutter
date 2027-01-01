import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/repositories/teacher_journals_repository.dart';

part 'teacher_journals_state.dart';

/// Journal des enseignants : une semaine à la fois, lue en ligne. Seule la
/// dernière semaine demandée s'affiche.
class TeacherJournalsCubit extends Cubit<TeacherJournalsState> {
  /// Le serveur refuse au-delà.
  static const int weeksBack = 4;

  final TeacherJournalsRepository _repository;
  final DateTime Function() _schoolToday;
  int _seq = 0;

  TeacherJournalsCubit({
    required TeacherJournalsRepository repository,
    required DateTime Function() schoolToday,
  }) : _repository = repository,
       _schoolToday = schoolToday,
       super(const TeacherJournalsState());

  void _set(TeacherJournalsState next) {
    if (!isClosed) emit(next);
  }

  static DateTime mondayOf(DateTime day) =>
      DateTime(day.year, day.month, day.day - (day.weekday - DateTime.monday));

  DateTime get currentMonday => mondayOf(state.week?.today ?? _schoolToday());

  DateTime get shownMonday => state.monday ?? currentMonday;

  /// Le nombre de semaines en arrière ; 0 : la semaine en cours.
  int get weeksAgo =>
      (currentMonday.difference(shownMonday).inHours / (24 * 7)).round();

  bool get canGoBack => shownMonday.isAfter(_shift(currentMonday, -weeksBack));

  bool get canGoForward => shownMonday.isBefore(currentMonday);

  static DateTime _shift(DateTime monday, int weeks) =>
      DateTime(monday.year, monday.month, monday.day + 7 * weeks);

  /// [quiet] : après un geste, l'écran garde ce qu'il montre.
  Future<void> load({bool quiet = false}) async {
    final seq = ++_seq;
    if (!quiet && state.load == JournalsLoad.failure) {
      _set(state.copyWith(load: JournalsLoad.loading, failure: () => null));
    }
    final result = await _repository.week(monday: state.monday);
    if (seq != _seq) return;
    result.fold(
      (failure) {
        if (quiet) return;
        _set(
          state.copyWith(load: JournalsLoad.failure, failure: () => failure),
        );
      },
      (week) => _set(
        state.copyWith(
          load: JournalsLoad.ready,
          failure: () => null,
          week: () => week,
        ),
      ),
    );
  }

  /// L'adresse a changé, ou s'ouvre. Une semaine hors bornes ou en cours se
  /// ramène à la semaine en cours.
  void follow({DateTime? monday, required JournalsView view}) {
    showView(view);
    _enter(_allowed(monday));
  }

  void shiftWeek(int weeks) => _enter(_allowed(_shift(shownMonday, weeks)));

  void goToday() => _enter(null);

  DateTime? _allowed(DateTime? day) {
    if (day == null) return null;
    final monday = mondayOf(day);
    return monday.isBefore(currentMonday) &&
            !monday.isBefore(_shift(currentMonday, -weeksBack))
        ? monday
        : null;
  }

  void _enter(DateTime? monday) {
    if (monday == state.monday) return;
    _set(
      state.copyWith(
        monday: () => monday,
        load: JournalsLoad.loading,
        failure: () => null,
      ),
    );
    unawaited(load());
  }

  void showView(JournalsView view) => _set(state.copyWith(view: view));

  void search(String text) => _set(state.copyWith(search: text));

  /// Rend l'échec, ou nul une fois la journée visée et la semaine relue.
  Future<Failure?> sign(String teacherId, DateTime day) async =>
      (await _repository.sign(
        teacherId,
        day,
      )).fold((failure) => failure, (_) => _done());

  Future<Failure?> unsign(String teacherId, DateTime day) async =>
      (await _repository.unsign(
        teacherId,
        day,
      )).fold((failure) => failure, (_) => _done());

  /// Les totaux sont ceux du serveur : on les relit, sans les recompter.
  Failure? _done() {
    unawaited(load(quiet: true));
    return null;
  }
}

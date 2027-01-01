import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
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
  int _repliesSeq = 0;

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
  Future<void> load({bool quiet = false}) => Future.wait([
    _loadWeek(quiet: quiet),
    if (state.view == JournalsView.replies) _loadReplies(quiet: quiet),
  ]);

  Future<void> _loadReplies({bool quiet = false}) async {
    final seq = ++_repliesSeq;
    if (!quiet && state.repliesLoad == JournalsLoad.failure) {
      _set(
        state.copyWith(
          repliesLoad: JournalsLoad.loading,
          repliesFailure: () => null,
        ),
      );
    }
    final result = await _repository.replies();
    if (seq != _repliesSeq) return;
    result.fold(
      (failure) {
        if (quiet) return;
        _set(
          state.copyWith(
            repliesLoad: JournalsLoad.failure,
            repliesFailure: () => failure,
          ),
        );
      },
      (replies) => _set(
        state.copyWith(
          repliesLoad: JournalsLoad.ready,
          repliesFailure: () => null,
          replies: replies,
        ),
      ),
    );
  }

  Future<void> _loadWeek({required bool quiet}) async {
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
  void follow({
    DateTime? monday,
    required JournalsView view,
    String? teacherId,
    DateTime? day,
  }) {
    showView(view);
    _set(state.copyWith(teacherId: () => teacherId, day: () => day));
    _enter(_allowed(monday));
  }

  void shiftWeek(int weeks) {
    _set(state.copyWith(day: () => null));
    _enter(_allowed(_shift(shownMonday, weeks)));
  }

  void goToday() {
    _set(state.copyWith(day: () => null));
    _enter(null);
  }

  /// Ce jour se lit encore : ni à venir, ni à plus de quatre semaines.
  bool canShow(DateTime day) =>
      mondayOf(day) == currentMonday || _allowed(day) != null;

  /// Ouvre un enseignant, à [day] s'il est donné, quelle que soit sa semaine.
  void openTeacher(String teacherId, {DateTime? day}) {
    _set(state.copyWith(teacherId: () => teacherId, day: () => day));
    if (day != null) _enter(_allowed(day));
  }

  void closeTeacher() =>
      _set(state.copyWith(teacherId: () => null, day: () => null));

  void showDay(DateTime day) => _set(state.copyWith(day: () => day));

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

  void showView(JournalsView view) {
    if (view == state.view) return;
    _set(state.copyWith(view: view));
    if (view == JournalsView.replies) unawaited(_loadReplies());
  }

  void search(String text) => _set(state.copyWith(search: text));

  Future<Either<Failure, Map<String, ReminderResult>>> remind({
    required String id,
    required List<String> teacherIds,
    required String message,
  }) async {
    final result = await _repository.remind(
      id: id,
      monday: shownMonday,
      teacherIds: teacherIds,
      message: message,
    );
    if (result.isRight()) unawaited(load(quiet: true));
    return result;
  }

  /// Rend l'échec, ou nul une fois la réponse rangée.
  Future<Failure?> markRead(UnreadReply reply) async =>
      (await _repository.markRead(reply.id)).fold((failure) => failure, (_) {
        // Une lecture partie avant le geste la ferait revenir.
        _repliesSeq++;
        _set(
          state.copyWith(
            replies: [
              for (final r in state.replies)
                if (r.id != reply.id) r,
            ],
          ),
        );
        unawaited(load(quiet: true));
        return null;
      });

  /// Répondre : une nouvelle remarque au même endroit, puis la réponse est
  /// lue. Reprendre avec le même [id] finit ce qui s'est arrêté en route.
  Future<Failure?> answer(UnreadReply reply, String id, String text) async =>
      (await _repository.remark((
        id: id,
        teacherId: reply.teacherId,
        date: reply.date,
        courseId: reply.timeSlotId == null ? null : reply.courseId,
        timeSlotId: reply.courseId == null ? null : reply.timeSlotId,
        text: text,
      ))).fold((failure) async => failure, (_) => markRead(reply));
}

import 'dart:async';
export 'journal_week_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day_sources.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_entry.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_seance_key.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_ids.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_calendar.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_day_composer.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_fill_rule.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre.dart';
import 'package:school_app_flutter/features/class_journal/domain/usecases/journal_entry_use_cases.dart';
import 'package:school_app_flutter/features/class_journal/domain/usecases/prefill_journal_use_case.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_change_source.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_week_state.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_lesson.dart';

/// Mon journal : la semaine du professeur, lue une fois sur la tablette puis
/// composée à l'heure qu'il est. Une écriture se voit tout de suite ; chaque
/// signal de synchronisation ([JournalChangeSource]) relit sans bruit.
class JournalWeekCubit extends Cubit<JournalWeekState> {
  /// Cinq semaines passées, une à venir pour préparer.
  static const pastWeeks = 5;
  static const nextWeeks = 1;

  final Future<Either<Failure, JournalDaySources>> Function(AcademicYear) _load;
  final PrefillJournalUseCase _prefill;
  final SaveJournalEntryUseCase _save;
  final JournalChangeSource? _source;
  final Future<List<CalendarElement>> Function(DateTime day)? _closedDayOf;
  final DateTime Function() _clock;

  AcademicYear? _year;
  JournalDaySources? _sources;
  void Function()? _unwatch;

  /// Le premier tirage court : il peut encore apporter la séance demandée.
  bool _pulling = false;
  Timer? _minute;
  int _seq = 0;

  /// Les écritures en cours, et toutes celles faites ici.
  int _writes = 0;
  int _edits = 0;

  JournalWeekCubit({
    required Future<Either<Failure, JournalDaySources>> Function(AcademicYear)
    load,
    required PrefillJournalUseCase prefill,
    required SaveJournalEntryUseCase save,
    JournalChangeSource? source,
    Future<List<CalendarElement>> Function(DateTime day)? closedDayOf,
    DateTime Function() clock = DateTime.now,
  }) : _load = load,
       _prefill = prefill,
       _save = save,
       _source = source,
       _closedDayOf = closedDayOf,
       _clock = clock,
       super(_initial(clock()));

  static JournalWeekState _initial(DateTime instant) => JournalWeekState(
    now: SchoolTime.wallClock(instant),
    selected: JournalWeekState.homeOf(SchoolTime.today(instant)),
  );

  /// Une fois l'année scolaire connue.
  Future<void> start(AcademicYear year) async {
    _year = year;
    final source = _source;
    if (source != null && _unwatch == null) {
      _unwatch = source.watch(() => unawaited(refresh()));
      unawaited(_pull(source));
    }
    _tick();
    await refresh();
  }

  Future<void> _pull(JournalChangeSource source) async {
    _pulling = true;
    try {
      await source.pull();
    } catch (_) {
      // Hors connexion : la tablette fait foi.
    }
    _pulling = false;
    if (!isClosed) await refresh();
  }

  /// L'heure avance : une séance commence, une autre devient non renseignée.
  void _tick() {
    _minute?.cancel();
    final now = _clock();
    _minute = Timer(
      Duration(seconds: Duration.secondsPerMinute - now.second),
      () {
        _show();
        _tick();
      },
    );
  }

  /// Relit la tablette ; un échec ne remplace jamais une page affichée.
  Future<void> refresh() async {
    final year = _year;
    if (year == null) return;
    final seq = ++_seq;
    if (state.status == JournalWeekStatus.failure) {
      emit(state.copyWith(status: JournalWeekStatus.loading, failure: null));
    }
    final edits = _edits;
    final result = await _load(year);
    if (isClosed || seq != _seq) return;
    // Lue avant une écriture, elle l'effacerait de l'écran.
    if (edits != _edits) return refresh();
    result.fold(
      (failure) {
        if (state.status == JournalWeekStatus.ready) return;
        emit(
          state.copyWith(status: JournalWeekStatus.failure, failure: failure),
        );
      },
      (sources) {
        _sources = sources;
        _show();
      },
    );
    await _readClosed();
  }

  /// Compose la semaine du jour choisi, sans rien relire.
  void _show() {
    final sources = _sources;
    if (isClosed || sources == null) return;
    final now = SchoolTime.wallClock(_clock());
    final next = state.copyWith(
      status: JournalWeekStatus.ready,
      failure: null,
      now: now,
      week: JournalDayComposer.week(sources, monday: state.monday, now: now),
    );
    // Une adresse périmée n'ouvre rien.
    final stale = next.seance == null && !_pulling;
    emit(stale ? next.copyWith(seanceId: null) : next);
  }

  /// Le calendrier n'est qu'un avis : son échec ne coûte pas la page.
  Future<void> _readClosed() async {
    final read = _closedDayOf;
    if (read == null) return;
    final monday = state.monday;
    final closed = <DateTime, List<CalendarElement>>{};
    for (var i = 0; i < 6; i++) {
      final day = DateTime(monday.year, monday.month, monday.day + i);
      try {
        final elements = await read(day);
        if (elements.isNotEmpty) closed[day] = elements;
      } catch (_) {}
    }
    if (isClosed || monday != state.monday) return;
    emit(state.copyWith(closed: closed));
  }

  JournalFillRule get rule => _sources?.rule ?? const JournalFillRule();

  Map<String, int> get _slotOrder => state.day?.slotOrder ?? const {};

  Future<List<Chapitre>> chaptersOf(JournalLine line) =>
      _prefill.chapters(line.coursId, slotOrder: _slotOrder);

  /// Le chapitre tel que « Mes cours » le montre, avec ses leçons.
  JournalChapterRef? chapterRef(String? id) => _sources?.chapters[id];

  /// La séance recopiée du chapitre ; [current] garde ce qui n'en vient pas.
  Future<JournalFields?> prefill(
    JournalLine line,
    String chapitreId, {
    String? lessonId,
    JournalFields? current,
  }) => _prefill(
    line.coursId,
    chapitreId,
    lesson: chapterRef(chapitreId)?.lesson(lessonId),
    slotOrder: _slotOrder,
    current: current,
  );

  bool get canGoBack =>
      state.weeksAway > -pastWeeks &&
      _within(_shift(state.monday, -1), start: _year?.startDate);

  bool get canGoForward =>
      state.weeksAway < nextWeeks &&
      _within(_shift(state.monday, 7), end: _year?.endDate);

  static bool _within(DateTime day, {DateTime? start, DateTime? end}) =>
      (start == null || !day.isBefore(JournalCalendar.civilDay(start))) &&
      (end == null || !day.isAfter(JournalCalendar.civilDay(end)));

  static DateTime _shift(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  /// La même place dans la semaine voisine ; revenue à cette semaine,
  /// aujourd'hui.
  void shiftWeek(int weeks) {
    if (weeks < 0 ? !canGoBack : !canGoForward) return;
    final monday = _shift(state.monday, 7 * weeks);
    select(
      monday == JournalWeekState.mondayOf(state.home) ? state.home : monday,
    );
  }

  void goToday() => select(state.home);

  /// Un jour demandé, y compris par l'adresse : jamais plus loin que la
  /// semaine d'avance.
  void select(DateTime day) {
    final asked = JournalWeekState.homeOf(
      DateTime(day.year, day.month, day.day),
    );
    final furthest = _shift(
      JournalWeekState.mondayOf(state.home),
      7 * nextWeeks,
    );
    final date = JournalWeekState.mondayOf(asked).isAfter(furthest)
        ? furthest
        : asked;
    if (date == state.selected) return;
    final sameWeek = JournalWeekState.mondayOf(date) == state.monday;
    emit(
      state.copyWith(
        selected: date,
        seanceId: null,
        week: sameWeek ? state.week : null,
        closed: sameWeek ? null : const {},
      ),
    );
    if (sameWeek) return;
    _show();
    unawaited(_readClosed());
  }

  void setMode(JournalViewMode mode) => emit(state.copyWith(mode: mode));

  /// Avant la première lecture, une adresse se garde : [_show] la vérifie.
  void openSeance(
    String? id, {
    JournalWindowMode window = JournalWindowMode.read,
  }) => emit(state.copyWith(seanceId: id, window: window));

  void setWindow(JournalWindowMode window) =>
      emit(state.copyWith(window: window));

  /// Écrit une séance ; elle se voit aussitôt dans la page.
  Future<Either<Failure, JournalEntry>> save(
    JournalSeanceKey key, {
    required JournalFields fields,
    required String? chapitreId,
    JournalLesson? lesson,
  }) async {
    _writes++;
    if (!isClosed) emit(state.copyWith(saving: true));
    final result = await _save(
      key,
      fields: fields,
      chapitreId: chapitreId,
      lesson: lesson,
    );
    _writes--;
    final id = JournalIds.entryId(key);
    final before = _sources?.entries.where((e) => e.id == id).firstOrNull;
    result.fold((_) {}, _keep);
    if (!isClosed) {
      emit(state.copyWith(saving: _writes > 0, saveFailed: result.isLeft()));
      _show();
      // La leçon change où en est la classe : la prochaine séance aussi.
      if (result.fold((_) => false, (e) => e.lesson != before?.lesson)) {
        unawaited(refresh());
      }
    }
    return result;
  }

  void _keep(JournalEntry entry) {
    _edits++;
    _sources = _sources?.withEntry(entry);
  }

  /// « Remplir » : le chapitre au programme, d'un geste. Rend le titre du
  /// chapitre ; `null` si rien n'a été écrit.
  Future<String?> fill(JournalLine line) async {
    final planned = line.planned;
    final date = state.selected;
    if (planned == null || !line.isBlank) return null;
    final lesson = planned.nextLesson;
    final fields = await prefill(line, planned.id, lessonId: lesson?.id);
    if (fields == null || isClosed) return null;
    final saved = await save(
      line.keyOn(date),
      fields: fields,
      chapitreId: planned.id,
      lesson: lesson == null ? null : JournalLesson(lesson.id),
    );
    return saved.fold((_) => null, (entry) {
      if (!isClosed) {
        emit(state.copyWith(filled: (entry.id, (state.filled?.$2 ?? 0) + 1)));
      }
      _undoable[entry.id] = entry;
      return planned.title;
    });
  }

  final Map<String, JournalEntry> _undoable = {};

  /// « Annuler » vide la séance, sauf si elle a été retouchée depuis.
  Future<void> undoFill(String id) async {
    final filled = _undoable.remove(id);
    final current = _sources?.entries.where((e) => e.id == id).firstOrNull;
    if (filled == null ||
        current == null ||
        current.fields != filled.fields ||
        current.chapitreId != filled.chapitreId ||
        current.lesson != filled.lesson) {
      return;
    }
    await save(filled.key, fields: JournalFields.empty, chapitreId: null);
  }

  @override
  Future<void> close() {
    _minute?.cancel();
    _unwatch?.call();
    return super.close();
  }
}

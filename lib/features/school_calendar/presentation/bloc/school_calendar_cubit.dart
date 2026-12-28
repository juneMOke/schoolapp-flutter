import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_refusal.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/repositories/school_calendar_repository.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/calendar_view_controls.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';

/// Le calendrier scolaire à l'écran : la liste des calendriers, puis un
/// calendrier en trois vues. Tout se lit en local ; les gestes sur les
/// événements partent par le lot, les trois gestes en ligne passent par le
/// dépôt (A18).
class SchoolCalendarCubit extends Cubit<SchoolCalendarState>
    with CalendarViewControls {
  final SchoolCalendarRepository _repository;
  final DateTime Function() _schoolToday;

  SchoolCalendarCubit(
    this._repository, {
    required DateTime Function() schoolToday,
  }) : _schoolToday = schoolToday,
       super(SchoolCalendarState(today: CalendarDays.of(schoolToday()))) {
    _changes = _repository.changes.listen((_) => unawaited(_reread()));
  }

  late final StreamSubscription<void> _changes;
  bool _rereading = false;
  bool _rereadAgain = false;

  @override
  Future<void> close() {
    unawaited(_changes.cancel());
    return super.close();
  }

  /// Un envoi ou une descente vient de finir : ce que l'écran attendait (les
  /// envois en attente, un refus, la copie d'un calendrier) est peut-être là.
  /// Sans écran prêt, ou pendant un geste en ligne qui relira lui-même, rien.
  Future<void> _reread() async {
    if (_rereading) {
      _rereadAgain = true;
      return;
    }
    _rereading = true;
    try {
      do {
        _rereadAgain = false;
        if (isClosed || _inFlight) return;
        if (state.status == SchoolCalendarStatus.ready) await load();
      } while (_rereadAgain);
    } finally {
      _rereading = false;
    }
  }

  /// Lit la base locale ; [pull] tire d'abord les trois flux. Un tirage manqué
  /// ne se dit que si l'appareil n'a encore aucun calendrier : sinon ce qu'il
  /// connaît s'affiche.
  Future<void> load({bool pull = false}) async {
    try {
      final failure = pull ? await _repository.refresh() : null;
      final library = await _repository.library();
      if (failure != null && library.calendars.isEmpty) return _fail(failure);
      final scopes = await _repository.scopeOptions();
      final orphans = await _repository.orphanedRefusals();
      // Les événements de chaque calendrier, pour les cartes de la liste (au
      // plus une dizaine, tous lus en local) : posés avec elles, les nombres
      // ne passent pas par zéro.
      final events = <String, List<SchoolEventRecord>>{};
      final pending = <String, int>{};
      for (final c in library.calendars) {
        events[c.id] = await _repository.events(c.id);
        pending[c.id] = await _repository.pendingCount(c.id);
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SchoolCalendarStatus.ready,
          library: library,
          scopes: scopes,
          today: CalendarDays.of(_schoolToday()),
          libraryEvents: events,
          libraryPending: pending,
          orphans: orphans,
        ),
      );
      // Une adresse rouverte avant le chargement n'avait pas encore son mois.
      final year = state.openYear;
      if (year != null) {
        final opened = _calendarOf(year);
        // Un lien vers une année que l'appareil ne connaît pas : la liste.
        if (opened == null) return closeCalendar();
        final month = _monthWithin(opened, state.month);
        if (month != state.month) emit(state.copyWith(month: month));
      }
      await _reloadEvents();
    } catch (e) {
      _fail(StorageFailure(e.toString()));
    }
  }

  void _fail(Failure failure) {
    if (isClosed) return;
    emit(
      state.copyWith(status: SchoolCalendarStatus.failure, failure: failure),
    );
  }

  /// Réessayer depuis l'erreur : le squelette, puis la relecture.
  Future<void> retry() {
    emit(state.copyWith(status: SchoolCalendarStatus.loading));
    return load(pull: true);
  }

  /// Ouvre un calendrier (CAL-I1) : au mois en cours s'il est dans l'année,
  /// sinon au premier mois. [day] l'ouvre à cette date (« Voir dans le
  /// calendrier »), [verifyOnly] sur ses éléments à vérifier. Un autre
  /// calendrier s'ouvre sans les filtres du précédent.
  Future<void> open(
    String yearLabel, {
    DateTime? day,
    bool verifyOnly = false,
  }) async {
    final calendar = _calendarOf(yearLabel);
    final fresh = yearLabel != state.openYear;
    emit(
      state.copyWith(
        openYear: yearLabel,
        month: day != null
            ? DateTime.utc(day.year, day.month)
            : calendar == null
            ? null
            : _defaultMonth(calendar),
        selectedDay: day == null ? null : CalendarDays.of(day),
        clearSelectedDay: day == null,
        view: verifyOnly
            ? CalendarView.list
            : fresh
            ? CalendarView.month
            : null,
        hiddenNatures: fresh ? const {} : null,
        source: fresh ? CalendarSourceFilter.all : null,
        verifyOnly: verifyOnly,
      ),
    );
    await _reloadEvents();
  }

  void closeCalendar() => emit(
    state.copyWith(closeCalendar: true, events: const [], verifyOnly: false),
  );

  void showCurrentMonth() {
    final calendar = state.calendar;
    if (calendar != null) showMonth(_defaultMonth(calendar));
  }

  /// L'adresse rouverte (F5, lien) : remet chaque réglage d'un coup.
  Future<void> restore({
    required String? year,
    required CalendarView view,
    required DateTime? month,
    required DateTime? day,
    required Set<CalendarNature> hidden,
    required CalendarSourceFilter source,
    required bool verifyOnly,
    required PeriodRhythm? rhythm,
  }) async {
    final changedYear = year != state.openYear;
    final opened = year == null ? null : _calendarOf(year);
    emit(
      SchoolCalendarState(
        today: state.today,
        status: state.status,
        library: state.library,
        scopes: state.scopes,
        openYear: year,
        events: changedYear ? const [] : state.events,
        pendingCount: state.pendingCount,
        libraryEvents: state.libraryEvents,
        libraryPending: state.libraryPending,
        orphans: state.orphans,
        view: view,
        month: opened == null ? month : _monthWithin(opened, month),
        selectedDay: day,
        hiddenNatures: hidden,
        source: source,
        verifyOnly: verifyOnly,
        rhythm: rhythm,
      ),
    );
    if (changedYear) await _reloadEvents();
  }

  /// Le document officiel du ministère joint au cadre de l'année ouverte.
  Future<Either<Failure, PrintableDocument>> frameworkDocument() async {
    final calendar = state.calendar;
    if (calendar == null) return const Left(StorageFailure());
    return _repository.frameworkDocument(calendar.yearLabel);
  }

  // ── Gestes sur les événements (lot de synchro) ──

  String newEventId() => _repository.newEventId();

  /// [calendarId] : le calendrier où la saisie a commencé. L'adresse peut
  /// changer sous une fenêtre ouverte (« Précédent » du navigateur) : le geste
  /// va là où il a été pensé.
  Future<Either<Failure, Unit>> saveEvent(
    CalendarElement element, {
    String? calendarId,
  }) => _write(
    (id) => _repository.saveEvent(calendarId: id, element: element),
    calendarId: calendarId,
  );

  /// « Date vérifiée » (CAL-I13) : une modification qui retire la marque.
  Future<Either<Failure, Unit>> verify(CalendarElement element) =>
      saveEvent(element.copyWith(toVerify: false));

  Future<Either<Failure, Unit>> deleteEvent(CalendarElement element) =>
      _write((id) => _repository.deleteEvent(calendarId: id, element: element));

  /// Plusieurs suppressions dans un même lot.
  Future<Either<Failure, Unit>> deleteEvents(List<CalendarElement> elements) =>
      _write(
        (id) => _repository.deleteEvents(calendarId: id, elements: elements),
      );

  Future<Either<Failure, Unit>> _write(
    Future<Either<Failure, Unit>> Function(String calendarId) write, {
    String? calendarId,
  }) async {
    final id = calendarId ?? state.calendar?.id;
    if (id == null) return const Left(StorageFailure());
    final result = await write(id);
    await _reloadEvents();
    return result;
  }

  /// Les événements qu'un autre appareil a écrasés, rendus une fois.
  Future<List<SchoolEventRecord>> takeSuperseded() async {
    final calendar = state.calendar;
    return calendar == null
        ? const []
        : _repository.takeSuperseded(calendar.id);
  }

  // ── Gestes en ligne ──

  Future<Either<Failure, List<({String yearLabel, FrameworkState framework})>>>
  creatableYears() => _repository.creatableYears();

  /// Crée le brouillon de [yearLabel] ; [openAfter] l'ouvre aussitôt.
  Future<Either<Failure, SchoolCalendar>> create(
    String yearLabel, {
    bool openAfter = true,
  }) => _online(
    () => _repository.create(yearLabel, id: _attemptId(yearLabel)),
    openAfter: openAfter,
    targetYear: yearLabel,
    attempt: yearLabel,
  );

  /// Duplique le calendrier ouvert, ou [source] (la liste), vers l'année
  /// suivante. Les événements repris descendent avant qu'il s'affiche.
  Future<Either<Failure, SchoolCalendar>> duplicate(
    List<CalendarNature> natures, {
    SchoolCalendar? source,
    bool openAfter = true,
  }) {
    final calendar = source ?? state.calendar;
    if (calendar == null) return Future.value(const Left(StorageFailure()));
    final attempt = '${calendar.id}:${natures.map((n) => n.name).join(',')}';
    return _online(
      () => _repository.duplicate(
        source: calendar,
        natures: natures,
        targetId: _attemptId(attempt),
      ),
      attempt: attempt,
      openAfter: openAfter,
      targetYear: calendar.nextYearLabel,
      pullAfter: true,
    );
  }

  /// Supprime un brouillon jamais publié. La liste se relit par [load], une
  /// fois la carte sortie.
  Future<Either<Failure, Unit>> deleteDraft(SchoolCalendar draft) async {
    if (_inFlight) return const Left(StorageFailure());
    _inFlight = true;
    final Either<Failure, Unit> result;
    try {
      result = await _repository.deleteDraft(await _asKnown(draft));
    } finally {
      _inFlight = false;
    }
    if (_isRefusal(result) && !isClosed) await load(pull: true);
    return result;
  }

  /// Écarte les ajouts refusés d'un brouillon supprimé ailleurs.
  Future<void> dismissOrphans() async {
    await _repository.dismissOrphanedRefusals();
    if (!isClosed) await load();
  }

  /// Publie le calendrier ouvert, ou [source] (le bandeau de la liste) :
  /// depuis la liste, on y reste, et le bandeau passe « En vigueur ».
  Future<Either<Failure, SchoolCalendar>> publish({SchoolCalendar? source}) {
    final calendar = source ?? state.calendar;
    if (calendar == null) return Future.value(const Left(StorageFailure()));
    return _online(
      () async => _repository.publish(await _asKnown(calendar)),
      openAfter: source == null,
    );
  }

  /// Le calendrier tel que l'appareil le connaît maintenant : l'envoi de nos
  /// gestes a pu faire avancer sa révision depuis la dernière lecture.
  Future<SchoolCalendar> _asKnown(SchoolCalendar calendar) async {
    try {
      final known = (await _repository.library()).calendars;
      return known.where((c) => c.id == calendar.id).firstOrNull ?? calendar;
    } catch (_) {
      return calendar;
    }
  }

  /// L'identifiant d'un geste qui crée : le même tant que le serveur n'a pas
  /// répondu, un nouvel essai retrouve alors ce que le premier a créé.
  final Map<String, String> _attempts = {};

  String _attemptId(String attempt) =>
      _attempts.putIfAbsent(attempt, _repository.newEventId);

  /// Un geste en ligne réussi rouvre la bibliothèque, puis le calendrier rendu.
  /// Un second appui pendant l'envoi ne relance pas le geste (I19).
  bool _inFlight = false;

  /// Un refus dit que l'appareil est en retard : il relit. Une réponse perdue
  /// aussi : si le calendrier de [targetYear] est là, le geste avait réussi.
  Future<Either<Failure, SchoolCalendar>> _online(
    Future<Either<Failure, SchoolCalendar>> Function() call, {
    bool openAfter = true,
    String? targetYear,
    bool pullAfter = false,
    String? attempt,
  }) async {
    if (_inFlight) return const Left(StorageFailure());
    _inFlight = true;
    final from = state.openYear;
    final known = targetYear == null || _calendarOf(targetYear) != null;
    var result = await call().whenComplete(() => _inFlight = false);
    if (result.isRight() || _isRefusal(result)) _attempts.remove(attempt);
    if (isClosed) return result;
    if (result.isRight()) {
      await load(pull: pullAfter);
    } else if (_isRefusal(result) || !known) {
      await load(pull: true);
      final found = known ? null : _calendarOf(targetYear);
      if (found != null && !_isRefusal(result)) result = Right(found);
    }
    final calendar = result.toOption().toNullable();
    // Pendant l'attente, on a pu ouvrir un autre calendrier : on l'y laisse.
    if (calendar != null && openAfter && !isClosed && state.openYear == from) {
      await open(calendar.yearLabel);
    }
    return result;
  }

  static bool _isRefusal(Either<Failure, Object?> result) =>
      result.fold((f) => f is CalendarRefusalFailure, (_) => false);

  Future<void> _reloadEvents() async {
    final calendar = state.calendar;
    if (calendar == null) return;
    try {
      final events = await _repository.events(calendar.id);
      final pending = await _repository.pendingCount(calendar.id);
      if (isClosed) return;
      emit(
        state.copyWith(
          events: events,
          pendingCount: pending,
          // La carte du calendrier suit ses gestes, sans relire la liste.
          libraryEvents: {...state.libraryEvents, calendar.id: events},
          libraryPending: {...state.libraryPending, calendar.id: pending},
        ),
      );
      // Le dernier élément est vérifié : le filtre n'a plus rien à montrer, et
      // ce qui l'éteint disparaît avec lui.
      if (state.verifyOnly && state.toVerifyCount == 0) {
        emit(state.copyWith(verifyOnly: false));
      }
    } catch (e) {
      _fail(StorageFailure(e.toString()));
    }
  }

  SchoolCalendar? _calendarOf(String yearLabel) {
    for (final c in state.library.calendars) {
      if (c.yearLabel == yearLabel) return c;
    }
    return null;
  }

  /// [month] s'il est dans l'année, sinon le mois par défaut.
  DateTime _monthWithin(SchoolCalendar calendar, DateTime? month) {
    if (month == null) return _defaultMonth(calendar);
    final first = calendar.startDate;
    final last = calendar.endDate;
    final outside =
        month.isBefore(DateTime.utc(first.year, first.month)) ||
        month.isAfter(DateTime.utc(last.year, last.month));
    return outside ? _defaultMonth(calendar) : month;
  }

  DateTime _defaultMonth(SchoolCalendar calendar) {
    final today = state.today;
    return CalendarDays.within(today, calendar.startDate, calendar.endDate)
        ? DateTime.utc(today.year, today.month)
        : DateTime.utc(calendar.startDate.year, calendar.startDate.month);
  }
}

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_refusal.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/repositories/school_calendar_repository.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';

/// Les gestes en ligne sur un calendrier : créer, dupliquer, supprimer un
/// brouillon, publier. Un seul à la fois ; un refus fait relire.
mixin CalendarOnlineGestures on Cubit<SchoolCalendarState> {
  SchoolCalendarRepository get repository;

  Future<void> load({bool pull = false});

  Future<void> open(String yearLabel, {DateTime? day, bool verifyOnly = false});

  SchoolCalendar? calendarOf(String yearLabel);

  /// Un geste en ligne attend sa réponse : il relira lui-même.
  bool get isBusy => _busy;

  Future<Either<Failure, List<({String yearLabel, FrameworkState framework})>>>
  creatableYears() => repository.creatableYears();

  /// Crée le brouillon de [yearLabel] ; [openAfter] l'ouvre aussitôt.
  Future<Either<Failure, SchoolCalendar>> create(
    String yearLabel, {
    bool openAfter = true,
  }) => _online(
    () => repository.create(yearLabel, id: _attemptId(yearLabel)),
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
      () => repository.duplicate(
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
    if (_busy) return const Left(StorageFailure());
    _busy = true;
    final Either<Failure, Unit> result;
    try {
      result = await repository.deleteDraft(await _asKnown(draft));
    } finally {
      _busy = false;
    }
    if (_isRefusal(result) && !isClosed) await load(pull: true);
    return result;
  }

  /// Écarte les ajouts refusés d'un brouillon supprimé ailleurs.
  Future<void> dismissOrphans() async {
    await repository.dismissOrphanedRefusals();
    if (!isClosed) await load();
  }

  /// Publie le calendrier ouvert, ou [source] (le bandeau de la liste) :
  /// depuis la liste, on y reste, et le bandeau passe « En vigueur ».
  Future<Either<Failure, SchoolCalendar>> publish({SchoolCalendar? source}) {
    final calendar = source ?? state.calendar;
    if (calendar == null) return Future.value(const Left(StorageFailure()));
    return _online(
      () async => repository.publish(await _asKnown(calendar)),
      openAfter: source == null,
    );
  }

  /// Le calendrier tel que l'appareil le connaît maintenant : l'envoi de nos
  /// gestes a pu faire avancer sa révision depuis la dernière lecture.
  Future<SchoolCalendar> _asKnown(SchoolCalendar calendar) async {
    try {
      final known = (await repository.library()).calendars;
      return known.where((c) => c.id == calendar.id).firstOrNull ?? calendar;
    } catch (_) {
      return calendar;
    }
  }

  /// L'identifiant d'un geste qui crée : le même tant que le serveur n'a pas
  /// répondu, un nouvel essai retrouve alors ce que le premier a créé.
  final Map<String, String> _attempts = {};

  String _attemptId(String attempt) =>
      _attempts.putIfAbsent(attempt, repository.newEventId);

  /// Un geste en ligne réussi rouvre la bibliothèque, puis le calendrier rendu.
  /// Un second appui pendant l'envoi ne relance pas le geste (I19).
  bool _busy = false;

  /// Un refus dit que l'appareil est en retard : il relit. Une réponse perdue
  /// aussi : si le calendrier de [targetYear] est là, le geste avait réussi.
  Future<Either<Failure, SchoolCalendar>> _online(
    Future<Either<Failure, SchoolCalendar>> Function() call, {
    bool openAfter = true,
    String? targetYear,
    bool pullAfter = false,
    String? attempt,
  }) async {
    if (_busy) return const Left(StorageFailure());
    _busy = true;
    final from = state.openYear;
    final known = targetYear == null || calendarOf(targetYear) != null;
    var result = await call().whenComplete(() => _busy = false);
    if (result.isRight() || _isRefusal(result)) _attempts.remove(attempt);
    if (isClosed) return result;
    if (result.isRight()) {
      await load(pull: pullAfter);
    } else if (_isRefusal(result) || !known) {
      await load(pull: true);
      final found = known ? null : calendarOf(targetYear);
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
}

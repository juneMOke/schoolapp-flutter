import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope_options.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';

/// Ce que l'appareil connaît du calendrier de l'école, lu en local.
class CalendarLibrary {
  final List<SchoolCalendar> calendars;
  final List<NationalFramework> frameworks;

  /// Le cadre ou les événements n'ont encore jamais fini de descendre.
  final bool partial;

  const CalendarLibrary({
    required this.calendars,
    required this.frameworks,
    this.partial = false,
  });

  NationalFramework? frameworkOf(String yearLabel) {
    for (final f in frameworks) {
      if (f.yearLabel == yearLabel) return f;
    }
    return null;
  }

  /// Le début du cadre de l'année suivante, pour la phase (A3).
  DateTime? nextFrameworkStartOf(SchoolCalendar calendar) {
    final next = calendar.nextYearLabel;
    return next == null ? null : frameworkOf(next)?.startDate;
  }
}

/// Le calendrier scolaire : lecture 100 % locale, écriture des événements
/// 100 % lot de synchro, web compris (A18). Seuls créer, dupliquer et publier
/// sont des appels en ligne.
abstract class SchoolCalendarRepository {
  /// Un signal à chaque fois que la base locale a pu changer sans geste de
  /// l'écran : un envoi terminé (accepté, refusé, écrasé), une descente.
  Stream<void> get changes;

  Future<CalendarLibrary> library();

  Future<List<SchoolEventRecord>> events(String calendarId);

  /// Les cycles et niveaux de l'année en cours (« Concerne », rythmes).
  Future<CalendarScopeOptions> scopeOptions();

  /// Ajoute ou modifie un événement de l'école ; « date vérifiée » est une
  /// modification qui pose `toVerify:false`.
  Future<Either<Failure, Unit>> saveEvent({
    required String calendarId,
    required CalendarElement element,
  });

  Future<Either<Failure, Unit>> deleteEvent({
    required String calendarId,
    required CalendarElement element,
  });

  /// Supprime ensemble, dans un même lot : le serveur juge les périodes sur
  /// ce que le lot entier laisse (rétablir une période et ses sous-périodes).
  Future<Either<Failure, Unit>> deleteEvents({
    required String calendarId,
    required List<CalendarElement> elements,
  });

  /// Un nouvel identifiant d'événement, fabriqué par l'appareil.
  String newEventId();

  /// Les gestes du calendrier encore sur l'appareil (« Publier » attend).
  Future<int> pendingCount(String calendarId);

  /// Les événements qu'un autre appareil a écrasés, rendus une fois.
  Future<List<SchoolEventRecord>> takeSuperseded(String calendarId);

  /// Les ajouts refusés parce que leur brouillon a été supprimé ailleurs : ils
  /// n'ont plus de calendrier où se montrer, la liste les montre donc.
  Future<List<SchoolEventRecord>> orphanedRefusals();

  /// Écarte ces ajouts refusés, à la demande de l'utilisateur.
  Future<void> dismissOrphanedRefusals();

  /// Tire les trois flux du calendrier ; rend pourquoi les calendriers ne sont
  /// pas descendus, `null` s'ils sont à jour.
  Future<Failure?> refresh();

  // ── En ligne ──
  Future<Either<Failure, List<({String yearLabel, FrameworkState framework})>>>
  creatableYears();

  /// [id] : le même à chaque nouvel essai, pour qu'une réponse perdue ne crée
  /// pas deux calendriers.
  Future<Either<Failure, SchoolCalendar>> create(
    String yearLabel, {
    String? id,
  });

  Future<Either<Failure, SchoolCalendar>> duplicate({
    required SchoolCalendar source,
    required List<CalendarNature> natures,
    String? targetId,
  });

  Future<Either<Failure, SchoolCalendar>> publish(SchoolCalendar calendar);

  /// Supprime un brouillon jamais publié, avec ses événements. Un brouillon
  /// déjà supprimé est un succès (réponse perdue, autre appareil).
  Future<Either<Failure, Unit>> deleteDraft(SchoolCalendar draft);

  /// Le document officiel du ministère joint au cadre de [yearLabel].
  Future<Either<Failure, PrintableDocument>> frameworkDocument(
    String yearLabel,
  );
}

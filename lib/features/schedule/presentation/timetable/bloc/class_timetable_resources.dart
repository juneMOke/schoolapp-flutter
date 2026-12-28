import 'package:school_app_flutter/features/classes/data/repositories/offline/classroom_pull_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/repositories/enrollment_pull_repository_impl.dart';
import 'package:school_app_flutter/features/schedule/data/sync/time_grids_pull_handler.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_pull_handlers.dart';
import 'package:school_app_flutter/features/school_calendar/data/sync/calendar_pullers.dart';

/// Les flux que l'emploi du temps par classe re-tire à la demande (F5,
/// « Réessayer », après une publication, une version dépassée).
const Set<String> kClassTimetableResources = {
  kScheduleTimeGridsResource,
  'schedule_time_slots',
  kScheduleProgrammesResource,
  kScheduleTimetablesResource,
  kScheduleTimetableCellsResource,
};

/// Le calendrier publié, qui dit les jours sans cours (EDT-R17). Tiré à part :
/// son échec ne doit pas passer pour celui de l'emploi du temps.
const Set<String> kClassTimetableCalendarResources = {
  kCalendarFrameworkResource,
  kCalendarCalendarsResource,
  kCalendarEventsResource,
};

/// Les classes et leurs niveaux, tirés seulement s'ils manquent : à la première
/// ouverture, les horaires arrivent parfois avant eux.
const Set<String> kClassTimetableClassResources = {
  EnrollmentPullRepositoryImpl.referentialResource,
  kClassroomsResource,
};

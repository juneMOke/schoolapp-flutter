import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';

/// La semaine datée de l'emploi du temps (EDT-R17) : la navigation ‹ › et ce
/// que le calendrier publié dit de la semaine pour la classe choisie.
mixin DatedWeekCubit on Cubit<ClassTimetableState> {
  ClassCalendarReader? get calendarReader;

  /// Aujourd'hui, à l'heure de l'école.
  DateTime Function() get schoolToday;

  /// Le lundi de la semaine en cours.
  DateTime get thisWeek => CalendarDays.mondayOf(schoolToday());

  /// Le lundi affiché : la semaine choisie, sinon la reprise des cours, sinon
  /// la semaine en cours.
  DateTime get shownWeek => state.week ?? state.resumption ?? thisWeek;

  /// Semaine précédente / suivante (I24).
  Future<void> shiftWeek(int delta) =>
      setWeek(CalendarDays.addDays(shownWeek, 7 * delta));

  /// `null` : la semaine par défaut.
  Future<void> setWeek(DateTime? monday) async {
    final target = monday == null ? null : CalendarDays.mondayOf(monday);
    // Tant que la classe n'est pas lue, la semaine par défaut est inconnue :
    // celle de l'adresse est gardée telle quelle.
    final isDefault =
        state.view != null && target == (state.resumption ?? thisWeek);
    emit(
      target == null || isDefault
          ? state.copyWith(clearWeek: true)
          : state.copyWith(week: target),
    );
    await reloadCalendar();
  }

  Future<void> reloadCalendar() async {
    final selected = state.selected;
    if (calendarReader == null || selected == null) return;
    final monday = shownWeek;
    final week = await calendarOf(selected, monday);
    if (isClosed || state.classroomId != selected.classroomId) return;
    // Deux semaines feuilletées vite : seule la dernière compte.
    if (shownWeek != monday) return;
    emit(
      week == null
          ? state.copyWith(clearCalendar: true)
          : state.copyWith(calendar: week),
    );
  }

  /// Le retour des cours pour [view] ; `null` sans calendrier.
  Future<LessonsReturn?> resumptionOf(ClassTimetableView view) async {
    try {
      return await calendarReader?.resumption(
        view.classroom,
        today: schoolToday(),
        lessonDays: {
          for (final c in view.published)
            if (!c.isEmpty) c.day,
        },
      );
    } catch (_) {
      return null;
    }
  }

  /// Le calendrier n'est qu'un bandeau : sans lui, la grille reste juste.
  Future<ClassCalendarWeek?> calendarOf(
    TimetableClassOption classroom,
    DateTime monday,
  ) async {
    try {
      return await calendarReader?.week(
        classroom,
        monday,
        CalendarDays.addDays(monday, 6),
      );
    } catch (_) {
      return null;
    }
  }
}

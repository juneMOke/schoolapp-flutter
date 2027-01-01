import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_seance_key.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_ids.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/pages/class_timetable_page.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/pages/teacher_journals_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// D'un écran du module Cours à l'autre, dans la coquille, comme un choix du
/// menu. L'adresse dit ce que l'arrivée montre.
abstract final class CoursNavigation {
  static const dayParam = 'jour';
  static const seanceParam = 'seance';
  static const courseParam = 'cours';
  static const evaluationParam = 'evaluation';

  static bool _canOpen(BuildContext context, String subMenuId) =>
      canAccessSubMenu(
        subMenuId,
        PermissionGate.maybeBlocOf(context)?.state.permissions,
      );

  /// Une évaluation d'un cours dans « Mes évaluations » ; `null` si le compte
  /// n'y a pas accès.
  static ValueChanged<String>? evaluationOpener(
    BuildContext context,
    String coursId,
  ) => !_canOpen(context, MenuConstants.myCoursesId)
      ? null
      : (evaluationId) => _open(
          context,
          MenuConstants.myCoursesId,
          AppLocalizations.of(context)!.subMenuMyCourses,
          {courseParam: coursId, evaluationParam: evaluationId},
        );

  /// Le journal ouvert sur une séance ; `null` si le compte n'y a pas accès.
  static ValueChanged<JournalSeanceKey>? journalOpener(BuildContext context) {
    if (!_canOpen(context, MenuConstants.classJournalId)) return null;
    return (seance) => _open(
      context,
      MenuConstants.classJournalId,
      AppLocalizations.of(context)!.subMenuClassJournal,
      {
        dayParam: CalendarDays.format(seance.date),
        seanceParam: JournalIds.entryId(seance),
      },
    );
  }

  /// Mon journal, sans choisir de séance ; `null` si le compte n'y a pas accès.
  static VoidCallback? journalHomeOpener(BuildContext context) {
    if (!_canOpen(context, MenuConstants.classJournalId)) return null;
    return () => _open(
      context,
      MenuConstants.classJournalId,
      AppLocalizations.of(context)!.subMenuClassJournal,
      const {},
    );
  }

  /// L'emploi du temps de l'enseignant ; `null` si le compte n'y a pas accès.
  static VoidCallback? timetableOpener(BuildContext context) {
    if (!_canOpen(context, MenuConstants.timetableId)) return null;
    return () => _open(
      context,
      MenuConstants.timetableId,
      AppLocalizations.of(context)!.subMenuTimetable,
      const {},
    );
  }

  /// Le journal des enseignants (Orga pédagogique), à la semaine de [day].
  static void openTeacherJournals(BuildContext context, {DateTime? day}) =>
      _open(
        context,
        MenuConstants.teacherJournalsId,
        AppLocalizations.of(context)!.subMenuTeacherJournals,
        {
          if (day != null)
            TeacherJournalsPage.weekParam: CalendarDays.format(
              DateTime(day.year, day.month, day.day - day.weekday + 1),
            ),
        },
        menuId: MenuConstants.teachingMenuId,
      );

  /// L'emploi du temps d'une classe (Agenda & Horaires).
  static void openClassTimetable(BuildContext context, String classroomId) =>
      _open(
        context,
        MenuConstants.classTimetableId,
        AppLocalizations.of(context)!.occTimetable,
        {ClassTimetablePage.classParam: classroomId},
        menuId: MenuConstants.agendaMenuId,
      );

  /// Le jour que porte l'adresse à l'arrivée ; `null` : aucun.
  static DateTime? requestedDay(BuildContext context) {
    final router = LocationQuery.ownedBy(context);
    return router == null
        ? null
        : CalendarDays.tryParse(LocationQuery.read(router, dayParam));
  }

  static void _open(
    BuildContext context,
    String subMenuId,
    String title,
    Map<String, String> params, {
    String menuId = MenuConstants.coursesMenuId,
  }) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(
        Uri(
          path: AppRoutesNames.homeSubMenuPath(subMenuId),
          queryParameters: params,
        ).toString(),
      );
      return;
    }
    context.read<NavigationBloc>().add(
      SubMenuItemSelected(menuId: menuId, subMenuId: subMenuId, title: title),
    );
  }
}

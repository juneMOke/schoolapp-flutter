import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/mark_band.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_notation_visuals.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_notation_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/eval_duree.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots de Mes évaluations, à un seul endroit : listes, cours, aperçus et
/// évaluation ouverte disent la même chose de la même façon.
abstract final class SuiviLabels {
  /// « d'algèbre », « de français » : `true` devant une voyelle ou un h muet.
  static String elides(String branche) => '${_vowel.hasMatch(branche)}';

  static final _vowel = RegExp('^[aàâeéèêiîoôuùyh]', caseSensitive: false);

  /// « 10 juin 2026 ».
  static String date(BuildContext context, DateTime day) =>
      '${TimetableDates.day(context, day)} ${day.year}';

  /// Le titre stocké, sinon « Interrogation du 12 juin 2026 ».
  static String title(BuildContext context, TrackedEvaluation eval) {
    final titre = eval.titre?.trim() ?? '';
    if (titre.isNotEmpty) return titre;
    final l10n = AppLocalizations.of(context)!;
    return l10n.evalDerivedName(
      typeEvaluationLabel(l10n, eval.type),
      date(context, eval.date),
    );
  }

  /// « Dans 2 jours » ; `null` une fois le jour passé.
  static String? relative(
    AppLocalizations l10n,
    TrackedEvaluation eval,
    DateTime today,
  ) {
    final days = eval.daysFrom(today);
    return days < 0 ? null : l10n.crsEvInDays(days);
  }

  /// « Dans 2 jours, 12 juin 2026 ».
  static String when(
    BuildContext context,
    TrackedEvaluation eval,
    DateTime today,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final day = date(context, eval.date);
    final soon = relative(l10n, eval, today);
    return soon == null ? day : l10n.crsEvWhen(soon, day);
  }

  /// « Mathématiques 7A ».
  static String course(AppLocalizations l10n, CourseTracking course) =>
      l10n.crsEvCourseClass(
        course.branche,
        ClassroomIdentity.inText(course.className),
      );

  /// « 7e CTEB A, Salle 12 ».
  static String classRoom(AppLocalizations l10n, CourseTracking course) {
    final room = course.room?.trim() ?? '';
    return room.isEmpty
        ? course.className
        : l10n.crsEvClassRoom(course.className, room);
  }

  /// Deux périodes scolaires : des semestres ; sinon des trimestres.
  static String semester(AppLocalizations l10n, CourseTracking course, int n) =>
      course.semesters.length == 2
      ? l10n.crsEvSemester(n)
      : l10n.crsEvTrimester(n);

  /// Le nom donné par la grille de l'école, sinon « 2ème période », « Examen ».
  static String period(AppLocalizations l10n, CoursePeriod period) =>
      period.intitule?.libelle ??
      (period.isExam ? l10n.crsEvExam : l10n.crsEvPeriod(period.ordre));

  /// « mai à juin 2026 » ; `null` sans dates.
  static String? months(BuildContext context, CoursePeriod period) {
    final start = period.start;
    final end = period.end;
    if (start == null || end == null) return null;
    final from = TimetableDates.month(context, start);
    final to = '${TimetableDates.month(context, end)} ${end.year}';
    if (start.year == end.year && start.month == end.month) return _up(to);
    return _up(
      AppLocalizations.of(
        context,
      )!.crsEvMonths(start.year == end.year ? from : '$from ${start.year}', to),
    );
  }

  /// « 45 min », « 1 h », « 1 h 30 ».
  static String duration(AppLocalizations l10n, int minutes) =>
      formatDuree(l10n, minutes);

  static String _up(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  /// « 6,8 » : une décimale, à la virgule en français.
  static String points(BuildContext context, double value) {
    final text = formatPoints(value);
    return Localizations.localeOf(context).languageCode == 'fr'
        ? text.replaceFirst('.', ',')
        : text;
  }

  /// L'encre d'une moyenne ; la même règle partout (§ couleurs, 50 et 70 %).
  static ({Color ink, Color soft, Color bar}) band(MarkBand band) =>
      switch (band) {
        MarkBand.low => (
          ink: AppColors.error,
          soft: AppColors.crsLowSoft,
          bar: AppColors.error,
        ),
        MarkBand.middle => (
          ink: AppColors.warningInk,
          soft: AppColors.crsTodoSoft,
          bar: AppColors.orDoux,
        ),
        MarkBand.high => (
          ink: AppColors.vertSavane,
          soft: AppColors.crsDoneSoft,
          bar: AppColors.vertSavane,
        ),
      };
}

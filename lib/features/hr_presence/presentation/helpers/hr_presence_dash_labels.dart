import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_dashboard.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots et les couleurs du tableau de bord des présences.
abstract final class HrPresenceDashLabels {
  /// Les couleurs des quatre statuts, les mêmes sur toutes les cartes.
  static const Color onTime = AppColors.presenceMarkPresent;
  static const Color late = AppColors.presenceMarkLate;
  static const Color absent = AppColors.presenceMarkAbsent;
  static const Color waiting = AppColors.hrPresDashWaiting;

  /// « NOM POST-NOM Prénom ».
  static String name(HrAttendanceAgent agent) => PersonNameFormat.full(
    lastName: agent.lastName,
    surname: agent.middleName,
    firstName: agent.firstName,
  );

  /// « septembre 2026 » depuis `2026-09`.
  static String month(String month, MaterialLocalizations dates) {
    final date = DateTime.tryParse('$month-01');
    return date == null ? month : dates.formatMonthYear(date);
  }

  /// « vendredi 4 septembre 2026 » depuis `2026-09-04`.
  static String fullDay(String day, MaterialLocalizations dates) {
    final date = DateTime.tryParse(day);
    return date == null ? day : HrPresenceLabels.fullDate(date, dates);
  }

  /// « 4 sept. 2026 ».
  static String mediumDay(String day, MaterialLocalizations dates) {
    final date = DateTime.tryParse(day);
    return date == null ? day : HrPresenceLabels.longDate(date, dates);
  }

  static String percent(int? value, AppLocalizations l10n) =>
      value == null ? l10n.hrPresenceNoValue : l10n.presenceRateValue(value);

  /// Sous une colonne : « mar. 1 », ou « sept. » mois par mois.
  static String barLabel(
    HrAttendanceBar bar,
    HrAttendanceGranularity granularity,
    AppLocalizations l10n,
  ) {
    final monthly = granularity == HrAttendanceGranularity.month;
    final date = DateTime.tryParse(monthly ? '${bar.key}-01' : bar.key);
    if (date == null) return bar.key;
    return monthly
        ? l10n.hrPresenceMonthShort('${date.month}')
        : l10n.hrPresenceWeekdayDay('${date.weekday}', date.day);
  }

  /// L'info-bulle d'une colonne, lue aussi par le lecteur d'écran.
  static String barSentence(
    HrAttendanceBar bar,
    HrAttendanceGranularity granularity,
    AppLocalizations l10n,
    MaterialLocalizations dates,
  ) => l10n.hrPresDashDayBar(
    granularity == HrAttendanceGranularity.month
        ? month(bar.key, dates)
        : fullDay(bar.key, dates),
    bar.onTime,
    bar.late,
    bar.absences,
    bar.notScored,
  );

  static String cell(HrAttendanceCell cell, AppLocalizations l10n) =>
      switch (cell) {
        HrAttendanceCell.present => l10n.hrPresDashCellPresent,
        HrAttendanceCell.late => l10n.hrPresDashCellLate,
        HrAttendanceCell.absentJustified => l10n.hrPresDashCellJustified,
        HrAttendanceCell.absentUnjustified => l10n.hrPresDashCellUnjustified,
        HrAttendanceCell.none => l10n.hrPresDashCellNone,
        HrAttendanceCell.off => l10n.hrPresDashCellOff,
      };

  /// `null` : la case se hachure (non pointé) ou reste vide (hors contrat).
  static Color? cellColor(HrAttendanceCell cell) => switch (cell) {
    HrAttendanceCell.present => onTime,
    HrAttendanceCell.late => late,
    HrAttendanceCell.absentJustified => AppColors.presenceMarkAbsentBorder,
    HrAttendanceCell.absentUnjustified => absent,
    HrAttendanceCell.none || HrAttendanceCell.off => null,
  };
}

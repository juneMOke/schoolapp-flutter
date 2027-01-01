import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dashboard/dashboard_period_tabs.dart';
import 'package:school_app_flutter/core/entities/dashboard_period.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots de RH · Présences qui dépendent de la donnée : l'en-tête, le
/// graphique, la liste et le PDF nomment la même fenêtre.
abstract final class HrPresenceLabels {
  /// « 23 oct. 2026 ».
  static String longDate(DateTime day, MaterialLocalizations dates) =>
      dates.formatMediumDate(day);

  /// « vendredi 23 octobre 2026 ».
  static String fullDate(DateTime day, MaterialLocalizations dates) =>
      dates.formatFullDate(day);

  /// Le détail de la fenêtre, selon la période (spec §1) : la date longue du
  /// jour, « du … au … », le mois, ou l'année scolaire jusqu'à aujourd'hui.
  static String windowDetail(
    DashboardWindow window,
    DashboardPeriod period,
    AppLocalizations l10n,
    MaterialLocalizations dates, {
    String? schoolYear,
  }) {
    if (window.isSingleDay) return fullDate(window.to, dates);
    final to = longDate(window.to, dates);
    return switch (period) {
      DashboardPeriod.month => dates.formatMonthYear(window.to),
      DashboardPeriod.year when schoolYear != null => l10n.hrPresenceWindowYear(
        schoolYear,
        to,
      ),
      _ => l10n.hrPresenceWindowRange(longDate(window.from, dates), to),
    };
  }

  /// « Ce mois · octobre 2026 » : la période et son détail.
  static String period(
    DashboardWindow window,
    DashboardPeriod period,
    AppLocalizations l10n,
    MaterialLocalizations dates, {
    String? schoolYear,
  }) => l10n.hrJoin(
    period == DashboardPeriod.year
        ? l10n.hrPresDashYear
        : DashboardPeriodTabs.labelOf(period, l10n),
    windowDetail(window, period, l10n, dates, schoolYear: schoolYear),
  );

  /// Le nom affiché d'un agent, dans l'ordre du Personnel : nom, post-nom,
  /// prénom.
  static String fullName(HrAttendanceAgent agent) => [
    agent.lastName,
    agent.middleName ?? '',
    agent.firstName ?? '',
  ].map((part) => part.trim()).where((part) => part.isNotEmpty).join(' ');
}

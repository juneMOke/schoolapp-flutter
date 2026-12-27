import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les phrases des écoles, communes aux cartes, à la fiche et au tableau de
/// bord : le serveur donne des codes et des valeurs, jamais des phrases.
abstract final class SchoolTexts {
  /// « 10/12 » d'un jour du calendrier, lu brut.
  static String shortDate(DateTime day) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(day.day)}/${two(day.month)}';
  }

  /// « Promoteur », ou le rôle quand aucun titre n'est posé ; `null` pour
  /// l'équipe ETEELO, qui n'a pas de rôle dans l'école.
  static String? position(MySchool school, AppLocalizations l10n) {
    final title = school.title?.trim() ?? '';
    if (title.isNotEmpty) return title;
    final role = school.role;
    return role == null ? null : l10n.msRole(role);
  }

  static String state(SchoolState state, AppLocalizations l10n) =>
      switch (state) {
        SchoolState.active => l10n.msStateActive,
        SchoolState.watch => l10n.msStateWatch,
        SchoolState.stopped => l10n.msStateStopped,
      };

  /// [asOf] est le jour des chiffres, pas celui de l'appareil : une photo de
  /// lundi relue jeudi ne dit pas « hier ».
  static String register(
    RegisterFigures register,
    DateTime asOf,
    AppLocalizations l10n,
  ) {
    if (register.isOpen) {
      final since = register.openSince ?? register.lastDay;
      return since == null ? '—' : l10n.msRegisterOpenOn(shortDate(since));
    }
    final day = register.lastDay;
    if (day == null) return '—';
    return isDayBefore(day, asOf)
        ? l10n.msRegisterClosedYesterday
        : l10n.msRegisterClosedOn(shortDate(day));
  }

  static bool isDayBefore(DateTime day, DateTime asOf) =>
      DateUtils.isSameDay(day, DateTime(asOf.year, asOf.month, asOf.day - 1));

  /// « il y a 22 h », « hier », « il y a 6 jours » : le temps écoulé, en jours
  /// de calendrier. [asOf] est à l'heure de l'école.
  static String since(DateTime? at, DateTime asOf, AppLocalizations l10n) {
    if (at == null) return '—';
    final wall = SchoolTime.wallClock(at);
    final hours = asOf.difference(wall).inHours;
    if (hours < 1) return l10n.msJustNow;
    if (hours < 24) return l10n.msHoursAgo(hours);
    final days = DateTime.utc(
      asOf.year,
      asOf.month,
      asOf.day,
    ).difference(DateTime.utc(wall.year, wall.month, wall.day)).inDays;
    return days < 2 ? l10n.msYesterday : l10n.msDaysAgo(days);
  }

  /// « +14 », « -15 », « 0 ».
  static String signed(int value) =>
      value > 0 ? '+${formatCount(value)}' : formatCount(value);

  /// « 74 % », ou un taux PAR monnaie : « 63 % $ · 71 % FC ».
  static String rates(RecoveryFigures recovery) => _rates({
    for (final rate in recovery.byCurrency) rate.currency: rate.percent,
  });

  static String totalRates(SchoolsTotals totals) => _rates({
    for (final m in totals.money)
      if (m.recoveryPercent != null) m.currency: m.recoveryPercent!,
  });

  static String _rates(Map<String, int> rates) => switch (rates.length) {
    0 => '—',
    1 => '${rates.values.single} %',
    _ => [
      for (final MapEntry(:key, :value) in rates.entries)
        '$value % ${MoneyFormat.symbolOf(key)}',
    ].join(' · '),
  };

  /// Ce qu'il faut savoir du point, sous son titre.
  static String issueBody(
    SchoolIssue issue,
    SchoolsDashboard? dashboard,
    AppLocalizations l10n,
  ) {
    final alert = dashboard?.thresholds['recovery']?.alert;
    return switch (issue.code) {
      IssueCode.noActivity => l10n.msIssueNoActivityBody,
      IssueCode.seriousIncident => l10n.msIssueIncidentBody,
      IssueCode.registerNotClosed => l10n.msIssueRegisterBody,
      IssueCode.payrollUnpaid => l10n.msIssuePayrollBody(
        _int(issue.values['count']),
      ),
      IssueCode.lowRecovery =>
        alert == null ? '' : l10n.msIssueRecoveryBody(alert.round()),
      IssueCode.expensesToApprove => l10n.msIssueExpensesBody,
      IssueCode.reportCardsReady => l10n.msIssueReportCardsBody,
      IssueCode.examGradesLow => l10n.msIssueGradesBody(
        '${issue.values['stage'] ?? '—'}',
      ),
    };
  }

  static String issue(SchoolIssue issue, AppLocalizations l10n) {
    final values = issue.values;
    final count = _int(values['count']);
    final date = _date(values['date']);
    final day = date == null ? '—' : shortDate(date);
    return switch (issue.code) {
      // Sans dernière saisie, « 0 jour » mentirait : l'école n'a rien saisi.
      IssueCode.noActivity =>
        values['lastEntryAt'] == null
            ? l10n.msIssueNoActivityNever
            : l10n.msIssueNoActivity(_int(values['days'])),
      IssueCode.seriousIncident =>
        count > 1 ? l10n.msIssueIncidents(count) : l10n.msIssueIncident(day),
      IssueCode.registerNotClosed => l10n.msIssueRegister(day),
      IssueCode.payrollUnpaid => l10n.msIssuePayroll(
        _month(values['month'], l10n),
      ),
      IssueCode.lowRecovery => l10n.msIssueRecovery(_int(values['percent'])),
      IssueCode.expensesToApprove => l10n.msIssueExpenses(count),
      IssueCode.reportCardsReady => l10n.msIssueReportCards(
        '${values['stage'] ?? '—'}',
      ),
      IssueCode.examGradesLow => l10n.msIssueGrades(_int(values['percent'])),
    };
  }

  static IconData issueIcon(IssueCode code) => switch (code) {
    IssueCode.noActivity => Icons.wifi_off_rounded,
    IssueCode.seriousIncident => Icons.warning_amber_rounded,
    IssueCode.registerNotClosed => Icons.lock_outline_rounded,
    IssueCode.payrollUnpaid => Icons.payments_outlined,
    IssueCode.lowRecovery => Icons.toll_outlined,
    IssueCode.expensesToApprove => Icons.account_balance_wallet_outlined,
    IssueCode.reportCardsReady => Icons.workspace_premium_outlined,
    IssueCode.examGradesLow => Icons.edit_outlined,
  };

  static int _int(Object? value) => value is num ? value.round() : 0;

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  /// « 2026-11-01 » ou « 2026-11 » → « novembre ».
  static String _month(Object? value, AppLocalizations l10n) {
    final month = _date(value) ?? _date('$value-01');
    // « novembre 2026 » sans l'année : le mois est toujours récent.
    return month == null
        ? '—'
        : DashLabels.monthYear(month, l10n).split(' ').first;
  }
}

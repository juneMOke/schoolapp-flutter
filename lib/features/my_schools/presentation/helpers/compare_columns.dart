import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_links.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_money.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

enum CompareGroup { students, money, staff, pedagogy, usage }

enum CompareColumn {
  headcount(CompareGroup.students),
  recovery(CompareGroup.money),
  collectedUsd(CompareGroup.money),
  collectedCdf(CompareGroup.money),
  registers(CompareGroup.money),
  expenses(CompareGroup.money),
  staffPresence(CompareGroup.staff),
  payroll(CompareGroup.staff),
  attendance(CompareGroup.pedagogy),
  grades(CompareGroup.pedagogy),
  success(CompareGroup.pedagogy),
  incidents(CompareGroup.pedagogy),
  lastEntry(CompareGroup.usage);

  final CompareGroup group;
  const CompareColumn(this.group);
}

class CompareSort extends Equatable {
  final CompareColumn column;
  final bool ascending;

  const CompareSort({
    this.column = CompareColumn.headcount,
    this.ascending = false,
  });

  /// Un second toucher sur la même colonne renverse l'ordre.
  CompareSort touched(CompareColumn touched) =>
      CompareSort(column: touched, ascending: touched == column && !ascending);

  @override
  List<Object?> get props => [column, ascending];
}

/// Une case : sa valeur, sa précision, la couleur jugée par le serveur, la page
/// où elle mène, et ce qui la classe.
class CompareCell {
  final String value;
  final String? note;
  final FigureLevel? level;
  final String? link;
  final num? rank;

  const CompareCell(this.value, {this.note, this.level, this.link, this.rank});

  static const none = CompareCell('—');
}

/// La grille « Comparer les écoles » : quelles colonnes, et ce que vaut chaque
/// case. Le calcul seul, sans rien dessiner.
class CompareGrid {
  final SchoolsDashboard dashboard;
  final AppLocalizations l10n;

  /// Le jour des chiffres, à l'heure de l'école.
  final DateTime asOf;

  const CompareGrid({
    required this.dashboard,
    required this.l10n,
    required this.asOf,
  });

  /// Une colonne qu'AUCUNE école n'ouvre au compte ne paraît pas.
  List<CompareColumn> columns(CompareGroup? group) => [
    for (final column in CompareColumn.values)
      if ((group == null || column.group == group) &&
          dashboard.schools.any((s) => _isOpen(column, s)))
        column,
  ];

  Set<CompareGroup> get groups => {for (final c in columns(null)) c.group};

  bool _isOpen(CompareColumn column, SchoolFigures s) => switch (column) {
    CompareColumn.headcount => s.students?.count != null,
    CompareColumn.recovery => s.recovery != null,
    CompareColumn.collectedUsd ||
    CompareColumn.collectedCdf => s.collected != null,
    CompareColumn.registers => s.registers != null,
    CompareColumn.expenses => s.expenses != null,
    CompareColumn.staffPresence => s.staff != null,
    CompareColumn.payroll => s.payroll != null,
    CompareColumn.attendance => s.students?.attendancePercent != null,
    CompareColumn.grades || CompareColumn.success => s.results != null,
    CompareColumn.incidents => s.incidents != null,
    CompareColumn.lastEntry => s.usage != null,
  };

  String title(CompareColumn column) => switch (column) {
    CompareColumn.headcount => l10n.msColHeadcount,
    CompareColumn.recovery => l10n.msRecovered,
    CompareColumn.collectedUsd => l10n.msColCollected(r'$'),
    CompareColumn.collectedCdf => l10n.msColCollected('FC'),
    CompareColumn.registers => l10n.msColTills,
    CompareColumn.expenses => l10n.msColExpenses,
    CompareColumn.staffPresence ||
    CompareColumn.attendance => l10n.msColPresence,
    CompareColumn.payroll => _payrollTitle(),
    CompareColumn.grades => l10n.msColGrades,
    CompareColumn.success => l10n.msColSuccess,
    CompareColumn.incidents => l10n.msColIncidents,
    CompareColumn.lastEntry => l10n.msLastEntry,
  };

  String _payrollTitle() {
    for (final school in dashboard.schools) {
      if (school.payroll?.month case final month?) {
        return l10n.msColPayrollOf(l10n.presenceMonthShort('${month.month}'));
      }
    }
    return l10n.msColPayroll;
  }

  static String groupTitle(CompareGroup group, AppLocalizations l10n) =>
      switch (group) {
        CompareGroup.students => l10n.msThemeStudents,
        CompareGroup.money => l10n.msThemeMoney,
        CompareGroup.staff => l10n.msThemeStaff,
        CompareGroup.pedagogy => l10n.msThemePedagogy,
        CompareGroup.usage => l10n.msThemeUsage,
      };

  CompareCell cell(CompareColumn column, SchoolFigures s) =>
      _isOpen(column, s) ? _cell(column, s) : CompareCell.none;

  CompareCell _cell(CompareColumn column, SchoolFigures s) {
    switch (column) {
      case CompareColumn.headcount:
        final students = s.students!;
        return CompareCell(
          formatCount(students.count!),
          note: students.sinceStart == null
              ? null
              : l10n.msSinceStart(SchoolTexts.signed(students.sinceStart!)),
          link: SchoolLinks.students,
          rank: students.count,
        );
      case CompareColumn.recovery:
        final rates = s.recovery!.byCurrency;
        if (rates.isEmpty) return CompareCell.none;
        final due = SchoolMoney.joined(s.outstanding);
        return CompareCell(
          SchoolTexts.rates(s.recovery!),
          note: due == null ? null : l10n.msDue(due),
          level: s.recovery!.level,
          link: SchoolLinks.recovery,
          rank: s.recovery!.lowest,
        );
      case CompareColumn.collectedUsd:
        return _collected(s, 'USD');
      case CompareColumn.collectedCdf:
        return _collected(s, 'CDF');
      case CompareColumn.registers:
        return _register(s.registers!);
      case CompareColumn.expenses:
        // Un montant sans couleur : aucun budget à quoi le comparer.
        return CompareCell(
          SchoolMoney.joined(s.expenses) ?? '0',
          note: l10n.msThisMonth,
          link: SchoolLinks.expenses,
          rank: SchoolMoney.of(s.expenses, 'USD') ?? 0,
        );
      case CompareColumn.staffPresence:
        final staff = s.staff!;
        return _percent(
          staff.presencePercent,
          staff.level,
          SchoolLinks.staff,
          note: staff.count == null ? null : l10n.msStaffCount(staff.count!),
        );
      case CompareColumn.payroll:
        final payroll = s.payroll!;
        return CompareCell(
          payroll.isPaid ? l10n.msPaid : l10n.msUnpaid,
          note: payroll.isPaid ? null : l10n.msUnpaidStaff(payroll.unpaidStaff),
          level: payroll.level,
          link: SchoolLinks.payroll,
          rank: -payroll.unpaidStaff,
        );
      case CompareColumn.attendance:
        return _percent(
          s.students!.attendancePercent,
          s.students!.level,
          SchoolLinks.attendance,
          note: l10n.msThisMonth,
        );
      case CompareColumn.grades:
        return _percent(
          s.results!.gradesPercent,
          s.results!.gradesLevel,
          SchoolLinks.grades,
          note: s.results!.stage,
        );
      case CompareColumn.success:
        return _percent(
          s.results!.successPercent,
          s.results!.successLevel,
          SchoolLinks.grades,
          note: s.results!.lastSealedStage,
        );
      case CompareColumn.incidents:
        final incidents = s.incidents!;
        return CompareCell(
          '${incidents.month}',
          note: l10n.msOpenIncidents(incidents.open),
          level: incidents.level,
          link: SchoolLinks.incidents,
          rank: incidents.month,
        );
      case CompareColumn.lastEntry:
        final usage = s.usage!;
        if (usage.lastEntryAt == null) return CompareCell.none;
        return CompareCell(
          l10n.msDaysAgo(usage.idleSchoolDays),
          note: usage.idleSchoolDays == 0 ? null : l10n.msSchoolDays,
          level: usage.level,
          rank: -usage.idleSchoolDays,
        );
    }
  }

  CompareCell _percent(
    int? value,
    FigureLevel? level,
    String link, {
    String? note,
  }) => value == null
      ? CompareCell.none
      : CompareCell(
          '$value %',
          note: note,
          level: level,
          link: link,
          rank: value,
        );

  CompareCell _collected(SchoolFigures s, String currency) {
    final cents = SchoolMoney.of(s.collected, currency) ?? 0;
    final students = s.students?.count ?? 0;
    return CompareCell(
      SchoolMoney.short(MoneyAmount(currency, cents)),
      note: currency != 'USD'
          ? l10n.msInFrancs
          : students == 0
          ? null
          : l10n.msPerStudent(
              SchoolMoney.full(
                MoneyAmount(currency, (cents / students).round()),
              ),
            ),
      link: SchoolLinks.collected,
      rank: cents,
    );
  }

  CompareCell _register(RegisterFigures register) {
    if (register.isOpen) {
      final since = register.openSince ?? register.lastDay;
      return CompareCell(
        l10n.msTillOpen,
        note: since == null ? null : l10n.msSince(SchoolTexts.shortDate(since)),
        level: register.level,
        link: SchoolLinks.registers,
        rank: -register.open,
      );
    }
    final day = register.lastDay;
    if (day == null) return CompareCell.none;
    return CompareCell(
      l10n.msTillsClosed,
      note: SchoolTexts.isDayBefore(day, asOf)
          ? l10n.msYesterdayEvening
          : l10n.msOn(SchoolTexts.shortDate(day)),
      level: register.level,
      link: SchoolLinks.registers,
      rank: 0,
    );
  }

  /// La ligne « Ensemble » : les totaux du SERVEUR, dont les taux sont
  /// pondérés. Une moyenne des lignes serait fausse.
  String total(CompareColumn column) {
    final totals = dashboard.totals;
    String percent(int? value) => value == null ? '—' : '$value %';
    int? money(String currency, int? Function(MoneyTotals) read) {
      for (final m in totals.money) {
        if (m.currency == currency) return read(m);
      }
      return null;
    }

    String amount(String currency) => SchoolMoney.short(
      MoneyAmount(currency, money(currency, (m) => m.collected) ?? 0),
    );
    return switch (column) {
      CompareColumn.headcount =>
        totals.students == null ? '—' : formatCount(totals.students!),
      CompareColumn.recovery => SchoolTexts.totalRates(totals),
      CompareColumn.collectedUsd => amount('USD'),
      CompareColumn.collectedCdf => amount('CDF'),
      CompareColumn.registers =>
        totals.openRegisters == null
            ? '—'
            : l10n.msOpenCount(totals.openRegisters!),
      CompareColumn.expenses =>
        SchoolMoney.joined([
              for (final m in totals.money)
                if (m.expenses != null) MoneyAmount(m.currency, m.expenses!),
            ]) ??
            '0',
      CompareColumn.staffPresence => percent(totals.staffPresencePercent),
      CompareColumn.payroll => () {
        final unpaid = dashboard.schools
            .where((s) => s.payroll != null && !s.payroll!.isPaid)
            .length;
        return unpaid == 0 ? l10n.msPaid : '${l10n.msUnpaid} · $unpaid';
      }(),
      CompareColumn.attendance => percent(totals.attendancePercent),
      CompareColumn.grades => percent(totals.gradesPercent),
      CompareColumn.success => percent(totals.successPercent),
      CompareColumn.incidents => '${totals.incidentsThisMonth ?? '—'}',
      CompareColumn.lastEntry => '',
    };
  }

  /// Une école sans valeur se range toujours en bas, dans les deux sens.
  List<SchoolFigures> sorted(CompareSort sort) =>
      [...dashboard.schools]..sort((a, b) {
        final ra = cell(sort.column, a).rank;
        final rb = cell(sort.column, b).rank;
        if (ra == null || rb == null) {
          return ra == rb ? a.id.compareTo(b.id) : (ra == null ? 1 : -1);
        }
        final order = sort.ascending ? ra.compareTo(rb) : rb.compareTo(ra);
        return order != 0 ? order : a.id.compareTo(b.id);
      });

  /// « Décembre » : le mois des chiffres, ou celui d'avant.
  static String month(DateTime asOf, AppLocalizations l10n, {int back = 0}) =>
      DashLabels.monthYear(
        DateTime(asOf.year, asOf.month - back),
        l10n,
      ).split(' ').first;
}

import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';

/// La fenêtre demandée au serveur : une période et **son** ancre, dans la
/// forme exacte des paramètres de `/expense-stats/dashboard`.
class ExpenseStatsWindow extends Equatable {
  /// `day`, `week`, `month` ou `year`.
  final String period;

  /// `AAAA-MM-JJ` (`day`), `AAAA-Www` (`week`), `AAAA-MM` (`month`) ;
  /// `null` pour `year`.
  final String? anchor;

  /// Ancre de `year` ; `null` = l'année courante, choisie par le serveur.
  final String? academicYearId;

  const ExpenseStatsWindow._(this.period, {this.anchor, this.academicYearId});

  /// La fenêtre d'une [ExpensePeriod] déjà bornée en [range] (jour, semaine
  /// ou mois : la borne basse suffit à l'ancrer).
  factory ExpenseStatsWindow.of(
    ExpensePeriod period,
    ExpenseDateRange range, {
    String? academicYearId,
  }) => switch (period.granularity) {
    ExpenseGranularity.day => ExpenseStatsWindow._(
      'day',
      anchor: ExpenseDay.format(range.from),
    ),
    ExpenseGranularity.week => ExpenseStatsWindow._(
      'week',
      anchor: isoWeekOf(range.from),
    ),
    ExpenseGranularity.month => ExpenseStatsWindow._(
      'month',
      anchor:
          '${range.from.year.toString().padLeft(4, '0')}-'
          '${range.from.month.toString().padLeft(2, '0')}',
    ),
    ExpenseGranularity.schoolYear => ExpenseStatsWindow._(
      'year',
      academicYearId: academicYearId,
    ),
  };

  /// La semaine ISO 8601 (`AAAA-Www`) qui contient [day] : l'année est celle
  /// du jeudi de la semaine, pas forcément celle du jour.
  static String isoWeekOf(DateTime day) {
    final date = DateTime.utc(day.year, day.month, day.day);
    final thursday = date.add(Duration(days: DateTime.thursday - date.weekday));
    final firstOfYear = DateTime.utc(thursday.year);
    final week = thursday.difference(firstOfYear).inDays ~/ 7 + 1;
    return '${thursday.year.toString().padLeft(4, '0')}-'
        'W${week.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toQueryParameters() => {
    'period': period,
    if (period == 'day') 'date': ?anchor,
    if (period == 'week') 'week': ?anchor,
    if (period == 'month') 'month': ?anchor,
    'academicYearId': ?academicYearId,
  };

  @override
  List<Object?> get props => [period, anchor, academicYearId];
}

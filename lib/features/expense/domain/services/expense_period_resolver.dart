import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';

/// Résout une [ExpensePeriod] en bornes de jours, pour un « aujourd'hui » et
/// une rentrée donnés.
///
/// Toutes les bornes sont **incluses** et contiguës d'une période à la
/// suivante : aucun jour ne tombe entre deux semaines, deux mois ou deux
/// années scolaires — une dépense de juillet appartient toujours à une année.
class ExpensePeriodResolver {
  final DateTime today;
  final SchoolYearAnchor anchor;

  ExpensePeriodResolver({
    required DateTime today,
    this.anchor = SchoolYearAnchor.september,
  }) : today = ExpenseDay.of(today);

  ExpenseDateRange rangeOf(ExpensePeriod period) {
    final offset = period.offset;
    switch (period.granularity) {
      case ExpenseGranularity.day:
        final day = ExpenseDay.addDays(today, offset);
        return ExpenseDateRange(from: day, to: day);
      case ExpenseGranularity.week:
        final from = ExpenseDay.addDays(
          ExpenseDay.startOfIsoWeek(today),
          offset * DateTime.daysPerWeek,
        );
        return ExpenseDateRange(from: from, to: ExpenseDay.addDays(from, 6));
      case ExpenseGranularity.month:
        return ExpenseDateRange(
          from: DateTime(today.year, today.month + offset, 1),
          to: DateTime(today.year, today.month + offset + 1, 0),
        );
      case ExpenseGranularity.schoolYear:
        final startYear = currentSchoolYearStartYear + offset;
        return ExpenseDateRange(
          from: _anchorIn(startYear),
          to: ExpenseDay.addDays(_anchorIn(startYear + 1), -1),
        );
    }
  }

  /// L'année civile de la rentrée qui ouvre l'année scolaire en cours.
  int get currentSchoolYearStartYear =>
      today.isBefore(_anchorIn(today.year)) ? today.year - 1 : today.year;

  DateTime _anchorIn(int year) => DateTime(year, anchor.month, anchor.day);
}

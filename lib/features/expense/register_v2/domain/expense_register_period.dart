import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_school_year.dart';

/// Les fenêtres du Registre v2 (R1), plus [all] : « toutes dates », ouverte
/// seulement par un renvoi du tableau de bord ou de Validations.
enum ExpenseRegisterScope { today, week, month, year, custom, all }

/// La période consultée.
class ExpenseRegisterPeriod extends Equatable {
  final ExpenseRegisterScope scope;

  /// Bornes de [ExpenseRegisterScope.custom], incluses.
  final ExpenseDateRange? range;

  const ExpenseRegisterPeriod(this.scope) : range = null;

  const ExpenseRegisterPeriod.custom(ExpenseDateRange this.range)
    : scope = ExpenseRegisterScope.custom;

  static const initial = ExpenseRegisterPeriod(ExpenseRegisterScope.month);

  /// Les jours couverts ; `null` = toutes dates.
  ExpenseDateRange? rangeOf({
    required DateTime today,
    required DateTime? yearStart,
  }) {
    final day = ExpenseDay.of(today);
    switch (scope) {
      case ExpenseRegisterScope.today:
        return ExpenseDateRange(from: day, to: day);
      case ExpenseRegisterScope.week:
        final monday = ExpenseDay.startOfIsoWeek(day);
        return ExpenseDateRange(
          from: monday,
          to: ExpenseDay.addDays(monday, 6),
        );
      case ExpenseRegisterScope.month:
        return ExpenseDateRange(
          from: DateTime(day.year, day.month),
          to: DateTime(day.year, day.month + 1, 0),
        );
      case ExpenseRegisterScope.year:
        return ExpenseSchoolYear.rangeOf(yearStart, today: day);
      case ExpenseRegisterScope.custom:
        return range;
      case ExpenseRegisterScope.all:
        return null;
    }
  }

  @override
  List<Object?> get props => [scope, range];
}

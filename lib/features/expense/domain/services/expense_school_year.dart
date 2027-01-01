import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';

/// « Cette année » (contrat v2 §1.2) : douze mois depuis le **1er du mois**
/// de rentrée de l'année courante au référentiel — jamais l'ouverture de la
/// caisse, qu'une école peut recréer en cours d'année.
abstract final class ExpenseSchoolYear {
  /// Sans date de rentrée connue, repli sur l'année de septembre qui contient
  /// [today].
  static ExpenseDateRange rangeOf(DateTime? start, {required DateTime today}) {
    final from = start == null
        ? DateTime(
            today.month >= DateTime.september ? today.year : today.year - 1,
            DateTime.september,
          )
        : DateTime(start.year, start.month);
    return ExpenseDateRange(
      from: from,
      to: ExpenseDay.addDays(DateTime(from.year + 1, from.month), -1),
    );
  }
}

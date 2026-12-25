import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';

/// Les jours qu'une barre couvre, lus sur sa clé et sur la suivante.
abstract final class ExpenseBucketRange {
  static bool isMonth(ExpenseOverviewBucket bucket) => bucket.key.length == 7;

  static DateTime start(ExpenseOverviewBucket bucket) => isMonth(bucket)
      ? DateTime.parse('${bucket.key}-01')
      : ExpenseDay.of(DateTime.parse(bucket.key));

  static ExpenseDateRange of(
    List<ExpenseOverviewBucket> series,
    int index, {
    required DateTime last,
  }) {
    final bucket = series[index];
    final from = start(bucket);
    if (isMonth(bucket)) {
      return ExpenseDateRange(
        from: from,
        to: DateTime(from.year, from.month + 1, 0),
      );
    }
    final next = index + 1 < series.length
        ? ExpenseDay.addDays(start(series[index + 1]), -1)
        : last;
    return ExpenseDateRange(from: from, to: next.isBefore(from) ? from : next);
  }
}

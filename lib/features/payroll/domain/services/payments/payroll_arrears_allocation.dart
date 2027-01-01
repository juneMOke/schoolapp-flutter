import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';

/// Un arriéré d'un agent à répartir. [id] : le mois de paie ou l'arriéré créé
/// à la main.
typedef PayrollAllocatable = ({
  String id,
  PayrollItemSource source,
  String month,
  int dueInCents,
  bool prioritized,
});

/// La répartition d'un montant entre les arriérés d'un agent, dans une devise
/// (contrat Paie v2, §3.3).
abstract final class PayrollArrearsAllocation {
  /// Un versement par arriéré touché, dans l'ordre, jamais au-delà du dû.
  static List<({String id, int amountInCents})> split({
    required int amountInCents,
    required PayrollArrearsOrder order,
    required Iterable<PayrollAllocatable> arrears,
  }) {
    var left = amountInCents;
    final result = <({String id, int amountInCents})>[];
    for (final arrear in sorted(arrears, order)) {
      if (left <= 0) break;
      if (arrear.dueInCents <= 0) continue;
      final take = arrear.dueInCents < left ? arrear.dueInCents : left;
      result.add((id: arrear.id, amountInCents: take));
      left -= take;
    }
    return result;
  }

  static List<PayrollAllocatable> sorted(
    Iterable<PayrollAllocatable> arrears,
    PayrollArrearsOrder order,
  ) {
    // Un arriéré créé à la main n'est jamais prioritaire (U12).
    bool first(PayrollAllocatable a) =>
        order == PayrollArrearsOrder.priorityFirst &&
        a.prioritized &&
        a.source == PayrollItemSource.payroll;
    int rank(PayrollAllocatable a) =>
        a.source == PayrollItemSource.payroll ? 0 : 1;
    return arrears.toList()..sort((a, b) {
      if (first(a) != first(b)) return first(a) ? -1 : 1;
      final byMonth = a.month.compareTo(b.month);
      if (byMonth != 0) return byMonth;
      final bySource = rank(a).compareTo(rank(b));
      return bySource != 0 ? bySource : a.id.compareTo(b.id);
    });
  }
}

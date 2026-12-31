import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';

/// Des versements faits sans paiement, réunis en une ligne de la liste :
/// versés, datés, sans numéro ni circuit (contrat Paie v2, §3.5).
class PayrollHistoryGroup extends Equatable {
  final String key;

  /// `YYYY-MM`, le mois de paie.
  final String month;
  final String currency;

  /// `YYYY-MM-DD`, à Kinshasa ; le premier jour d'un envoi groupé.
  final String day;
  final int amountInCents;
  final int staffCount;
  final List<PayrollDisbursement> disbursements;

  const PayrollHistoryGroup({
    required this.key,
    required this.month,
    required this.currency,
    required this.day,
    required this.amountInCents,
    required this.staffCount,
    this.disbursements = const [],
  });

  @override
  List<Object?> get props => [
    key,
    month,
    currency,
    day,
    amountInCents,
    staffCount,
    disbursements,
  ];
}

abstract final class PayrollPaymentHistory {
  /// Par envoi groupé, sinon par jour ; toujours par mois de paie et devise.
  static List<PayrollHistoryGroup> of(Iterable<PayrollDisbursement> all) {
    final groups = <String, List<PayrollDisbursement>>{};
    for (final disbursement in all) {
      if (disbursement.paymentId != null || !disbursement.isLive) continue;
      final batch = disbursement.batchId;
      final head = batch == null
          ? 'day:${dayOf(disbursement.paidAt)}'
          : 'batch:$batch';
      final key = '$head|${disbursement.month}|${disbursement.amount.currency}';
      (groups[key] ??= []).add(disbursement);
    }
    return [for (final entry in groups.entries) _group(entry.key, entry.value)]
      ..sort((a, b) {
        for (final order in [
          a.day.compareTo(b.day),
          a.month.compareTo(b.month),
          a.currency.compareTo(b.currency),
        ]) {
          if (order != 0) return order;
        }
        return a.key.compareTo(b.key);
      });
  }

  static PayrollHistoryGroup _group(
    String key,
    List<PayrollDisbursement> items,
  ) => PayrollHistoryGroup(
    key: key,
    month: items.first.month,
    currency: items.first.amount.currency,
    day: items
        .map((d) => dayOf(d.paidAt))
        .reduce((a, b) => a.compareTo(b) <= 0 ? a : b),
    amountInCents: items.fold(0, (sum, d) => sum + d.amount.amountInCents),
    staffCount: {for (final d in items) d.staffMemberId.toLowerCase()}.length,
    disbursements: items,
  );

  /// Le jour civil de Kinshasa d'un instant ; un instant illisible garde son
  /// début, il ne fait pas tomber la liste.
  static String dayOf(String instant) {
    final at = DateTime.tryParse(instant);
    if (at == null) {
      return instant.length >= 10 ? instant.substring(0, 10) : instant;
    }
    return SchoolTime.wallClock(at).toIso8601String().substring(0, 10);
  }
}

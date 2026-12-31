import 'dart:convert';

import 'package:school_app_flutter/core/crypto/sha256_hex.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';

/// Un élément réduit à ce que l'empreinte compare. [key] : le mois de paie ou
/// l'arriéré créé à la main.
typedef PayrollDigestItem = ({
  String staffMemberId,
  String source,
  String key,
  int dueInCents,
  int amountInCents,
});

/// L'empreinte d'un paiement (contrat Paie v2, §3.6) : on n'approuve que ce
/// qu'on a vu. SHA-256 hexadécimal des éléments triés par agent, origine et
/// clé, un par ligne, sans fin de ligne finale.
abstract final class PayrollPaymentDigest {
  static Future<String> of(PayrollPayment payment) =>
      ofLines(payment.lines, currency: payment.currency);

  static Future<String> ofLines(
    Iterable<PayrollPaymentLine> lines, {
    required String currency,
  }) => digest(currency, [
    for (final line in lines)
      for (final item in line.items)
        (
          staffMemberId: line.staffMemberId,
          source: item.source.wire,
          key: item.key,
          dueInCents: item.dueInCents,
          amountInCents: item.amountInCents,
        ),
  ]);

  static Future<String> digest(
    String currency,
    Iterable<PayrollDigestItem> items,
  ) => sha256Hex(utf8.encode(canonical(currency, items)));

  static String canonical(String currency, Iterable<PayrollDigestItem> items) {
    final rows =
        [
          for (final item in items)
            (
              agent: item.staffMemberId.toLowerCase(),
              source: item.source,
              key: item.key.toLowerCase(),
              due: item.dueInCents,
              amount: item.amountInCents,
            ),
        ]..sort((a, b) {
          final byAgent = a.agent.compareTo(b.agent);
          if (byAgent != 0) return byAgent;
          final bySource = a.source.compareTo(b.source);
          return bySource != 0 ? bySource : a.key.compareTo(b.key);
        });
    return rows
        .map(
          (r) =>
              '${r.agent}|$currency|${r.source}|${r.key}|${r.due}|${r.amount}',
        )
        .join('\n');
  }
}

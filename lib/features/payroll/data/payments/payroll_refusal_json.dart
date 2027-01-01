import 'dart:convert';

import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_fingerprint_json.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';

/// Le `details` d'un refus de paiement (contrat §8), rangé tel quel et relu à
/// la demande. Le contrat n'en nomme que quelques champs : tout le reste est
/// lu s'il est là, jamais exigé.
abstract final class PayrollRefusalJson {
  static String? encode(Map<dynamic, dynamic>? details) =>
      details == null || details.isEmpty ? null : jsonEncode(details);

  static PayrollPaymentRefusalDetails? decode(Object? stored) {
    if (stored is! String) return null;
    try {
      return parse(jsonDecode(stored));
    } catch (_) {
      return null;
    }
  }

  static PayrollPaymentRefusalDetails? parse(Object? raw) {
    if (raw is! Map) return null;
    final lines = _lines(raw['lines']);
    final status = raw.text('status');
    return PayrollPaymentRefusalDetails(
      lines: lines,
      staffMemberIds: {
        for (final line in lines) line.staffMemberId.toLowerCase(),
        for (final id in raw.texts('staffMemberIds')) id.toLowerCase(),
        ?raw.text('staffMemberId')?.toLowerCase(),
      },
      ledger: PayrollFingerprintJson.tryParse(raw['server']),
      field: raw.text('field'),
      status: status == null ? null : PayrollPaymentStatus.fromWire(status),
      limitInCents: raw.integer('limitInCents'),
      cumulatedInCents: raw.integer('unreviewedInCents'),
    );
  }

  /// Un élément par ligne : l'agent, la source, sa clé (mois ou arriéré).
  static List<PayrollServerAmount> _lines(Object? raw) => [
    if (raw is List)
      for (final line in raw)
        if (line is Map)
          if (line.text('staffMemberId') case final String staff)
            _amount(staff, line),
  ];

  static PayrollServerAmount _amount(String staff, Map<dynamic, dynamic> raw) {
    final source = raw.text('source');
    return (
      staffMemberId: staff,
      source: source == null ? null : PayrollItemSource.fromWire(source),
      key: raw.text('key'),
      dueInCents: raw.integer('dueInCents'),
      amountInCents: raw.integer('amountInCents'),
      availableInCents: raw.integer('availableInCents'),
    );
  }
}

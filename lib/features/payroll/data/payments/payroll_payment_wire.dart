import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/outbox_author.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_fingerprint_json.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_fingerprint.dart';

/// Les noms sous lesquels les corps voyagent : `{ <objet>, authorId }`, comme
/// toutes les routes `/sync` de la paie. Arrêtés avec le
/// serveur (B1 à B6).
abstract final class PayrollPaymentWire {
  static const String payment = 'payment';
  static const String gesture = 'gesture';
  static const String disbursement = 'disbursement';
  static const String disbursements = 'disbursements';
  static const String manualArrear = 'manualArrear';
  static const String declarationPart = 'declaration';
  static const String proofsPart = 'proofs';

  /// Les identifiants des preuves, dans l'ordre des fichiers joints.
  static const String proofIds = 'proofIds';
}

/// Une requête de la Paie v2 telle qu'elle est figée en file : son corps, sous
/// son nom, et son auteur.
class PayrollEnvelope {
  final String name;
  final Map<String, dynamic> body;
  final String authorId;

  const PayrollEnvelope({
    required this.name,
    required this.body,
    required this.authorId,
  });

  Map<String, dynamic> toJson() => {name: body, kOutboxAuthorIdKey: authorId};

  static PayrollEnvelope? tryParse(Object? raw, String name) {
    if (raw is! Map) return null;
    final body = raw[name];
    final author = raw.text(kOutboxAuthorIdKey);
    if (body is! Map || author == null) return null;
    return PayrollEnvelope(
      name: name,
      body: body.cast<String, dynamic>(),
      authorId: author,
    );
  }
}

/// La mise en forme des corps envoyés (contrat §4.1, §5).
abstract final class PayrollPaymentBodies {
  static Map<String, dynamic> draft(PayrollPayment payment) => {
    'id': payment.id,
    'kind': payment.kind.wire,
    'month': payment.month,
    'currency': payment.currency,
    'sharePercent': payment.sharePercent,
    'roundingStepInCents': payment.roundingStepInCents,
    'lines': [
      for (final line in payment.lines)
        {
          'staffMemberId': line.staffMemberId,
          'adjusted': line.adjusted,
          'plannedMode': line.plannedMode?.wire,
          'items': [
            for (final item in line.items)
              {
                ...itemKey(item.source, item.key),
                'dueInCents': item.dueInCents,
                'amountInCents': item.amountInCents,
              },
          ],
        },
    ],
    'clientUpdatedAt': payment.clientUpdatedAt,
  };

  /// `source`, et `month` ou `manualArrearId` selon elle.
  static Map<String, dynamic> itemKey(PayrollItemSource source, String key) => {
    'source': source.wire,
    if (source == PayrollItemSource.manual)
      'manualArrearId': key
    else
      'month': key,
  };

  static Map<String, dynamic> gesture({
    required String gestureId,
    required String ownerField,
    required String ownerId,
    required PayrollPaymentGestureKind kind,
    required String clientRecordedAt,
    String? reason,
    String? flagReasonCode,
    String? linesDigest,
    PayrollFingerprint? payrollExpected,
    String? expectedClientUpdatedAt,
  }) => {
    'gestureId': gestureId,
    ownerField: ownerId,
    'kind': kind.wire,
    'reason': reason,
    'flagReasonCode': flagReasonCode,
    'linesDigest': linesDigest,
    'payrollExpected': fingerprint(payrollExpected),
    'clientRecordedAt': clientRecordedAt,
    // Un arriéré créé à la main seulement.
    'expectedClientUpdatedAt': ?expectedClientUpdatedAt,
  };

  static Map<String, dynamic>? fingerprint(PayrollFingerprint? expected) =>
      expected == null ? null : PayrollFingerprintJson.encode(expected);

  /// Un versement à un agent : tout ce qui est commun une fois, puis un
  /// élément par origine. [parts] : le versement et l'origine qu'il éteint.
  static Map<String, dynamic> disbursement({
    required String paymentId,
    required List<PayrollMoneyPart> parts,
  }) {
    final common = parts.first.disbursement;
    return {
      'paymentId': paymentId,
      'staffMemberId': common.staffMemberId,
      'paidAt': common.paidAt,
      'mode': common.mode.wire,
      'operator': common.operator?.wire,
      'payoutPhone': common.payoutPhone,
      'reference': common.reference,
      'bankName': common.bankName,
      'bankAccount': common.bankAccount,
      'signedRegister': common.signedRegister,
      'batchId': common.batchId,
      'items': [
        for (final part in parts)
          {
            'id': part.disbursement.id,
            ...itemKey(part.source, part.key),
            if (part.source != PayrollItemSource.manual)
              'validationGestureId': part.disbursement.validationGestureId,
            'amountInCents': part.disbursement.amount.amountInCents,
          },
      ],
    };
  }
}

/// Un versement et l'origine qu'il éteint.
class PayrollMoneyPart {
  final PayrollItemSource source;

  /// Le mois de paie, ou l'arriéré créé à la main.
  final String key;
  final PayrollDisbursement disbursement;

  const PayrollMoneyPart({
    required this.source,
    required this.key,
    required this.disbursement,
  });

  bool get isManual => source == PayrollItemSource.manual;
}

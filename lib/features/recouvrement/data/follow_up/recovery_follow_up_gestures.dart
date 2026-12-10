import 'package:school_app_flutter/core/offline/outbox_author.dart';

/// Les deux gestes sur une marque (§ 2.1).
enum RecoveryMarkGestureKind {
  mark('MARK'),
  lift('LIFT');

  final String wire;

  const RecoveryMarkGestureKind(this.wire);
}

/// Un geste sur une marque, **figé dans l'outbox** : `recordedAt` est l'heure
/// du poste au moment du geste, celle que le serveur bornera à sa réception.
class RecoveryMarkGesture {
  final String markId;
  final String studentId;
  final String academicYearId;
  final RecoveryMarkGestureKind kind;
  final List<String>? feeCodes;
  final String? rule;
  final int? thresholdInCents;
  final String? thresholdCurrency;

  /// Le motif d'une levée, exigé (1 à 200 caractères).
  final String? reason;
  final String recordedAt;
  final String? authorId;

  const RecoveryMarkGesture({
    required this.markId,
    required this.studentId,
    required this.academicYearId,
    required this.kind,
    this.feeCodes,
    this.rule,
    this.thresholdInCents,
    this.thresholdCurrency,
    this.reason,
    required this.recordedAt,
    this.authorId,
  });

  /// La ligne du lot (`RecoveryMarkBatchRequest.lines[]`) ; l'auteur n'y est
  /// pas : le serveur le lit dans la session.
  Map<String, Object?> toLine() => {
    'markId': markId,
    'studentId': studentId,
    'academicYearId': academicYearId,
    'gesture': kind.wire,
    if (kind == RecoveryMarkGestureKind.mark) ...{
      'feeCodes': feeCodes,
      'rule': rule,
      'thresholdInCents': thresholdInCents,
      'thresholdCurrency': thresholdCurrency,
    },
    if (kind == RecoveryMarkGestureKind.lift) 'reason': reason,
    'recordedAt': recordedAt,
  };

  /// Le payload d'outbox : la ligne, plus l'auteur sous la clé partagée.
  Map<String, Object?> toJson() => {...toLine(), kOutboxAuthorIdKey: authorId};

  static RecoveryMarkGesture? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final kind = switch (raw['gesture']) {
      'MARK' => RecoveryMarkGestureKind.mark,
      'LIFT' => RecoveryMarkGestureKind.lift,
      _ => null,
    };
    final markId = raw['markId'];
    final studentId = raw['studentId'];
    final yearId = raw['academicYearId'];
    final recordedAt = raw['recordedAt'];
    if (kind == null ||
        markId is! String ||
        studentId is! String ||
        yearId is! String ||
        recordedAt is! String) {
      return null;
    }
    return RecoveryMarkGesture(
      markId: markId,
      studentId: studentId,
      academicYearId: yearId,
      kind: kind,
      feeCodes: (raw['feeCodes'] as List?)?.whereType<String>().toList(),
      rule: raw['rule'] as String?,
      thresholdInCents: (raw['thresholdInCents'] as num?)?.toInt(),
      thresholdCurrency: raw['thresholdCurrency'] as String?,
      reason: raw['reason'] as String?,
      recordedAt: recordedAt,
      authorId: raw[kOutboxAuthorIdKey] as String?,
    );
  }
}

/// Les deux gestes sur une promesse (§ 2.2).
enum PaymentPromiseGestureKind {
  set('SET'),
  cancel('CANCEL');

  final String wire;

  const PaymentPromiseGestureKind(this.wire);
}

/// Un geste sur une promesse, figé dans l'outbox.
class PaymentPromiseGesture {
  final String id;
  final String studentId;
  final String academicYearId;
  final PaymentPromiseGestureKind kind;

  /// `yyyy-MM-dd`, exigé sous SET.
  final String? promisedFor;
  final int? amountInCents;
  final String? currency;
  final String? note;

  /// Le motif d'une annulation, facultatif.
  final String? reason;
  final String recordedAt;
  final String? authorId;

  const PaymentPromiseGesture({
    required this.id,
    required this.studentId,
    required this.academicYearId,
    required this.kind,
    this.promisedFor,
    this.amountInCents,
    this.currency,
    this.note,
    this.reason,
    required this.recordedAt,
    this.authorId,
  });

  Map<String, Object?> toLine() => {
    'id': id,
    'studentId': studentId,
    'academicYearId': academicYearId,
    'gesture': kind.wire,
    if (kind == PaymentPromiseGestureKind.set) ...{
      'promisedFor': promisedFor,
      'amountInCents': amountInCents,
      'currency': currency,
      'note': note,
    },
    if (kind == PaymentPromiseGestureKind.cancel) 'reason': reason,
    'recordedAt': recordedAt,
  };

  Map<String, Object?> toJson() => {...toLine(), kOutboxAuthorIdKey: authorId};

  static PaymentPromiseGesture? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final kind = switch (raw['gesture']) {
      'SET' => PaymentPromiseGestureKind.set,
      'CANCEL' => PaymentPromiseGestureKind.cancel,
      _ => null,
    };
    final id = raw['id'];
    final studentId = raw['studentId'];
    final yearId = raw['academicYearId'];
    final recordedAt = raw['recordedAt'];
    if (kind == null ||
        id is! String ||
        studentId is! String ||
        yearId is! String ||
        recordedAt is! String) {
      return null;
    }
    return PaymentPromiseGesture(
      id: id,
      studentId: studentId,
      academicYearId: yearId,
      kind: kind,
      promisedFor: raw['promisedFor'] as String?,
      amountInCents: (raw['amountInCents'] as num?)?.toInt(),
      currency: raw['currency'] as String?,
      note: raw['note'] as String?,
      reason: raw['reason'] as String?,
      recordedAt: recordedAt,
      authorId: raw[kOutboxAuthorIdKey] as String?,
    );
  }
}

import 'package:school_app_flutter/core/offline/keyset_page.dart';

/// L'issue d'un geste du lot (`results[]`).
enum FollowUpGestureStatus { applied, superseded, rejected }

/// Le résultat d'un geste de suivi : marque ou promesse.
class FollowUpGestureResult {
  final String id;
  final FollowUpGestureStatus status;

  /// Sous REJECTED : le code de refus.
  final String? code;

  /// Marque : l'état après le geste ; `null` sous REJECTED.
  final String? state;

  /// Promesse : annulée après le geste (par lui, un autre poste ou le
  /// serveur) ; `null` sous REJECTED.
  final bool? cancelled;

  const FollowUpGestureResult({
    required this.id,
    required this.status,
    this.code,
    this.state,
    this.cancelled,
  });

  /// Le premier résultat d'une réponse de lot, sous la clé d'id [idKey]
  /// (`markId` ou `id`). Le poste envoie un geste par lot.
  static FollowUpGestureResult parseFirst(Object? body, String idKey) {
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Réponse de lot illisible');
    }
    final results = body['results'];
    if (results is! List || results.isEmpty) {
      throw const FormatException('Réponse de lot sans résultat');
    }
    final r = results.first;
    if (r is! Map<String, dynamic>) {
      throw const FormatException('Résultat illisible');
    }
    final status = switch (r['status']) {
      'APPLIED' => FollowUpGestureStatus.applied,
      'SUPERSEDED' => FollowUpGestureStatus.superseded,
      'REJECTED' => FollowUpGestureStatus.rejected,
      _ => throw FormatException('Statut inconnu : ${r['status']}'),
    };
    return FollowUpGestureResult(
      id: r[idKey] as String? ?? '',
      status: status,
      code: r['code'] as String?,
      state: r['state'] as String?,
      cancelled: r['cancelled'] as bool?,
    );
  }
}

/// Une ligne du flux `finance.recovery-marks` (`RecoveryMarkDelta`).
class RecoveryMarkDeltaDto {
  final Map<String, dynamic> raw;

  const RecoveryMarkDeltaDto(this.raw);

  String get id => raw['id'] as String;

  static RecoveryMarkDeltaDto? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    if (raw['id'] is! String ||
        raw['studentId'] is! String ||
        raw['academicYearId'] is! String ||
        raw['recordedAt'] is! String) {
      return null;
    }
    return RecoveryMarkDeltaDto(raw);
  }
}

/// Une ligne du flux `finance.payment-promises` (`PaymentPromiseDelta`).
class PaymentPromiseDeltaDto {
  final Map<String, dynamic> raw;

  const PaymentPromiseDeltaDto(this.raw);

  String get id => raw['id'] as String;

  static PaymentPromiseDeltaDto? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    if (raw['id'] is! String ||
        raw['studentId'] is! String ||
        raw['academicYearId'] is! String ||
        raw['recordedAt'] is! String) {
      return null;
    }
    return PaymentPromiseDeltaDto(raw);
  }
}

class RecoveryMarkPageDto extends ParsedKeysetPage<RecoveryMarkDeltaDto> {
  RecoveryMarkPageDto._(ParsedKeysetPage<RecoveryMarkDeltaDto> p)
    : super(items: p.items, page: p.page, skipped: p.skipped);

  factory RecoveryMarkPageDto.fromJson(Map<String, dynamic> json) =>
      RecoveryMarkPageDto._(
        ParsedKeysetPage.fromJson(json, RecoveryMarkDeltaDto.tryParse),
      );
}

class PaymentPromisePageDto extends ParsedKeysetPage<PaymentPromiseDeltaDto> {
  PaymentPromisePageDto._(ParsedKeysetPage<PaymentPromiseDeltaDto> p)
    : super(items: p.items, page: p.page, skipped: p.skipped);

  factory PaymentPromisePageDto.fromJson(Map<String, dynamic> json) =>
      PaymentPromisePageDto._(
        ParsedKeysetPage.fromJson(json, PaymentPromiseDeltaDto.tryParse),
      );
}

import 'dart:convert';

import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/author_ref_dto.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';

/// Une ligne d'un paiement descendu, éléments compris.
typedef PayrollPaymentLineRow = ({
  String staffMemberId,
  bool adjusted,
  String? plannedMode,
  List<PayrollPaymentItemRow> items,
});

typedef PayrollPaymentItemRow = ({
  String source,
  String key,
  int dueInCents,
  int amountInCents,
  int paidInCents,
  int? remainingInCents,
});

typedef PayrollGestureRow = ({
  String? id,
  String kind,
  String at,
  AuthorRefDto? by,
  String? reason,
});

typedef PayrollProofRow = ({
  String id,
  String? fileName,
  String contentType,
  int sizeBytes,
  String? addedAt,
});

/// `PayrollPaymentDelta` (contrat §4.2), du flux ou d'un accusé. Les valeurs
/// d'énumération restent celles du fil : une valeur nouvelle se range telle
/// quelle, et se lira juste une fois l'application à jour.
class PayrollPaymentDelta {
  final Map<dynamic, dynamic> raw;
  final String id;
  final String? deletedAt;

  /// Vide sur une pierre tombale.
  final List<PayrollPaymentLineRow> lines;
  final List<PayrollGestureRow> gestures;

  /// `null` : le champ manque, les preuves connues restent.
  final List<PayrollProofRow>? proofs;

  const PayrollPaymentDelta._({
    required this.raw,
    required this.id,
    required this.deletedAt,
    required this.lines,
    required this.gestures,
    required this.proofs,
  });

  String get status => raw.text('status') ?? '';
  int? get version => raw.integer('version');
  String? get serverUpdatedAt => raw.instant('serverUpdatedAt');
  String? get clientUpdatedAt => raw.instant('clientUpdatedAt');

  /// Une pierre tombale peut ne porter que son identifiant.
  bool get hasContent => raw.text('kind') != null && raw['lines'] is List;

  /// `null` si le paiement est illisible. Une seule ligne illisible l'écarte
  /// en entier : un paiement amputé réserverait moins que la vérité, et le même
  /// salaire pourrait sortir deux fois.
  static PayrollPaymentDelta? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    if (id == null) return null;
    final deletedAt = raw.instant('deletedAt');
    final rawLines = raw['lines'];
    final lines = <PayrollPaymentLineRow>[];
    final complete =
        raw.text('kind') != null &&
        raw.text('currency') != null &&
        raw.text('status') != null &&
        rawLines is List;
    if (complete) {
      for (final item in rawLines) {
        final line = _line(item);
        if (line == null) return null;
        lines.add(line);
      }
    } else if (deletedAt == null) {
      return null;
    }
    return PayrollPaymentDelta._(
      raw: raw,
      id: id,
      deletedAt: deletedAt,
      lines: lines,
      gestures: gesturesOf(raw['gestures']),
      proofs: proofsOf(raw['proofs']),
    );
  }

  /// La même valeur relue de la base (`server_payload`).
  static PayrollPaymentDelta? decode(Object? stored) {
    if (stored is! String) return null;
    try {
      return tryParse(jsonDecode(stored));
    } catch (_) {
      return null;
    }
  }

  static PayrollPaymentLineRow? _line(Object? raw) {
    if (raw is! Map) return null;
    final staff = raw.text('staffMemberId');
    final items = raw['items'];
    if (staff == null || items is! List) return null;
    final rows = <PayrollPaymentItemRow>[];
    for (final item in items) {
      final row = _item(item);
      if (row == null) return null;
      rows.add(row);
    }
    return (
      staffMemberId: staff,
      adjusted: raw.flag('adjusted') ?? false,
      plannedMode: raw.text('plannedMode'),
      items: rows,
    );
  }

  static PayrollPaymentItemRow? _item(Object? raw) {
    if (raw is! Map) return null;
    final source = raw.text('source');
    final key = source == PayrollItemSource.manual.wire
        ? raw.text('manualArrearId')
        : raw.yearMonth('month') ?? raw.text('manualArrearId');
    final due = raw.integer('dueInCents');
    final amount = raw.integer('amountInCents');
    if (source == null || key == null || due == null || amount == null) {
      return null;
    }
    return (
      source: source,
      key: key,
      dueInCents: due,
      amountInCents: amount,
      paidInCents: raw.integer('paidInCents') ?? 0,
      remainingInCents: raw.integer('remainingInCents'),
    );
  }

  /// Le fil des gestes. Un geste sans identifiant se lit quand même : il se
  /// range sous une clé tirée de son type et de son heure.
  static List<PayrollGestureRow> gesturesOf(Object? raw) => [
    if (raw is List)
      for (final item in raw)
        if (item is Map)
          if ((item.text('kind'), item.instant('at')) case (
            final String kind,
            final String at,
          ))
            (
              id: item.text('id'),
              kind: kind,
              at: at,
              by: AuthorRefDto.tryParse(item['by']),
              reason: item.text('reason'),
            ),
  ];

  static List<PayrollProofRow>? proofsOf(Object? raw) => raw is! List
      ? null
      : [
          for (final item in raw)
            if (item is Map)
              if (item.text('id') case final String id)
                (
                  id: id,
                  fileName: item.text('fileName'),
                  contentType: item.text('mimeType') ?? '',
                  sizeBytes: item.integer('sizeBytes') ?? 0,
                  addedAt: item.instant('uploadedAt'),
                ),
        ];

  /// Un objet du fil rangé en JSON (`flag`, `declaration`).
  static String? jsonOf(Object? raw) => raw is Map ? jsonEncode(raw) : null;
}

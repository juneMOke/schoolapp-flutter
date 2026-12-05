import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';
import 'package:school_app_flutter/features/finance/data/models/stats_context_model.dart';

typedef FeesJson = Map<String, dynamic>;

/// La lecture du fil de `/finance-stats/fees/*` vers les entités.
///
/// Un champ obligatoire absent ou mal typé **lève** (`FormatException` /
/// `TypeError`) : le dépôt le rend en échec plutôt qu'en un tableau à zéro,
/// qui ferait croire que rien n'a été perçu. Les champs facultatifs, eux,
/// retombent sur leur absence.
abstract final class FeesDashboardWire {
  static FeesDashboard dashboard(Object? raw) {
    final json = _map(raw);
    return FeesDashboard(
      context: StatsContextModel.fromJson(_map(json['context'])).toEntity(),
      zone: _text(json['zone']) ?? '',
      granularity: _text(json['granularity'])?.toLowerCase() ?? '',
      receiptCount: _intOr(json['receiptCount'], 0),
      currencies: [for (final item in _list(json['currencies'])) _block(item)],
    );
  }

  static FeesPaymentsPage paymentsPage(Object? raw) {
    final json = _map(raw);
    return FeesPaymentsPage(
      items: [for (final item in _list(json['content'])) _payment(item)],
      page: _int(json['page']),
      size: _int(json['size']),
      totalElements: _int(json['totalElements']),
      totalPages: _int(json['totalPages']),
      withoutReceiptNumber: _intOr(json['withoutReceiptNumber'], 0),
      totals: [
        for (final item in _list(json['totals']))
          FeesCurrencyTotal(
            currency: _currency(_map(item)['currency']),
            amount: _int(_map(item)['amount']),
            lines: _intOr(_map(item)['lines'], 0),
          ),
      ],
    );
  }

  static FeesCurrencyBlock _block(Object? raw) {
    final json = _map(raw);
    final best = json['bestBucket'];
    return FeesCurrencyBlock(
      currency: _currency(json['currency']),
      total: _int(json['total']),
      receiptCount: _int(json['receiptCount']),
      averageTicket: _intOr(json['averageTicket'], 0),
      trend: json['trend'] == null ? FeesTrend.none : _trend(json['trend']),
      series: [
        for (final item in _list(json['series']))
          FeesBucket(
            key: _text(_map(item)['key']) ?? '',
            total: _int(_map(item)['total']),
            current: _map(item)['current'] == true,
          ),
      ],
      bestBucket: best == null
          ? null
          : FeesBestBucket(
              key: _text(_map(best)['key']) ?? '',
              total: _int(_map(best)['total']),
              sharePercent: _intOr(_map(best)['sharePercent'], 0),
            ),
      byFeeCode: [
        for (final item in _list(json['byFeeCode']))
          FeesFeeCodeShare(
            code: _text(_map(item)['code']),
            label: _text(_map(item)['label']),
            amount: _int(_map(item)['amount']),
            sharePercent: _intOr(_map(item)['sharePercent'], 0),
          ),
      ],
    );
  }

  static FeesTrend _trend(Object? raw) {
    final json = _map(raw);
    return FeesTrend(
      percent: (json['percent'] as num?)?.round(),
      unavailableReason: FeesTrendUnavailableReason.fromWire(
        json['unavailableReason'],
      ),
      current: _span(json['current']),
      previous: _span(json['previous']),
    );
  }

  static FeesTrendSpan? _span(Object? raw) {
    if (raw == null) return null;
    final json = _map(raw);
    return FeesTrendSpan(
      from: _day(json['from']),
      to: _day(json['to']),
      total: _intOr(json['total'], 0),
    );
  }

  static FeesPayment _payment(Object? raw) {
    final json = _map(raw);
    return FeesPayment(
      paymentId: _text(json['paymentId']) ?? '',
      tenderId: _text(json['tenderId']) ?? '',
      paidAt: DateTime.parse(json['paidAt'] as String),
      receiptNumber: _text(json['receiptNumber']),
      studentId: _text(json['studentId']),
      studentName: _text(json['studentName']),
      firstName: _text(json['firstName']),
      lastName: _text(json['lastName']),
      surname: _text(json['surname']),
      classroomId: _text(json['classroomId']),
      classroom: _text(json['classroom']),
      collectedBy: _text(json['collectedBy']),
      amount: _int(json['amount']),
      currency: _currency(json['currency']),
      feeCodes: [
        for (final item in _list(json['feeCodes']))
          FeesPaymentFeeCode(
            code: _text(_map(item)['code']),
            label: _text(_map(item)['label']),
            amount: _int(_map(item)['amount']),
            statusAfter: FeesFeeCodeStatus.fromWire(_map(item)['statusAfter']),
          ),
      ],
    );
  }

  static FeesJson _map(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return raw.cast<String, dynamic>();
    throw const FormatException('Frais scolaires : objet attendu.');
  }

  static List<Object?> _list(Object? raw) =>
      raw is List ? raw.cast<Object?>() : const [];

  static int _int(Object? raw) {
    if (raw is num) return raw.toInt();
    throw const FormatException('Frais scolaires : entier attendu.');
  }

  static int _intOr(Object? raw, int fallback) =>
      raw is num ? raw.toInt() : fallback;

  static String? _text(Object? raw) {
    if (raw is! String) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String _currency(Object? raw) {
    final code = _text(raw)?.toUpperCase();
    if (code == null) {
      throw const FormatException('Frais scolaires : devise attendue.');
    }
    return code;
  }

  /// `AAAA-MM-JJ` lu comme une date civile locale, sans glissement de fuseau.
  static DateTime _day(Object? raw) {
    final parsed = DateTime.parse(raw as String);
    return DateTime(parsed.year, parsed.month, parsed.day);
  }
}

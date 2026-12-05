import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';
import 'package:school_app_flutter/features/finance/data/models/stats_context_model.dart';

typedef _Json = Map<String, dynamic>;

/// La lecture du fil de `/expense-stats/dashboard` vers les entités.
///
/// Un champ obligatoire absent ou mal typé **lève** (`FormatException` /
/// `TypeError`) : le dépôt le rend en échec plutôt qu'en un tableau à zéro,
/// qui ferait croire que rien n'a été dépensé. Les champs facultatifs
/// retombent sur leur absence.
abstract final class ExpenseStatsWire {
  static ExpenseStatsDashboard dashboard(Object? raw) {
    final json = _map(raw);
    final backlog = _map(json['backlog']);
    final visa = json['visa'] == null
        ? const <String, dynamic>{}
        : _map(json['visa']);
    final oldest = backlog['oldest'];
    return ExpenseStatsDashboard(
      context: StatsContextModel.fromJson(_map(json['context'])).toEntity(),
      academicYearId: _text(json['academicYearId']),
      today: _day(json['today']),
      granularity: _text(json['granularity'])?.toLowerCase() ?? '',
      currencies: [for (final item in _list(json['currencies'])) _block(item)],
      backlog: [
        for (final item in _list(backlog['currencies']))
          ExpenseStatsBacklogLine(
            currency: _currency(_map(item)['currency']),
            tally: _tallyOf(_map(item)),
          ),
      ],
      oldestApproved: oldest == null ? null : _oldest(oldest),
      toVisa: _intOr(visa['toVisa'], 0),
      flagged: _intOr(visa['flagged'], 0),
    );
  }

  static ExpenseStatsCurrencyBlock _block(Object? raw) {
    final json = _map(raw);
    final misc = json['miscShare'] == null
        ? const <String, dynamic>{}
        : _map(json['miscShare']);
    return ExpenseStatsCurrencyBlock(
      currency: _currency(json['currency']),
      disbursed: _tally(json['disbursed']),
      committed: _tally(json['committed']),
      total: _tally(json['total']),
      pending: _optionalTally(json['pending']),
      staffAdvances: _optionalTally(json['ofWhichStaffAdvances']),
      transfers: _optionalTally(json['transfers']),
      averageAmount: _intOr(json['averageAmount'], 0),
      trend: json['trend'] == null
          ? ExpenseStatsTrend.none
          : _trend(json['trend']),
      series: [
        for (final item in _list(json['series']))
          ExpenseStatsBucket(
            key: _text(_map(item)['key']) ?? '',
            disbursed: _intOr(_map(item)['disbursed'], 0),
            committed: _intOr(_map(item)['committed'], 0),
            current: _map(item)['current'] == true,
          ),
      ],
      byType: [
        for (final item in _list(json['byType']))
          ExpenseStatsTypeShare(
            typeId: _text(_map(item)['typeId']) ?? '',
            code: _text(_map(item)['code']),
            label: _text(_map(item)['label']),
            tally: _tallyOf(_map(item)),
            sharePercent: _intOr(_map(item)['sharePercent'], 0),
            rank: _intOr(_map(item)['rank'], 0),
          ),
      ],
      misc: ExpenseStatsTally(
        amount: _intOr(misc['amount'], 0),
        count: _intOr(misc['count'], 0),
      ),
      miscSharePercent: _intOr(misc['sharePercent'], 0),
    );
  }

  static ExpenseStatsTrend _trend(Object? raw) {
    final json = _map(raw);
    return ExpenseStatsTrend(
      percent: (json['percent'] as num?)?.round(),
      gap: ExpenseStatsTrendGap.fromWire(json['unavailableReason']),
      current: _span(json['current']),
      previous: _span(json['previous']),
    );
  }

  static ExpenseStatsSpan? _span(Object? raw) {
    if (raw == null) return null;
    final json = _map(raw);
    return ExpenseStatsSpan(
      from: _day(json['from']),
      to: _day(json['to']),
      amount: _intOr(json['amount'], 0),
    );
  }

  static ExpenseStatsOldestApproved _oldest(Object? raw) {
    final json = _map(raw);
    return ExpenseStatsOldestApproved(
      expenseId: _text(json['expenseId']) ?? '',
      expenseNumber: _text(json['expenseNumber']),
      expenseDate: _day(json['expenseDate']),
      amount: _int(json['amount']),
      currency: _currency(json['currency']),
    );
  }

  /// Un agrégat obligatoire : son montant ne retombe jamais sur zéro.
  static ExpenseStatsTally _tally(Object? raw) => _tallyOf(_map(raw));

  static ExpenseStatsTally _tallyOf(_Json json) => ExpenseStatsTally(
    amount: _int(json['amount']),
    count: _intOr(json['count'], 0),
  );

  static ExpenseStatsTally _optionalTally(Object? raw) =>
      raw == null ? ExpenseStatsTally.zero : _tally(raw);

  static _Json _map(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return raw.cast<String, dynamic>();
    throw const FormatException(
      'Tableau de bord des dépenses : objet attendu.',
    );
  }

  static List<Object?> _list(Object? raw) =>
      raw is List ? raw.cast<Object?>() : const [];

  static int _int(Object? raw) {
    if (raw is num) return raw.toInt();
    throw const FormatException(
      'Tableau de bord des dépenses : entier attendu.',
    );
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
      throw const FormatException(
        'Tableau de bord des dépenses : devise attendue.',
      );
    }
    return code;
  }

  /// `AAAA-MM-JJ` lu comme une date civile locale, sans glissement de fuseau.
  static DateTime _day(Object? raw) {
    if (raw is! String) {
      throw const FormatException(
        'Tableau de bord des dépenses : date attendue.',
      );
    }
    final parsed = DateTime.parse(raw);
    return DateTime(parsed.year, parsed.month, parsed.day);
  }
}

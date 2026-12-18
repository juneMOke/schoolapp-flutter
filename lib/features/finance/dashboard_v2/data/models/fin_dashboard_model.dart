import 'package:json_annotation/json_annotation.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/models/fin_dashboard_parts_model.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/models/fin_journal_models.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dashboard.dart';
import 'package:school_app_flutter/features/finance/data/models/money_model.dart';

part 'fin_dashboard_model.g.dart';

/// `GET /finance-stats/fees/v2/dashboard` (contrat Finances v2 §3.2).
@JsonSerializable(createToJson: false)
class FinDashboardModel {
  final FinDashContextModel context;
  final List<FinTillModel> tills;
  final FinMobileMoneyModel? mobileMoney;
  final FinEquivalentModel? equivalent;
  final FinComparisonModel? comparison;
  final FinToProcessModel? toProcess;
  final FinRhythmModel? rhythm;
  final List<FinByFeeItemModel>? byFeeItem;
  final List<FinFeesSettledModel>? feesSettled;
  final FinHighlightsModel? highlights;
  final List<FinJournalLineModel>? latest;
  final int? journalCount;
  final DateTime? generatedAt;

  const FinDashboardModel({
    required this.context,
    required this.tills,
    this.mobileMoney,
    this.equivalent,
    this.comparison,
    this.toProcess,
    this.rhythm,
    this.byFeeItem,
    this.feesSettled,
    this.highlights,
    this.latest,
    this.journalCount,
    this.generatedAt,
  });

  factory FinDashboardModel.fromJson(Map<String, dynamic> json) =>
      _$FinDashboardModelFromJson(json);

  /// Les devises des caisses, dollars d'abord (R1) : toujours présentes, à
  /// zéro si le serveur n'en a rien rendu.
  static const List<String> tillCurrencies = ['USD', 'CDF'];

  FinDashboard toEntity() {
    final served = {for (final t in tills) t.currency.toUpperCase(): t};
    return FinDashboard(
      schoolYear: context.schoolYear,
      period: FinDashPeriod.fromApi(context.period) ?? FinDashPeriod.schoolYear,
      periodStart: _day(context.periodStart),
      periodEnd: _day(context.periodEnd),
      generatedAt: generatedAt ?? context.generatedAt,
      tills: [
        for (final c in tillCurrencies)
          served[c]?.toEntity() ??
              FinTill(amount: Money(0, c), receiptCount: 0),
        for (final e in served.entries)
          if (!tillCurrencies.contains(e.key)) e.value.toEntity(),
      ],
      mobileMoney:
          mobileMoney?.toEntity() ??
          const FinMobileMoney(count: 0, amounts: []),
      equivalent: equivalent?.toEntity(),
      comparison: comparison?.toEntity(),
      toProcess: toProcess?.toEntity() ?? const FinToProcess(),
      step: rhythm?.step == 'WEEK' ? FinRhythmStep.week : FinRhythmStep.day,
      rhythm: [for (final s in rhythm?.series ?? const []) s.toEntity()],
      byFeeItem: {
        for (final b in byFeeItem ?? const <FinByFeeItemModel>[])
          b.currency.toUpperCase(): [
            for (final i in b.items) i.toEntity(b.currency.toUpperCase()),
          ],
      },
      feesSettled: [
        for (final f in feesSettled ?? const <FinFeesSettledModel>[])
          f.toEntity(),
      ],
      highlights: highlights?.toEntity() ?? const FinHighlights(),
      latest: [for (final l in latest ?? const []) l.toEntity()],
      journalCount: journalCount,
    );
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
}

/// Le contexte commun des statistiques (`StatsContextDto`).
@JsonSerializable(createToJson: false)
class FinDashContextModel {
  final String schoolYear;
  final String period;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime generatedAt;

  const FinDashContextModel({
    required this.schoolYear,
    required this.period,
    required this.periodStart,
    required this.periodEnd,
    required this.generatedAt,
  });

  factory FinDashContextModel.fromJson(Map<String, dynamic> json) =>
      _$FinDashContextModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class FinTillModel {
  final String currency;
  final int amountInCents;
  final int receiptCount;
  final FinTrendModel? trend;

  const FinTillModel({
    required this.currency,
    required this.amountInCents,
    required this.receiptCount,
    this.trend,
  });

  factory FinTillModel.fromJson(Map<String, dynamic> json) =>
      _$FinTillModelFromJson(json);

  FinTill toEntity() => FinTill(
    amount: Money.parse(amountInCents, currency.trim().toUpperCase()),
    receiptCount: receiptCount,
    trend: trend?.toEntity() ?? FinTrend.none,
  );
}

@JsonSerializable(createToJson: false)
class FinTrendModel {
  final num? percent;
  final int? previousAmountInCents;

  const FinTrendModel({this.percent, this.previousAmountInCents});

  factory FinTrendModel.fromJson(Map<String, dynamic> json) =>
      _$FinTrendModelFromJson(json);

  FinTrend toEntity() => FinTrend(
    percent: percent?.round(),
    previousInCents: previousAmountInCents,
  );
}

@JsonSerializable(createToJson: false)
class FinMobileMoneyModel {
  final int count;
  final List<MoneyModel> amounts;

  const FinMobileMoneyModel({required this.count, required this.amounts});

  factory FinMobileMoneyModel.fromJson(Map<String, dynamic> json) =>
      _$FinMobileMoneyModelFromJson(json);

  FinMobileMoney toEntity() => FinMobileMoney(
    count: count,
    amounts: [for (final m in amounts) m.toEntity()],
  );
}

@JsonSerializable(createToJson: false)
class FinEquivalentModel {
  final int amountInCents;
  final String currency;
  final num? rate;
  final DateTime? rateEffectiveFrom;

  const FinEquivalentModel({
    required this.amountInCents,
    required this.currency,
    this.rate,
    this.rateEffectiveFrom,
  });

  factory FinEquivalentModel.fromJson(Map<String, dynamic> json) =>
      _$FinEquivalentModelFromJson(json);

  FinEquivalent toEntity() => FinEquivalent(
    amount: Money.parse(amountInCents, currency.trim().toUpperCase()),
    rate: rate,
    rateEffectiveFrom: rateEffectiveFrom,
  );
}

@JsonSerializable(createToJson: false)
class FinComparisonModel {
  final String? label;
  final DateTime from;
  final DateTime to;

  const FinComparisonModel({this.label, required this.from, required this.to});

  factory FinComparisonModel.fromJson(Map<String, dynamic> json) =>
      _$FinComparisonModelFromJson(json);

  FinComparison toEntity() => FinComparison(
    kind: FinComparisonKind.fromWire(label),
    from: DateTime(from.year, from.month, from.day),
    to: DateTime(to.year, to.month, to.day),
  );
}

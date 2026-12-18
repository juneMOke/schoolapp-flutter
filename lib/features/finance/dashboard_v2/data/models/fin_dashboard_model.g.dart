// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fin_dashboard_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FinDashboardModel _$FinDashboardModelFromJson(
  Map<String, dynamic> json,
) => FinDashboardModel(
  context: FinDashContextModel.fromJson(
    json['context'] as Map<String, dynamic>,
  ),
  tills: (json['tills'] as List<dynamic>)
      .map((e) => FinTillModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  mobileMoney: json['mobileMoney'] == null
      ? null
      : FinMobileMoneyModel.fromJson(
          json['mobileMoney'] as Map<String, dynamic>,
        ),
  equivalent: json['equivalent'] == null
      ? null
      : FinEquivalentModel.fromJson(json['equivalent'] as Map<String, dynamic>),
  comparison: json['comparison'] == null
      ? null
      : FinComparisonModel.fromJson(json['comparison'] as Map<String, dynamic>),
  toProcess: json['toProcess'] == null
      ? null
      : FinToProcessModel.fromJson(json['toProcess'] as Map<String, dynamic>),
  rhythm: json['rhythm'] == null
      ? null
      : FinRhythmModel.fromJson(json['rhythm'] as Map<String, dynamic>),
  byFeeItem: (json['byFeeItem'] as List<dynamic>?)
      ?.map((e) => FinByFeeItemModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  feesSettled: (json['feesSettled'] as List<dynamic>?)
      ?.map((e) => FinFeesSettledModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  highlights: json['highlights'] == null
      ? null
      : FinHighlightsModel.fromJson(json['highlights'] as Map<String, dynamic>),
  latest: (json['latest'] as List<dynamic>?)
      ?.map((e) => FinJournalLineModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  journalCount: (json['journalCount'] as num?)?.toInt(),
  generatedAt: json['generatedAt'] == null
      ? null
      : DateTime.parse(json['generatedAt'] as String),
);

FinDashContextModel _$FinDashContextModelFromJson(Map<String, dynamic> json) =>
    FinDashContextModel(
      schoolYear: json['schoolYear'] as String,
      period: json['period'] as String,
      periodStart: DateTime.parse(json['periodStart'] as String),
      periodEnd: DateTime.parse(json['periodEnd'] as String),
      generatedAt: DateTime.parse(json['generatedAt'] as String),
    );

FinTillModel _$FinTillModelFromJson(Map<String, dynamic> json) => FinTillModel(
  currency: json['currency'] as String,
  amountInCents: (json['amountInCents'] as num).toInt(),
  receiptCount: (json['receiptCount'] as num).toInt(),
  trend: json['trend'] == null
      ? null
      : FinTrendModel.fromJson(json['trend'] as Map<String, dynamic>),
);

FinTrendModel _$FinTrendModelFromJson(Map<String, dynamic> json) =>
    FinTrendModel(
      percent: json['percent'] as num?,
      previousAmountInCents: (json['previousAmountInCents'] as num?)?.toInt(),
    );

FinMobileMoneyModel _$FinMobileMoneyModelFromJson(Map<String, dynamic> json) =>
    FinMobileMoneyModel(
      count: (json['count'] as num).toInt(),
      amounts: (json['amounts'] as List<dynamic>)
          .map((e) => MoneyModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

FinEquivalentModel _$FinEquivalentModelFromJson(Map<String, dynamic> json) =>
    FinEquivalentModel(
      amountInCents: (json['amountInCents'] as num).toInt(),
      currency: json['currency'] as String,
      rate: json['rate'] as num?,
      rateEffectiveFrom: json['rateEffectiveFrom'] == null
          ? null
          : DateTime.parse(json['rateEffectiveFrom'] as String),
    );

FinComparisonModel _$FinComparisonModelFromJson(Map<String, dynamic> json) =>
    FinComparisonModel(
      label: json['label'] as String?,
      from: DateTime.parse(json['from'] as String),
      to: DateTime.parse(json['to'] as String),
    );

import 'package:json_annotation/json_annotation.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/data/models/money_model.dart';

part 'fin_dashboard_parts_model.g.dart';

/// « À traiter » (§3.2 `toProcess`).
@JsonSerializable(createToJson: false)
class FinToProcessModel {
  final FinCountModel? cancelledWithoutReason;
  final FinCountModel? cancelledInPeriod;
  final FinCountModel? lateCancellations;
  final FinCountModel? refundsDue;

  const FinToProcessModel({
    this.cancelledWithoutReason,
    this.cancelledInPeriod,
    this.lateCancellations,
    this.refundsDue,
  });

  factory FinToProcessModel.fromJson(Map<String, dynamic> json) =>
      _$FinToProcessModelFromJson(json);

  FinToProcess toEntity() => FinToProcess(
    withoutReasonCount: cancelledWithoutReason?.count ?? 0,
    withoutReasonAuthors: [
      for (final a in cancelledWithoutReason?.authors ?? const <String>[])
        if (a.trim().isNotEmpty) a.trim(),
    ],
    cancelledCount: cancelledInPeriod?.count ?? 0,
    cancelledAmounts: cancelledInPeriod?.money ?? const [],
    lateCancellationCount: lateCancellations?.count ?? 0,
    refundsDueCount: refundsDue?.count ?? 0,
    refundsDueAmounts: refundsDue?.money ?? const [],
  );
}

/// Un point compté, avec ses montants par devise et ses auteurs éventuels.
@JsonSerializable(createToJson: false)
class FinCountModel {
  final int count;
  final List<MoneyModel>? amounts;
  final List<String>? authors;

  const FinCountModel({required this.count, this.amounts, this.authors});

  factory FinCountModel.fromJson(Map<String, dynamic> json) =>
      _$FinCountModelFromJson(json);

  List<Money> get money => [for (final m in amounts ?? const []) m.toEntity()];
}

@JsonSerializable(createToJson: false)
class FinRhythmModel {
  final String? step;
  final List<FinRhythmSeriesModel> series;

  const FinRhythmModel({this.step, required this.series});

  factory FinRhythmModel.fromJson(Map<String, dynamic> json) =>
      _$FinRhythmModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class FinRhythmSeriesModel {
  final String currency;
  final List<FinRhythmPointModel> points;

  const FinRhythmSeriesModel({required this.currency, required this.points});

  factory FinRhythmSeriesModel.fromJson(Map<String, dynamic> json) =>
      _$FinRhythmSeriesModelFromJson(json);

  FinRhythmSeries toEntity() => FinRhythmSeries(
    currency: currency.trim().toUpperCase(),
    points: [for (final p in points) p.toEntity()],
  );
}

@JsonSerializable(createToJson: false)
class FinRhythmPointModel {
  final DateTime date;
  final int amountInCents;
  final int? cancelledInCents;
  final bool? current;

  const FinRhythmPointModel({
    required this.date,
    required this.amountInCents,
    this.cancelledInCents,
    this.current,
  });

  factory FinRhythmPointModel.fromJson(Map<String, dynamic> json) =>
      _$FinRhythmPointModelFromJson(json);

  FinRhythmPoint toEntity() => FinRhythmPoint(
    date: DateTime(date.year, date.month, date.day),
    amountInCents: amountInCents,
    cancelledInCents: cancelledInCents ?? 0,
    current: current ?? false,
  );
}

@JsonSerializable(createToJson: false)
class FinByFeeItemModel {
  final String currency;
  final List<FinFeeItemShareModel> items;

  const FinByFeeItemModel({required this.currency, required this.items});

  factory FinByFeeItemModel.fromJson(Map<String, dynamic> json) =>
      _$FinByFeeItemModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class FinFeeItemShareModel {
  final String? feeItemId;
  final String? feeCode;
  final String? name;
  final int amountInCents;
  final num? sharePercent;
  final int? receiptCount;
  final int? studentCount;

  const FinFeeItemShareModel({
    this.feeItemId,
    this.feeCode,
    this.name,
    required this.amountInCents,
    this.sharePercent,
    this.receiptCount,
    this.studentCount,
  });

  factory FinFeeItemShareModel.fromJson(Map<String, dynamic> json) =>
      _$FinFeeItemShareModelFromJson(json);

  FinFeeItemShare toEntity(String currency) => FinFeeItemShare(
    feeItemId: feeItemId,
    feeCode: feeCode,
    name: name,
    amount: Money.parse(amountInCents, currency),
    sharePercent: sharePercent?.round() ?? 0,
    receiptCount: receiptCount ?? 0,
    studentCount: studentCount ?? 0,
  );
}

@JsonSerializable(createToJson: false)
class FinFeesSettledModel {
  final String currency;
  final int? collectedInCents;
  final int? leftForOtherInCents;
  final int? settledWithOtherInCents;
  final int settledInCents;

  const FinFeesSettledModel({
    required this.currency,
    this.collectedInCents,
    this.leftForOtherInCents,
    this.settledWithOtherInCents,
    required this.settledInCents,
  });

  factory FinFeesSettledModel.fromJson(Map<String, dynamic> json) =>
      _$FinFeesSettledModelFromJson(json);

  FinFeesSettled toEntity() => FinFeesSettled(
    currency: currency.trim().toUpperCase(),
    collectedInCents: collectedInCents ?? 0,
    leftForOtherInCents: leftForOtherInCents ?? 0,
    settledWithOtherInCents: settledWithOtherInCents ?? 0,
    settledInCents: settledInCents,
  );
}

@JsonSerializable(createToJson: false)
class FinHighlightsModel {
  final List<FinBestDayModel>? bestDays;
  final List<MoneyModel>? averageReceipt;

  /// `{usdPercent}` et `{cashPercent, mobileMoneyCount}` : les parts sont
  /// `null` sans taux USD→CDF ou sans perception (avenant C4).
  final Map<String, num?>? currencyShare;
  final Map<String, num?>? methodShare;

  const FinHighlightsModel({
    this.bestDays,
    this.averageReceipt,
    this.currencyShare,
    this.methodShare,
  });

  factory FinHighlightsModel.fromJson(Map<String, dynamic> json) =>
      _$FinHighlightsModelFromJson(json);

  FinHighlights toEntity() => FinHighlights(
    bestDays: [for (final b in bestDays ?? const []) b.toEntity()],
    averageReceipt: [for (final m in averageReceipt ?? const []) m.toEntity()],
    usdSharePercent: currencyShare?['usdPercent']?.round(),
    cashSharePercent: methodShare?['cashPercent']?.round(),
    mobileMoneyCount: methodShare?['mobileMoneyCount']?.round() ?? 0,
  );
}

@JsonSerializable(createToJson: false)
class FinBestDayModel {
  final String currency;
  final DateTime date;
  final int amountInCents;

  const FinBestDayModel({
    required this.currency,
    required this.date,
    required this.amountInCents,
  });

  factory FinBestDayModel.fromJson(Map<String, dynamic> json) =>
      _$FinBestDayModelFromJson(json);

  FinBestDay toEntity() => FinBestDay(
    date: DateTime(date.year, date.month, date.day),
    amount: Money.parse(amountInCents, currency.trim().toUpperCase()),
  );
}

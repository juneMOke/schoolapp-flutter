// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fin_dashboard_parts_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FinToProcessModel _$FinToProcessModelFromJson(Map<String, dynamic> json) =>
    FinToProcessModel(
      cancelledWithoutReason: json['cancelledWithoutReason'] == null
          ? null
          : FinCountModel.fromJson(
              json['cancelledWithoutReason'] as Map<String, dynamic>,
            ),
      cancelledInPeriod: json['cancelledInPeriod'] == null
          ? null
          : FinCountModel.fromJson(
              json['cancelledInPeriod'] as Map<String, dynamic>,
            ),
      lateCancellations: json['lateCancellations'] == null
          ? null
          : FinCountModel.fromJson(
              json['lateCancellations'] as Map<String, dynamic>,
            ),
      refundsDue: json['refundsDue'] == null
          ? null
          : FinCountModel.fromJson(json['refundsDue'] as Map<String, dynamic>),
    );

FinCountModel _$FinCountModelFromJson(Map<String, dynamic> json) =>
    FinCountModel(
      count: (json['count'] as num).toInt(),
      amounts: (json['amounts'] as List<dynamic>?)
          ?.map((e) => MoneyModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      authors: (json['authors'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

FinRhythmModel _$FinRhythmModelFromJson(Map<String, dynamic> json) =>
    FinRhythmModel(
      step: json['step'] as String?,
      series: (json['series'] as List<dynamic>)
          .map((e) => FinRhythmSeriesModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

FinRhythmSeriesModel _$FinRhythmSeriesModelFromJson(
  Map<String, dynamic> json,
) => FinRhythmSeriesModel(
  currency: json['currency'] as String,
  points: (json['points'] as List<dynamic>)
      .map((e) => FinRhythmPointModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

FinRhythmPointModel _$FinRhythmPointModelFromJson(Map<String, dynamic> json) =>
    FinRhythmPointModel(
      date: DateTime.parse(json['date'] as String),
      amountInCents: (json['amountInCents'] as num).toInt(),
      cancelledInCents: (json['cancelledInCents'] as num?)?.toInt(),
      current: json['current'] as bool?,
    );

FinByFeeItemModel _$FinByFeeItemModelFromJson(Map<String, dynamic> json) =>
    FinByFeeItemModel(
      currency: json['currency'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => FinFeeItemShareModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

FinFeeItemShareModel _$FinFeeItemShareModelFromJson(
  Map<String, dynamic> json,
) => FinFeeItemShareModel(
  feeItemId: json['feeItemId'] as String?,
  feeCode: json['feeCode'] as String?,
  name: json['name'] as String?,
  amountInCents: (json['amountInCents'] as num).toInt(),
  sharePercent: json['sharePercent'] as num?,
  receiptCount: (json['receiptCount'] as num?)?.toInt(),
  studentCount: (json['studentCount'] as num?)?.toInt(),
);

FinFeesSettledModel _$FinFeesSettledModelFromJson(Map<String, dynamic> json) =>
    FinFeesSettledModel(
      currency: json['currency'] as String,
      collectedInCents: (json['collectedInCents'] as num?)?.toInt(),
      leftForOtherInCents: (json['leftForOtherInCents'] as num?)?.toInt(),
      settledWithOtherInCents: (json['settledWithOtherInCents'] as num?)
          ?.toInt(),
      settledInCents: (json['settledInCents'] as num).toInt(),
    );

FinHighlightsModel _$FinHighlightsModelFromJson(Map<String, dynamic> json) =>
    FinHighlightsModel(
      bestDays: (json['bestDays'] as List<dynamic>?)
          ?.map((e) => FinBestDayModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      averageReceipt: (json['averageReceipt'] as List<dynamic>?)
          ?.map((e) => MoneyModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      currencyShare: (json['currencyShare'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as num?),
      ),
      methodShare: (json['methodShare'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as num?),
      ),
    );

FinBestDayModel _$FinBestDayModelFromJson(Map<String, dynamic> json) =>
    FinBestDayModel(
      currency: json['currency'] as String,
      date: DateTime.parse(json['date'] as String),
      amountInCents: (json['amountInCents'] as num).toInt(),
    );

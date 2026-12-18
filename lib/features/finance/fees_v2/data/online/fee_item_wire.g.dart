// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fee_item_wire.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$FeeInstallmentWireModelToJson(
  FeeInstallmentWireModel instance,
) => <String, dynamic>{
  'rank': instance.rank,
  'dueDate': instance.dueDate,
  'amountInCents': instance.amountInCents,
};

Map<String, dynamic> _$FeeLevelWireModelToJson(FeeLevelWireModel instance) =>
    <String, dynamic>{
      'schoolLevelId': instance.schoolLevelId,
      'installments': instance.installments.map((e) => e.toJson()).toList(),
    };

Map<String, dynamic> _$FeeItemWriteModelToJson(FeeItemWriteModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'academicYearId': ?instance.academicYearId,
      'name': instance.name,
      'feeCode': instance.feeCode,
      'currency': instance.currency,
      'levels': instance.levels.map((e) => e.toJson()).toList(),
    };

MoneyWireModel _$MoneyWireModelFromJson(Map<String, dynamic> json) =>
    MoneyWireModel(
      amountInCents: (json['amountInCents'] as num).toInt(),
      currency: json['currency'] as String,
    );

FeeRetroactiveWireModel _$FeeRetroactiveWireModelFromJson(
  Map<String, dynamic> json,
) => FeeRetroactiveWireModel(
  createdCharges: (json['createdCharges'] as num?)?.toInt(),
  revisedCharges: (json['revisedCharges'] as num?)?.toInt(),
  reopenedCharges: (json['reopenedCharges'] as num?)?.toInt(),
  cancelledCharges: (json['cancelledCharges'] as num?)?.toInt(),
  carriedOver: (json['carriedOver'] as List<dynamic>?)
      ?.map((e) => MoneyWireModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  refundsDue: (json['refundsDue'] as List<dynamic>?)
      ?.map((e) => MoneyWireModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

FeeWriteResultModel _$FeeWriteResultModelFromJson(Map<String, dynamic> json) =>
    FeeWriteResultModel(
      feeItem: json['feeItem'] as Map<String, dynamic>?,
      retroactive: json['retroactive'] == null
          ? null
          : FeeRetroactiveWireModel.fromJson(
              json['retroactive'] as Map<String, dynamic>,
            ),
      archived: json['archived'] as bool?,
    );

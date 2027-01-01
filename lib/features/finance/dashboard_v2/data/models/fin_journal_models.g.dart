// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fin_journal_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FinJournalLineModel _$FinJournalLineModelFromJson(Map<String, dynamic> json) =>
    FinJournalLineModel(
      paymentId: json['paymentId'] as String,
      tenderId: json['tenderId'] as String,
      paidAt: DateTime.parse(json['paidAt'] as String),
      amount: (json['amount'] as num).toInt(),
      currency: json['currency'] as String,
      receiptNumber: json['receiptNumber'] as String?,
      studentId: json['studentId'] as String?,
      academicYearId: json['academicYearId'] as String?,
      studentName: json['studentName'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      surname: json['surname'] as String?,
      classroomId: json['classroomId'] as String?,
      classroom: json['classroom'] as String?,
      levelGroup: json['levelGroup'] as String?,
      collectedBy: json['collectedBy'] as String?,
      method: json['method'] as String?,
      mobileMoneyOperator: json['mobileMoneyOperator'] as String?,
      externalReference: json['externalReference'] as String?,
      status: json['status'] as String?,
      cancellation: json['cancellation'] == null
          ? null
          : FinCancellationModel.fromJson(
              json['cancellation'] as Map<String, dynamic>,
            ),
      payer: json['payer'] == null
          ? null
          : FinPayerModel.fromJson(json['payer'] as Map<String, dynamic>),
      changeGiven: (json['changeGiven'] as List<dynamic>?)
          ?.map((e) => MoneyModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      roundingInCents: (json['roundingInCents'] as num?)?.toInt(),
      settledCurrency: json['settledCurrency'] as String?,
      rate: json['rate'] as num?,
      feeItems: (json['feeItems'] as List<dynamic>?)
          ?.map((e) => FinLineFeeItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

FinCancellationModel _$FinCancellationModelFromJson(
  Map<String, dynamic> json,
) => FinCancellationModel(
  at: DateTime.parse(json['at'] as String),
  by: json['by'] as String?,
  reasonCode: json['reasonCode'] as String?,
  reason: json['reason'] as String?,
  delayDays: (json['delayDays'] as num?)?.toInt(),
);

FinPayerModel _$FinPayerModelFromJson(Map<String, dynamic> json) =>
    FinPayerModel(
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      relationship: json['relationship'] as String?,
    );

FinLineFeeItemModel _$FinLineFeeItemModelFromJson(Map<String, dynamic> json) =>
    FinLineFeeItemModel(
      feeItemId: json['feeItemId'] as String?,
      name: json['name'] as String?,
      amount: (json['amount'] as num).toInt(),
      statusAfter: json['statusAfter'] as String?,
      chargeTotal: json['chargeTotal'] == null
          ? null
          : MoneyModel.fromJson(json['chargeTotal'] as Map<String, dynamic>),
    );

FinJournalTotalModel _$FinJournalTotalModelFromJson(
  Map<String, dynamic> json,
) => FinJournalTotalModel(
  currency: json['currency'] as String,
  amount: (json['amount'] as num).toInt(),
);

FinJournalPageModel _$FinJournalPageModelFromJson(Map<String, dynamic> json) =>
    FinJournalPageModel(
      content: (json['content'] as List<dynamic>)
          .map((e) => FinJournalLineModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num).toInt(),
      size: (json['size'] as num).toInt(),
      totalElements: (json['totalElements'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      counts: (json['counts'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ),
      totals: (json['totals'] as List<dynamic>?)
          ?.map((e) => FinJournalTotalModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

import 'package:json_annotation/json_annotation.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/data/models/money_model.dart';

part 'fin_journal_models.g.dart';

/// Une ligne de `/finance-stats/fees/v2/payments` (contrat §3.3) : la ligne
/// v1 (un tender), plus le moyen, le statut, l'annulation, le payeur, la
/// conversion et la ventilation au grain du frais.
@JsonSerializable(createToJson: false)
class FinJournalLineModel {
  final String paymentId;
  final String tenderId;
  final DateTime paidAt;
  final String? receiptNumber;
  final String? studentId;
  final String? academicYearId;
  final String? studentName;
  final String? firstName;
  final String? lastName;
  final String? surname;
  final String? classroomId;
  final String? classroom;
  final String? levelGroup;
  final String? collectedBy;
  final int amount;
  final String currency;
  final String? method;
  final String? mobileMoneyOperator;
  final String? externalReference;
  final String? status;
  final FinCancellationModel? cancellation;
  final FinPayerModel? payer;
  final List<MoneyModel>? changeGiven;
  final int? roundingInCents;
  final String? settledCurrency;
  final num? rate;
  final List<FinLineFeeItemModel>? feeItems;

  const FinJournalLineModel({
    required this.paymentId,
    required this.tenderId,
    required this.paidAt,
    required this.amount,
    required this.currency,
    this.receiptNumber,
    this.studentId,
    this.academicYearId,
    this.studentName,
    this.firstName,
    this.lastName,
    this.surname,
    this.classroomId,
    this.classroom,
    this.levelGroup,
    this.collectedBy,
    this.method,
    this.mobileMoneyOperator,
    this.externalReference,
    this.status,
    this.cancellation,
    this.payer,
    this.changeGiven,
    this.roundingInCents,
    this.settledCurrency,
    this.rate,
    this.feeItems,
  });

  factory FinJournalLineModel.fromJson(Map<String, dynamic> json) =>
      _$FinJournalLineModelFromJson(json);

  FinJournalLine toEntity() {
    final cur = currency.trim().toUpperCase();
    final c = cancellation;
    return FinJournalLine(
      paymentId: paymentId,
      tenderId: tenderId,
      paidAt: paidAt,
      receiptNumber: _text(receiptNumber),
      studentId: _text(studentId),
      academicYearId: _text(academicYearId),
      studentName: _text(studentName),
      firstName: _text(firstName),
      lastName: _text(lastName),
      surname: _text(surname),
      classroomId: _text(classroomId),
      classroom: _text(classroom),
      levelGroup: _text(levelGroup),
      collectedBy: _text(collectedBy),
      amount: Money.parse(amount, cur),
      method: FinPaymentMethod.fromWire(method),
      mobileMoneyOperator: FinMobileMoneyOperator.fromWire(mobileMoneyOperator),
      externalReference: _text(externalReference),
      // Un statut annulé sans bloc d'annulation reste lisible : annulé, sans
      // date ni motif connus.
      cancellation: c != null
          ? c.toEntity()
          : status == 'CANCELLED'
          ? FinJournalCancellation(at: paidAt)
          : null,
      payerName: _text(payer?.name),
      payerPhone: _text(payer?.phone),
      payerRelationship: _text(payer?.relationship),
      changeGiven: [for (final m in changeGiven ?? const []) m.toEntity()],
      roundingInCents: roundingInCents ?? 0,
      settledCurrency: _text(settledCurrency)?.toUpperCase(),
      rate: rate,
      feeItems: [for (final f in feeItems ?? const []) f.toEntity()],
    );
  }
}

@JsonSerializable(createToJson: false)
class FinCancellationModel {
  final DateTime at;
  final String? by;
  final String? reasonCode;
  final String? reason;
  final int? delayDays;

  const FinCancellationModel({
    required this.at,
    this.by,
    this.reasonCode,
    this.reason,
    this.delayDays,
  });

  factory FinCancellationModel.fromJson(Map<String, dynamic> json) =>
      _$FinCancellationModelFromJson(json);

  FinJournalCancellation toEntity() => FinJournalCancellation(
    at: at,
    by: _text(by),
    reasonCode: _text(reasonCode),
    reason: _text(reason),
    delayDays: delayDays,
  );
}

@JsonSerializable(createToJson: false)
class FinPayerModel {
  final String? name;
  final String? phone;
  final String? relationship;

  const FinPayerModel({this.name, this.phone, this.relationship});

  factory FinPayerModel.fromJson(Map<String, dynamic> json) =>
      _$FinPayerModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class FinLineFeeItemModel {
  final String? feeItemId;
  final String? name;
  final int amount;
  final String? statusAfter;
  final MoneyModel? chargeTotal;

  const FinLineFeeItemModel({
    this.feeItemId,
    this.name,
    required this.amount,
    this.statusAfter,
    this.chargeTotal,
  });

  factory FinLineFeeItemModel.fromJson(Map<String, dynamic> json) =>
      _$FinLineFeeItemModelFromJson(json);

  FinJournalFeeItem toEntity() => FinJournalFeeItem(
    feeItemId: _text(feeItemId),
    name: _text(name),
    amountInCents: amount,
    statusAfter: switch (statusAfter) {
      'PAID' => FinFeeStatusAfter.paid,
      'PARTIAL' => FinFeeStatusAfter.partial,
      _ => FinFeeStatusAfter.unknown,
    },
    chargeTotal: chargeTotal?.toEntity(),
  );
}

@JsonSerializable(createToJson: false)
class FinJournalTotalModel {
  final String currency;
  final int amount;

  const FinJournalTotalModel({required this.currency, required this.amount});

  factory FinJournalTotalModel.fromJson(Map<String, dynamic> json) =>
      _$FinJournalTotalModelFromJson(json);
}

/// Une page du journal.
@JsonSerializable(createToJson: false)
class FinJournalPageModel {
  final List<FinJournalLineModel> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final Map<String, int>? counts;
  final List<FinJournalTotalModel>? totals;

  const FinJournalPageModel({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    this.counts,
    this.totals,
  });

  factory FinJournalPageModel.fromJson(Map<String, dynamic> json) =>
      _$FinJournalPageModelFromJson(json);

  FinJournalPage toEntity() => FinJournalPage(
    lines: [for (final l in content) l.toEntity()],
    page: page,
    size: size,
    totalElements: totalElements,
    totalPages: totalPages,
    counts: {
      for (final e in (counts ?? const <String, int>{}).entries)
        ?FinJournalStatus.fromWire(e.key): e.value,
    },
    totals: [
      for (final t in totals ?? const <FinJournalTotalModel>[])
        Money.parse(t.amount, t.currency.trim().toUpperCase()),
    ],
  );
}

String? _text(String? raw) {
  final t = raw?.trim();
  return t == null || t.isEmpty ? null : t;
}

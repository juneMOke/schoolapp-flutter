import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/finance_offline_enums.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payer_relationship.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/record_counter_payment_use_case.dart';

/// L'encaissement de l'écran, traduit pour le guichet v2
/// (`RecordCounterPaymentUseCase`) : une ligne par tranche cochée.
class CounterCollectRecorder implements CollectRecorder {
  final RecordCounterPaymentUseCase _counter;
  final DateTime Function() _now;

  CounterCollectRecorder(this._counter, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  @override
  Either<Failure, CollectCash> preview({
    required String studentId,
    required String academicYearId,
    required CollectPlan plan,
    bool mobileMoney = false,
  }) => _counter
      .plan(
        _request(
          studentId,
          academicYearId,
          plan,
          null,
          mobileMoney ? const CollectMobileMoney(reference: '') : null,
        ),
      )
      .map(
        (p) => CollectCash(
          collected: MoneyBag.of(p.collected),
          changeGiven: p.changeGiven,
        ),
      );

  @override
  Future<Either<Failure, String>> record({
    required String studentId,
    required String academicYearId,
    required CollectPlan plan,
    CollectPayerInput? payer,
    CollectMobileMoney? mobileMoney,
  }) => _counter(_request(studentId, academicYearId, plan, payer, mobileMoney));

  CounterPaymentRequest _request(
    String studentId,
    String academicYearId,
    CollectPlan plan,
    CollectPayerInput? payer,
    CollectMobileMoney? mobileMoney,
  ) => CounterPaymentRequest(
    studentId: studentId,
    academicYearId: academicYearId,
    paidAt: _now().toUtc().toIso8601String(),
    method: mobileMoney == null
        ? PaymentMethod.cash
        : PaymentMethod.mobileMoney,
    mobileMoneyOperator: mobileMoney?.operator,
    externalReference: mobileMoney?.reference,
    payerLastName: payer?.lastName,
    payerMiddleName: payer?.middleName,
    payerFirstName: payer?.firstName,
    payerPhoneNumber: payer?.phone,
    payerRelationship: PayerRelationship.fromWire(payer?.relationship),
    lines: [for (final o in plan.outcomes) _line(o, plan.rateMicros)],
  );

  CounterFeeLine _line(CollectOutcome o, int? rateMicros) {
    final l = o.line;
    // A bis : ce que le parent donne en francs, imputé par le planificateur.
    final tendered =
        l.converted && l.driver == CollectDriver.given && l.typedCents != null;
    return CounterFeeLine(
      studentChargeId: l.installment.chargeId,
      feeCode: l.fee.feeCode,
      label: l.fee.installments.length > 1
          ? '${l.fee.name} · ${l.installment.label}'
          : l.fee.name,
      feeCurrency: l.feeCurrency,
      amountInCents: tendered ? l.typedCents! : o.allocationCents,
      amountKind: tendered
          ? CounterAmountKind.tendered
          : CounterAmountKind.allocated,
      paidCurrency: l.payIn,
      rateMicros: rateMicros ?? 0,
      remainingInCents: l.remainingCents,
    );
  }
}

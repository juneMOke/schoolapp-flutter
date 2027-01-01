import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_correction.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/finance_offline_enums.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payer_relationship.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/payment_correction_repository.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/correct_payment_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/record_counter_payment_use_case.dart';

/// L'encaissement de l'écran, traduit pour le guichet v2
/// (`RecordCounterPaymentUseCase`) : une ligne par frais coché,
/// avec ses tranches ; le planificateur y répartit le montant.
class CounterCollectRecorder implements CollectRecorder {
  final RecordCounterPaymentUseCase _counter;
  final CorrectPaymentUseCase _correct;
  final DateTime Function() _now;

  CounterCollectRecorder(
    this._counter,
    this._correct, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  @override
  Either<Failure, CollectCash> preview({
    required String studentId,
    required String academicYearId,
    required CollectPlan plan,
  }) => _counter
      .plan(_request(studentId, academicYearId, plan, null))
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
  }) => _counter(_request(studentId, academicYearId, plan, payer));

  @override
  Future<Either<Failure, String>> replace({
    required CollectCorrection correction,
    required String studentId,
    required String academicYearId,
    required CollectPlan plan,
    CollectPayerInput? payer,
  }) async {
    final planned = _counter.plan(
      _request(
        studentId,
        academicYearId,
        plan,
        payer,
        // L'argent est entré ce jour-là : le remplaçant garde l'instant.
        paidAt: correction.origin.paidAt,
      ),
    );
    return planned.fold((failure) async => Left(failure), (p) async {
      final result = await _correct(
        PaymentCorrectionDraft(
          paymentId: correction.origin.paymentId,
          reason: correction.reason,
          reasonDetail: correction.detail,
          // Aucune somme ne change de main au guichet (contrat §3.4).
          cashMoved: false,
          replacement: p.draft,
        ),
      );
      return result.flatMap(
        (outcome) => switch (outcome.replacementPaymentId) {
          final id? => Right(id),
          null => const Left(StorageFailure('Replacement not written')),
        },
      );
    });
  }

  CounterPaymentRequest _request(
    String studentId,
    String academicYearId,
    CollectPlan plan,
    CollectPayerInput? payer, {
    String? paidAt,
  }) => CounterPaymentRequest(
    studentId: studentId,
    academicYearId: academicYearId,
    paidAt: paidAt ?? _now().toUtc().toIso8601String(),
    // Le guichet est en espèces seulement (arbitrage du 18/12).
    method: PaymentMethod.cash,
    payerLastName: payer?.lastName,
    payerMiddleName: payer?.middleName,
    payerFirstName: payer?.firstName,
    payerPhoneNumber: payer?.phone,
    payerRelationship: PayerRelationship.fromWire(payer?.relationship),
    lines: [for (final o in plan.outcomes) _line(o, plan.rateMicros)],
  );

  /// Le nom écrit avec le versement. La créance porte souvent déjà le nom du
  /// frais (« Frais de scolarité — T1 ») : jamais deux fois.
  static String _label(AccountFee fee, AccountInstallment i) {
    if (fee.installments.length < 2) return fee.name;
    return i.label.startsWith(fee.name) ? i.label : '${fee.name} · ${i.label}';
  }

  CounterFeeLine _line(CollectOutcome o, int? rateMicros) {
    final l = o.line;
    // A bis / B bis : ce que le parent donne, imputé par le planificateur.
    final tendered =
        l.converted && l.driver == CollectDriver.given && l.typedCents != null;
    return CounterFeeLine(
      feeCode: l.fee.feeCode,
      label: l.fee.name,
      installments: [
        for (final i in l.installments)
          CounterInstallment(
            studentChargeId: i.chargeId,
            feeTariffId: i.feeTariffId,
            label: _label(l.fee, i),
            remainingInCents: i.remainingCents,
          ),
      ],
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

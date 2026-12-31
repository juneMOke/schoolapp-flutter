import 'package:dartz/dartz.dart' show Either;
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/manual_arrear_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';

class PayrollBookState extends Equatable {
  /// `null` tant que la tablette n'est pas lue.
  final PayrollPaymentBook? book;
  final Failure? failure;

  const PayrollBookState({this.book, this.failure});

  @override
  List<Object?> get props => [book, failure];
}

/// Ce qu'il est advenu d'un geste : refusé avant la file ([rule]), pas écrit
/// (ni règle ni accusé), ou la réponse du serveur ([receipt]).
class PayrollGestureOutcome {
  final PayrollPaymentRule? rule;
  final PayrollReceipt? receipt;

  const PayrollGestureOutcome({this.rule, this.receipt});

  bool get isAccepted => receipt == PayrollReceipt.accepted;
}

/// Les paiements et les arriérés créés à la main, lus à côté de la paie : le
/// `PayrollCubit` porte les salaires et dit quand relire.
class PayrollBookCubit extends Cubit<PayrollBookState> {
  final LoadPayrollPaymentsUseCase _load;
  final RecordManualArrearGestureUseCase _gesture;
  final OpenManualArrearProofUseCase _proof;
  final PayrollReceipts _receipts;

  PayrollBookCubit({
    required LoadPayrollPaymentsUseCase load,
    required RecordManualArrearGestureUseCase gesture,
    required OpenManualArrearProofUseCase proof,
    required PayrollReceipts receipts,
  }) : _load = load,
       _gesture = gesture,
       _proof = proof,
       _receipts = receipts,
       super(const PayrollBookState());

  /// Un échec ne vide pas un écran déjà lu.
  Future<void> refresh() async {
    final result = await _load();
    if (isClosed) return;
    result.fold((failure) {
      if (state.book == null) emit(PayrollBookState(failure: failure));
    }, (book) => emit(PayrollBookState(book: book)));
  }

  /// Pose un geste, puis attend l'accusé du serveur (contrat §1.3).
  Future<PayrollGestureOutcome> decide(
    PayrollPaymentContext context,
    ManualArrear arrear,
    PayrollPaymentGestureKind kind, {
    String? reason,
    String? flagReasonCode,
  }) async {
    final written = await _gesture(
      context,
      arrear,
      kind,
      reason: reason,
      flagReasonCode: flagReasonCode,
    );
    final outcome = await written.fold(
      (failure) async => PayrollGestureOutcome(
        rule: failure is PayrollPaymentRuleFailure ? failure.rule : null,
      ),
      (id) async =>
          PayrollGestureOutcome(receipt: await _receipts.ofGesture(id)),
    );
    await refresh();
    return outcome;
  }

  Future<Either<Failure, Uint8List>> proof(
    ManualArrear arrear,
    PayrollPaymentProof proof,
  ) => _proof(arrear.id, proof);
}

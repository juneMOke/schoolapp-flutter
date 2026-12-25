import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_advance_payment.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_payment_choice.dart';

/// Ce que la popin « Constater le paiement » a recueilli.
class ExpensePaymentRequest extends Equatable {
  final ExpensePaymentChoice choice;

  /// Renseigné pour une avance au personnel seulement.
  final ExpenseAdvancePayment? advance;
  final CapturedDocument? invoice;

  const ExpensePaymentRequest({
    required this.choice,
    this.advance,
    this.invoice,
  });

  @override
  List<Object?> get props => [choice, advance, invoice];
}

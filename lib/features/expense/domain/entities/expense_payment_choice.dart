import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';

/// D'où l'argent sort vraiment, au moment de payer (contrat v2 §2.3) : la
/// source peut différer de celle de la demande.
class ExpensePaymentChoice extends Equatable {
  static const int reasonMinLength = 3;
  static const int reasonMaxLength = 500;

  final ExpenseFundingSource source;

  /// Le motif de « Payer quand même », quand le solde affiché ne suffit pas.
  final String? insufficientFundsReason;

  const ExpensePaymentChoice({
    required this.source,
    this.insufficientFundsReason,
  });

  static bool acceptsReason(String reason) {
    final length = reason.trim().length;
    return length >= reasonMinLength && length <= reasonMaxLength;
  }

  @override
  List<Object?> get props => [source, insufficientFundsReason];
}

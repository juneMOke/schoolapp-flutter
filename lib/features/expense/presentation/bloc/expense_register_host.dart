import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_receipts.dart';
import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_payment_choice.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_message.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_advance_payment.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_declaration_draft.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_draft.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';

/// Ce dont les gestes du registre ont besoin de l'écran qui les pose : ce
/// qu'il lit, et ses écritures. Chaque écriture relit ensuite l'écran.
abstract interface class ExpenseRegisterHost {
  ExpenseRegisterSnapshot get snapshot;

  Future<void> refresh();

  Future<Either<Failure, Expense>> save(ExpenseDraft draft);

  Future<Either<Failure, Expense>> declare(ExpenseDeclarationDraft draft);

  Future<Either<Failure, Unit>> applyGesture(
    Expense expense,
    ExpenseGesture gesture, {
    String note,
    String? actorName,
    ExpenseAdvancePayment? advancePayment,
    ExpensePaymentChoice? payment,
  });

  /// Le serveur a répondu à une décision : l'écran la montre.
  Future<void> conclude(
    String expenseId,
    ExpenseGesture gesture,
    ExpenseReceipt receipt,
  );

  Future<Either<Failure, Unit>> withdraw(Expense expense);

  Future<Either<Failure, Unit>> restore(Expense expense);

  Future<Either<Failure, List<ExpenseMessage>>> thread(String expenseId);
}

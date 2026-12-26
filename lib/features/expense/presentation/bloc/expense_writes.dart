import 'package:school_app_flutter/features/expense/domain/usecases/declare_expense_use_case.dart';
import 'package:school_app_flutter/features/expense/domain/usecases/expense_write_use_cases.dart';
import 'package:school_app_flutter/features/expense/domain/usecases/load_expense_thread_use_case.dart';

/// Les écritures d'une dépense, regroupées pour les écrans v2.
class ExpenseWrites {
  final SaveExpenseUseCase save;
  final DeclareExpenseUseCase declare;
  final ApplyExpenseGestureUseCase gesture;
  final WithdrawExpenseUseCase withdraw;
  final RestoreExpenseUseCase restore;
  final LoadExpenseThreadUseCase thread;

  const ExpenseWrites({
    required this.save,
    required this.declare,
    required this.gesture,
    required this.withdraw,
    required this.restore,
    required this.thread,
  });
}

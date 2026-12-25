import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_age.dart';

/// Ce que les lignes et les cartes de la file partagent.
class ExpenseQueueScope {
  final Map<String, ExpenseType> types;
  final DateTime today;
  final String? accountId;
  final bool online;

  /// Le compte détient `expense.decide`.
  final bool canDecide;

  /// Le compte détient `expense.write` : le demandeur agit sur les siennes.
  final bool canWrite;
  final Set<String> selection;
  final Map<String, ExpenseGesture> leaving;
  final ValueChanged<String> onSelect;
  final void Function(Expense expense, {bool refusing}) onOpen;
  final void Function(Expense expense, ExpenseGesture gesture, {String note})
  onGesture;
  final ValueChanged<Expense> onEdit;

  const ExpenseQueueScope({
    required this.types,
    required this.today,
    required this.accountId,
    required this.online,
    required this.canDecide,
    required this.canWrite,
    required this.selection,
    required this.leaving,
    required this.onSelect,
    required this.onOpen,
    required this.onGesture,
    required this.onEdit,
  });

  bool isMine(Expense expense) => expense.isRequestedBy(accountId);

  ExpenseAge? ageOf(Expense expense) => ExpenseAge.of(expense, today: today);
}

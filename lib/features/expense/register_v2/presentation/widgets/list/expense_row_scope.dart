import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_staff_advance.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_policy.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';

/// Les gestes à portée de main d'une ligne (R6).
enum ExpenseRowAct {
  approve(ExpenseGesture.approve, needsNetwork: true),
  refuse(ExpenseGesture.refuse, needsNetwork: true),
  pay(ExpenseGesture.pay),

  /// Ouvre la fiche : on ne vise pas sans avoir vu la photo du bon.
  visa(ExpenseGesture.visa),
  remind(ExpenseGesture.remind),
  correct(ExpenseGesture.resubmit);

  const ExpenseRowAct(this.gesture, {this.needsNetwork = false});

  final ExpenseGesture gesture;
  final bool needsNetwork;
}

/// Ce que toutes les lignes partagent : types, jour, compte, réseau, gestes.
class ExpenseRowScope {
  final Map<String, ExpenseType> types;
  final DateTime today;
  final String? accountId;
  final bool online;
  final void Function(Expense expense) onOpen;
  final void Function(Expense expense, ExpenseRowAct act) onAct;
  final void Function(Expense expense) onDuplicate;

  /// La taille du fil de chaque dépense.
  final Map<String, int> messageCounts;

  /// La dépense qui vient de bouger, éclairée une fois.
  final String? flashId;
  final Object? flashTrigger;

  /// Ce que le serveur vient d'accepter sur [flashId], à dire un instant.
  final ExpenseGesture? flashDone;

  const ExpenseRowScope({
    required this.types,
    required this.today,
    required this.accountId,
    required this.online,
    required this.onOpen,
    required this.onAct,
    required this.onDuplicate,
    this.messageCounts = const {},
    this.flashId,
    this.flashTrigger,
    this.flashDone,
  });

  ExpenseType? typeOf(Expense expense) => types[expense.typeId];

  bool isOffExpense(Expense expense) =>
      ExpenseTiles.isOffExpense(typeOf(expense)?.code);

  /// Une avance au personnel naît de la Paie, avec ses retenues : la copie
  /// n'en aurait pas (B5).
  bool canDuplicate(Expense expense) =>
      expense.staffAdvance == null &&
      typeOf(expense)?.code != ExpenseStaffAdvance.typeCode;

  /// Ce que l'état et la propriété permettent ; le droit se croise à l'écran.
  List<ExpenseRowAct> actsOn(Expense expense) => [
    for (final act in ExpenseRowAct.values)
      if (ExpenseGesturePolicy.allows(
        act.gesture,
        expense,
        accountId: accountId,
      ))
        act,
  ];
}

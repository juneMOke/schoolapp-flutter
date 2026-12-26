import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';

/// Une dépense vient de bouger ici. [done] : la décision que le serveur vient
/// d'accepter, à dire sur la ligne.
typedef ExpenseMoved = void Function(String expenseId, {ExpenseGesture? done});

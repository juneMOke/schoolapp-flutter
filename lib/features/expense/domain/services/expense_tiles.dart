import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_staff_advance.dart';

/// Les cinq compteurs communs au Registre, à Validations et au Tableau de
/// bord (contrat v2 §1.2) — une seule définition, vérifiée avec le serveur
/// sur `test/fixtures/expense/totals-vectors.json`.
enum ExpenseTile {
  disbursed('DISBURSED'),
  toPay('TO_PAY'),
  pending('PENDING'),
  toVisa('TO_VISA'),
  flagged('FLAGGED');

  const ExpenseTile(this.wireValue);

  final String wireValue;

  bool matches(Expense expense) {
    if (expense.isWithdrawn || expense.isDeclarationToRegularize) return false;
    return switch (this) {
      disbursed => expense.isPaid,
      toPay => expense.status == ExpenseStatus.approved,
      pending => expense.isPending,
      toVisa =>
        expense.isPaid && expense.visaStatus == ExpenseVisaStatus.pending,
      flagged =>
        expense.isPaid && expense.visaStatus == ExpenseVisaStatus.flagged,
    };
  }
}

/// Un montant et son nombre de dépenses, dans une devise.
class ExpenseTally extends Equatable {
  final int amountInCents;
  final int count;

  const ExpenseTally({this.amountInCents = 0, this.count = 0});

  static const zero = ExpenseTally();

  ExpenseTally plus(int cents) =>
      ExpenseTally(amountInCents: amountInCents + cents, count: count + 1);

  @override
  List<Object?> get props => [amountInCents, count];
}

/// Ce que dit une tuile : les lignes qu'elle ouvre, et ses montants par
/// devise — jamais additionnés entre eux.
class ExpenseTileTotals extends Equatable {
  /// Les lignes listées, dépenses hors total comprises.
  final List<Expense> expenses;

  /// Combien de ces lignes sont listées sans être comptées (avance, dépôt).
  final int offExpenseCount;
  final Map<String, ExpenseTally> byCurrency;

  const ExpenseTileTotals({
    required this.expenses,
    required this.offExpenseCount,
    required this.byCurrency,
  });

  /// Le nombre de dépenses comptées, toutes devises confondues.
  int get count => byCurrency.values.fold(0, (sum, tally) => sum + tally.count);

  @override
  List<Object?> get props => [expenses, offExpenseCount, byCurrency];
}

abstract final class ExpenseTiles {
  static const String bankDepositCode = 'BANK_DEPOSIT';

  /// Francs puis dollars, toujours présents.
  static const List<String> currencies = ['CDF', 'USD'];

  /// Une avance ou un dépôt en banque sort de la caisse sans être une
  /// dépense. Se lit sur le **code du type**, jamais sur le bloc R.H., absent
  /// pour qui ne lit pas la paie.
  static bool isOffExpense(String? typeCode) =>
      typeCode == ExpenseStaffAdvance.typeCode || typeCode == bankDepositCode;

  /// Le jour qui range une ligne : son paiement si elle est payée, sinon la
  /// date de la dépense.
  static DateTime rankDay(Expense expense) => expense.isPaid
      ? expense.paidOn ?? expense.expenseDate
      : expense.expenseDate;

  /// [range] `null` = à ce jour, toutes dates confondues.
  static ExpenseTileTotals read(
    ExpenseTile tile,
    Iterable<Expense> expenses, {
    required String? Function(Expense expense) typeCodeOf,
    ExpenseDateRange? range,
  }) {
    final listed = <Expense>[];
    final byCurrency = {
      for (final currency in currencies) currency: ExpenseTally.zero,
    };
    var offExpense = 0;
    for (final expense in expenses) {
      if (!tile.matches(expense)) continue;
      if (range != null && !range.contains(rankDay(expense))) continue;
      listed.add(expense);
      if (isOffExpense(typeCodeOf(expense))) {
        offExpense++;
        continue;
      }
      byCurrency[expense.currency] =
          (byCurrency[expense.currency] ?? ExpenseTally.zero).plus(
            expense.amountInCents,
          );
    }
    return ExpenseTileTotals(
      expenses: listed,
      offExpenseCount: offExpense,
      byCurrency: byCurrency,
    );
  }
}

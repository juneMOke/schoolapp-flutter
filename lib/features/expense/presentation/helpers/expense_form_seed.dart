import 'package:school_app_flutter/features/expense/data/sync/expense_error_codes.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_series.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_recurrence.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';

/// Les trois cas du formulaire (spec §7), distingués par la présence d'un id.
enum ExpenseFormMode { create, edit, duplicate }

/// Ce que le formulaire affiche à l'ouverture. Il ne demande jamais ce qu'il
/// peut déduire : la devise suit le type, la date est celle du jour, l'agent
/// est l'utilisateur connecté.
class ExpenseFormSeed {
  final ExpenseFormMode mode;
  final String? id;
  final String? number;
  final String typeId;
  final String title;
  final String description;
  final String amountText;
  final String currency;
  final DateTime expenseDate;
  final String supplier;
  final ExpenseFundingSource fundingSource;

  /// La case « se répète » : offerte, et cochée à l'ouverture.
  final bool canRecur;
  final ExpenseRecurrenceFrequency? recurrenceFrequency;

  /// « Préparer la demande » : la série et l'échéance réglées.
  final String? recurrenceId;
  final DateTime? recurrenceDueDate;

  const ExpenseFormSeed._({
    required this.mode,
    this.id,
    this.number,
    required this.typeId,
    required this.title,
    required this.description,
    required this.amountText,
    required this.currency,
    required this.expenseDate,
    required this.supplier,
    required this.fundingSource,
    this.canRecur = true,
    this.recurrenceFrequency,
    this.recurrenceId,
    this.recurrenceDueDate,
  });

  /// Création : le premier type offert — l'ordre du référentiel de l'école,
  /// jamais un code écrit en dur — ; sa devise habituelle ; aujourd'hui.
  ///
  /// Aucun statut : la demande naîtra **en attente** (D8).
  factory ExpenseFormSeed.blank({
    required List<ExpenseType> types,
    required DateTime today,
  }) {
    final type = types.isEmpty ? null : types.first;
    return ExpenseFormSeed._(
      mode: ExpenseFormMode.create,
      typeId: type?.id ?? '',
      title: '',
      description: '',
      amountText: '',
      currency: defaultCurrencyOf(type),
      expenseDate: ExpenseDay.of(today),
      supplier: '',
      fundingSource: ExpenseFundingSource.cash,
    );
  }

  factory ExpenseFormSeed.edit(Expense expense) => ExpenseFormSeed._(
    mode: ExpenseFormMode.edit,
    id: expense.id,
    number: expense.number,
    typeId: expense.typeId,
    title: expense.title,
    description: expense.description ?? '',
    amountText: AmountInput.fromCents(expense.amountInCents),
    currency: expense.currency,
    expenseDate: expense.expenseDate,
    supplier: expense.supplier ?? '',
    fundingSource: expense.fundingSource,
    canRecur:
        expense.recurrenceId == null &&
        expense.status != ExpenseStatus.approved &&
        expense.status != ExpenseStatus.paid,
    recurrenceFrequency:
        expense.syncErrorCode == ExpenseErrorCodes.recurrenceNotAllowed
        ? null
        : expense.recurrenceWanted,
  );

  /// Duplication : le report d'une charge récurrente — id vidé et **date du
  /// jour** (hériter de la date reporterait la dépense au mois précédent).
  ///
  /// La copie repart **en attente**, comme toute demande neuve : hériter d'un
  /// statut enregistrerait une approbation que personne n'a donnée.
  factory ExpenseFormSeed.duplicate(
    Expense expense, {
    required DateTime today,
  }) => ExpenseFormSeed._copy(expense, today: today);

  /// L'échéance d'une série : le contenu de sa dernière dépense en vigueur,
  /// daté du jour. Tout reste modifiable, et suit le circuit ordinaire.
  factory ExpenseFormSeed.prepare(
    ExpenseRecurrenceSeries series, {
    required DateTime today,
  }) => ExpenseFormSeed._copy(
    series.model,
    today: today,
    recurrenceId: series.origin.recurrenceId,
    recurrenceDueDate: series.nextDueDate,
  );

  /// La déclaration refusée, reprise : elle garde sa case ou son échéance.
  factory ExpenseFormSeed.redeclare(
    Expense expense, {
    required DateTime today,
  }) => ExpenseFormSeed._copy(
    expense,
    today: today,
    recurrenceFrequency:
        expense.syncErrorCode == ExpenseErrorCodes.recurrenceNotAllowed
        ? null
        : expense.recurrenceWanted,
    recurrenceId: expense.recurrenceId,
    recurrenceDueDate: expense.recurrenceDueDate,
  );

  factory ExpenseFormSeed._copy(
    Expense expense, {
    required DateTime today,
    ExpenseRecurrenceFrequency? recurrenceFrequency,
    String? recurrenceId,
    DateTime? recurrenceDueDate,
  }) => ExpenseFormSeed._(
    mode: ExpenseFormMode.duplicate,
    typeId: expense.typeId,
    title: expense.title,
    description: expense.description ?? '',
    amountText: AmountInput.fromCents(expense.amountInCents),
    currency: expense.currency,
    expenseDate: ExpenseDay.of(today),
    supplier: expense.supplier ?? '',
    fundingSource: expense.fundingSource,
    canRecur: recurrenceId == null,
    recurrenceFrequency: recurrenceFrequency,
    recurrenceId: recurrenceId,
    recurrenceDueDate: recurrenceDueDate,
  );

  bool get isPreparing => recurrenceId != null;

  bool get isEdit => mode == ExpenseFormMode.edit;

  /// La devise que le formulaire propose pour un type — un défaut, jamais une
  /// contrainte ; le dollar quand le type n'en dit rien.
  static String defaultCurrencyOf(ExpenseType? type) {
    final value = CurrencyCode.normalize(type?.defaultCurrency ?? '');
    return value.isEmpty ? CurrencyCode.usd : value;
  }
}

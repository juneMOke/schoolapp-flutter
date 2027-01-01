import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_recurrence.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_staff_advance.dart';

/// Ce que le formulaire soumet — création, modification ou duplication.
///
/// Trois cas, un seul objet, distingués par la présence d'un [id] : une
/// duplication est une **création** (id vidé, date du jour).
///
/// **Aucun statut** (D8) : une demande naît en attente, et le circuit ne se
/// décide que par un geste dédié. Le champ Statut de la V1 a disparu du
/// formulaire — nul ne s'auto-approuve en déposant sa propre demande.
class ExpenseDraft extends Equatable {
  /// `null` = création (duplication comprise) ; l'identifiant est alors
  /// fabriqué par le poste, clé d'idempotence de la remontée.
  final String? id;
  final String typeId;
  final String title;
  final String? description;
  final int amountInCents;
  final String currency;
  final DateTime expenseDate;
  final String? supplier;
  final ExpenseStaffAdvance? staffAdvance;
  final ExpenseFundingSource fundingSource;

  /// Nom de l'agent connecté, affiché tant que le serveur n'a pas renvoyé le
  /// sien — jamais saisi.
  final String? recordedByName;

  /// La case « se répète ».
  final ExpenseRecurrenceFrequency? recurrenceFrequency;

  /// L'échéance que cette dépense prépare, et sa série.
  final String? recurrenceId;
  final DateTime? recurrenceDueDate;

  const ExpenseDraft({
    this.id,
    required this.typeId,
    required this.title,
    this.description,
    required this.amountInCents,
    required this.currency,
    required this.expenseDate,
    this.supplier,
    this.staffAdvance,
    this.fundingSource = ExpenseFundingSource.cash,
    this.recordedByName,
    this.recurrenceFrequency,
    this.recurrenceId,
    this.recurrenceDueDate,
  });

  bool get isCreation => id == null;

  @override
  List<Object?> get props => [
    id,
    typeId,
    title,
    description,
    amountInCents,
    currency,
    expenseDate,
    supplier,
    staffAdvance,
    fundingSource,
    recordedByName,
    recurrenceFrequency,
    recurrenceId,
    recurrenceDueDate,
  ];
}

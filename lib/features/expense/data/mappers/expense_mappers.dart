import 'package:school_app_flutter/core/expense/local/expense_type_local_model.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_local_model.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_sync_models.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_draft.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_staff_advance.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';

/// Passages entre couches, rangés à part pour garder les modèles plats.
extension ExpenseTypeLocalModelX on ExpenseTypeLocalModel {
  ExpenseType toEntity() => ExpenseType(
    id: id,
    code: code,
    label: label,
    shortLabel: shortLabel.isEmpty ? label : shortLabel,
    icon: icon,
    colorHex: color,
    softColorHex: softColor,
    defaultCurrency: defaultCurrency,
    sortOrder: sortOrder,
    active: active,
    family: _family,
  );

  ExpenseFamily? get _family {
    final code = familyCode;
    final name = familyLabel;
    if (code == null || code.isEmpty || name == null || name.isEmpty) {
      return null;
    }
    final short = familyShortLabel;
    return ExpenseFamily(
      code: code,
      label: name,
      shortLabel: short == null || short.isEmpty ? name : short,
      accounts: familyAccounts,
      sortOrder: familySortOrder,
    );
  }
}

extension ExpenseLocalModelX on ExpenseLocalModel {
  /// L'état complet à remonter — relu de la ligne rangée, pour que ce qui part
  /// sur le fil soit exactement ce que le poste affiche.
  ExpenseInputDto toInput() => ExpenseInputDto(
    id: id,
    typeId: typeId,
    title: title,
    description: description,
    amountInCents: amountInCents,
    currency: currency,
    status: status,
    paidOn: paidOn,
    expenseDate: expenseDate,
    supplier: supplier,
    fundingSource: fundingSource,
    clientUpdatedAt: clientUpdatedAt,
    staffAdvance: ExpenseStaffAdvance.tryParse(staffAdvance)?.toWireJson(),
    recurrenceFrequency: recurrence.id == null ? recurrence.wanted : null,
    // Lu par le serveur à la création seulement : une fois numérotée, le lien
    // est le sien.
    recurrenceId: expenseNumber == null ? recurrence.id : null,
    recurrenceDueDate: expenseNumber == null ? recurrence.dueDate : null,
  );
}

extension ExpenseToDraftX on Expense {
  /// Le brouillon d'une modification : l'identifiant est gardé, le circuit
  /// reste dehors (D8).
  ExpenseDraft toDraft() => ExpenseDraft(
    id: id,
    typeId: typeId,
    title: title,
    description: description,
    amountInCents: amountInCents,
    currency: currency,
    expenseDate: expenseDate,
    supplier: supplier,
    staffAdvance: staffAdvance,
    fundingSource: fundingSource,
    recordedByName: recordedByName,
  );
}

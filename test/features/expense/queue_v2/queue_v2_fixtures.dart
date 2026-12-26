import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';

ExpenseType _type(String id, String label, String icon, String code) =>
    ExpenseType(
      id: id,
      code: code,
      label: label,
      shortLabel: label,
      icon: icon,
      colorHex: '#1B4D6B',
      softColorHex: '#EBF2F7',
      defaultCurrency: 'CDF',
      sortOrder: 0,
      active: true,
    );

final queueTypes = [
  _type('elec', 'Électricité', 'power', 'ELEC'),
  _type('four', 'Fournitures', 'book-marked', 'FOUR'),
  _type('adv', 'Avances', 'wallet', 'STAFF_ADVANCE'),
];

/// Le jour des tests : le 25 septembre 2026.
final queueToday = DateTime(2026, 9, 25);

Expense queueRequest(
  String id,
  int day, {
  String title = 'Transport de fournitures',
  String type = 'elec',
  int cents = 8050000,
  String currency = 'CDF',
  String? by = 'Ilunga Céline',
  String byId = 'u1',
  int reminders = 0,
  ExpenseStatus status = ExpenseStatus.pending,
}) {
  final at = DateTime.utc(2026, 9, day, 9);
  return Expense(
    id: id,
    number: 'DEP-$id',
    typeId: type,
    title: title,
    amountInCents: cents,
    currency: currency,
    status: status,
    expenseDate: DateTime(2026, 9, day),
    submittedAt: at,
    decidedAt: status == ExpenseStatus.approved ? at : null,
    recordedByName: by,
    recordedById: byId,
    reminderCount: reminders,
    clientUpdatedAt: at,
  );
}

Expense queueDeclaration(
  String id,
  int day, {
  String title = 'Petite caisse — divers',
  ExpenseVisaStatus visa = ExpenseVisaStatus.pending,
  DateTime? visaAt,
  String? reason,
}) {
  final at = DateTime.utc(2026, 9, day, 9);
  return Expense(
    id: id,
    number: 'DEP-$id',
    typeId: 'four',
    title: title,
    amountInCents: 3050000,
    currency: 'CDF',
    status: ExpenseStatus.paid,
    expenseDate: DateTime(2026, 9, day),
    paidOn: DateTime(2026, 9, day),
    submittedAt: at,
    disbursedAt: at,
    recordedByName: 'Ilunga Céline',
    recordedById: 'u1',
    clientUpdatedAt: at,
    mode: ExpenseMode.declaration,
    visaStatus: visa,
    visaAt: visaAt,
    visaByName: visaAt == null ? null : 'Mbala Thérèse',
    flagReason: reason,
  );
}

ExpenseRegisterSnapshot queueSnapshot(List<Expense> expenses) =>
    ExpenseRegisterSnapshot(types: queueTypes, expenses: expenses);

ExpenseRegisterSnapshot queueDemo() => queueSnapshot([
  queueRequest('0408', 13, reminders: 1),
  queueRequest('0419', 13, title: 'Carburant bus scolaire', cents: 15500000),
  queueRequest(
    '0431',
    21,
    title: 'Réparation portail',
    cents: 23800,
    currency: 'USD',
    by: 'Moke Junior',
    byId: 'u2',
  ),
  queueRequest(
    '0006',
    25,
    title: 'Avance sur salaire — Mwamba Ilunga Clarisse',
    type: 'adv',
    cents: 8000,
    currency: 'USD',
    by: 'Ngoyi Kabeya Marthe',
    byId: 'u3',
  ),
  queueRequest('0400', 10, status: ExpenseStatus.approved),
  queueDeclaration('0501', 20),
  queueDeclaration('0502', 20, title: 'Course administrative'),
  queueDeclaration('0503', 24, title: 'Sortie pédagogique primaire'),
  queueDeclaration(
    '0510',
    17,
    visa: ExpenseVisaStatus.visaed,
    visaAt: DateTime.utc(2026, 9, 19, 9),
  ),
  queueDeclaration(
    '0511',
    2,
    visa: ExpenseVisaStatus.visaed,
    visaAt: DateTime.utc(2026, 7, 1, 9),
  ),
  queueDeclaration(
    '0520',
    15,
    visa: ExpenseVisaStatus.flagged,
    visaAt: DateTime.utc(2026, 9, 16, 9),
    reason: 'Dépense non convenue avec le promoteur',
  ),
]);

import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_recurrence.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_calendar.dart';

/// Une série vue du poste : son origine, sa prochaine échéance, et la
/// dépense qui préremplit la suivante.
class ExpenseRecurrenceSeries extends Equatable {
  final Expense origin;
  final ExpenseRecurrence recurrence;

  /// `null` : arrêtée, ou plus aucune dépense en vigueur.
  final DateTime? nextDueDate;

  /// La dépense en vigueur à l'échéance la plus récente ; l'origine à défaut.
  final Expense model;

  const ExpenseRecurrenceSeries({
    required this.origin,
    required this.recurrence,
    required this.nextDueDate,
    required this.model,
  });

  bool isAnnouncedOn(DateTime today) =>
      ExpenseRecurrenceCalendar.isAnnounced(nextDueDate, today);

  /// Toutes les séries du registre. Une origine supprimée porte encore la
  /// sienne : le registre se lit retraits compris.
  static List<ExpenseRecurrenceSeries> of(List<Expense> register) {
    final members = <String, List<Expense>>{};
    for (final expense in register) {
      final id = expense.recurrenceId;
      if (id != null && expense.recurrenceDueDate != null) {
        (members[id] ??= []).add(expense);
      }
    }
    return [
      for (final origin in register) ?_of(origin, members[origin.recurrenceId]),
    ];
  }

  /// La série de [expense], ou `null`.
  static ExpenseRecurrenceSeries? containing(
    Expense expense,
    List<Expense> register,
  ) {
    final id = expense.recurrenceId;
    if (id == null) return null;
    return of(register).where((s) => s.origin.recurrenceId == id).firstOrNull;
  }

  /// À préparer, la plus ancienne échéance d'abord.
  static List<ExpenseRecurrenceSeries> announced(
    List<Expense> register,
    DateTime today,
  ) =>
      of(register).where((s) => s.isAnnouncedOn(today)).toList()
        ..sort((a, b) => a.nextDueDate!.compareTo(b.nextDueDate!));

  static ExpenseRecurrenceSeries? _of(Expense origin, List<Expense>? members) {
    final recurrence = origin.recurrence;
    final anchor = origin.recurrenceDueDate;
    if (recurrence == null || anchor == null || members == null) return null;
    ExpenseRecurrenceEntry entry(Expense e) => (
      dueDate: e.recurrenceDueDate!,
      status: e.status,
      deleted: e.isWithdrawn,
    );
    Expense? model;
    for (final member in members) {
      if (!ExpenseRecurrenceCalendar.sustains(entry(member))) continue;
      if (model == null ||
          member.recurrenceDueDate!.isAfter(model.recurrenceDueDate!)) {
        model = member;
      }
    }
    final from = recurrence.nextDueDate;
    return ExpenseRecurrenceSeries(
      origin: origin,
      recurrence: recurrence,
      // Le serveur se tait : lui seul sait quand la série reprend.
      nextDueDate: from == null
          ? null
          : ExpenseRecurrenceCalendar.nextDue(
              anchor: anchor,
              frequency: recurrence.frequency,
              stopped: recurrence.isStopped,
              entries: members.map(entry),
              skipped: recurrence.pendingSkips,
              from: from,
            ),
      model: model ?? origin,
    );
  }

  @override
  List<Object?> get props => [origin, recurrence, nextDueDate, model];
}

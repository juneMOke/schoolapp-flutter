import 'package:equatable/equatable.dart';

/// Le rythme d'une dépense récurrente (contrat §10.2).
enum ExpenseRecurrenceFrequency {
  monthly('MONTHLY', 1),
  quarterly('QUARTERLY', 3);

  const ExpenseRecurrenceFrequency(this.wireValue, this.months);

  final String wireValue;

  /// L'écart entre deux échéances.
  final int months;

  static ExpenseRecurrenceFrequency? fromWire(String? raw) =>
      values.where((f) => f.wireValue == raw?.trim().toUpperCase()).firstOrNull;
}

/// L'état d'une série, porté par sa dépense d'origine seule — telle que le
/// serveur la dit, plus les gestes de ce poste qu'il n'a pas encore accusés.
class ExpenseRecurrence extends Equatable {
  final ExpenseRecurrenceFrequency frequency;

  /// La plus ancienne échéance à traiter, selon le serveur ; `null` quand la
  /// série est arrêtée ou n'a plus aucune dépense en vigueur.
  final DateTime? nextDueDate;
  final DateTime? stoppedAt;

  /// Les échéances sautées ici, en attente d'accusé.
  final Set<DateTime> pendingSkips;

  /// Arrêtée ici, en attente d'accusé.
  final bool stopPending;

  const ExpenseRecurrence({
    required this.frequency,
    this.nextDueDate,
    this.stoppedAt,
    this.pendingSkips = const {},
    this.stopPending = false,
  });

  bool get isStopped => stoppedAt != null || stopPending;

  @override
  List<Object?> get props => [
    frequency,
    nextDueDate,
    stoppedAt,
    pendingSkips,
    stopPending,
  ];
}

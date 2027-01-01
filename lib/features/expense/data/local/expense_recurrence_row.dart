import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_recurrence.dart';

/// Les colonnes de récurrence d'une ligne de `expenses` (v212, contrat
/// §10.2). Le serveur attribue le lien et l'état de la série ; le poste garde
/// à part ce qu'il a demandé et qui n'est pas encore accusé.
class ExpenseRecurrenceRow {
  final String? id;

  /// `YYYY-MM-DD`.
  final String? dueDate;

  /// Sur l'origine seulement.
  final String? frequency;
  final String? nextDueDate;
  final String? stoppedAt;

  /// La case « se répète », tant que le serveur n'a pas ouvert la série.
  final String? wanted;

  /// Les échéances sautées ici, séparées par des virgules.
  final String? skipsPending;
  final bool stopPending;

  /// Le delta parle-t-il de récurrence ? Un serveur d'avant n'efface rien.
  final bool carried;

  /// La correction sort la dépense de la série que le serveur lui refuse.
  final bool detached;

  const ExpenseRecurrenceRow({
    this.id,
    this.dueDate,
    this.frequency,
    this.nextDueDate,
    this.stoppedAt,
    this.wanted,
    this.skipsPending,
    this.stopPending = false,
    this.carried = false,
    this.detached = false,
  });

  static const ExpenseRecurrenceRow none = ExpenseRecurrenceRow();

  /// Une dépense neuve : la case, ou l'échéance qu'elle prépare.
  factory ExpenseRecurrenceRow.forCreation({
    ExpenseRecurrenceFrequency? frequency,
    String? id,
    DateTime? dueDate,
  }) => id == null || dueDate == null
      ? ExpenseRecurrenceRow(wanted: frequency?.wireValue)
      : ExpenseRecurrenceRow(id: id, dueDate: ExpenseDay.format(dueDate));

  factory ExpenseRecurrenceRow.fromMap(Map<String, Object?> map) =>
      ExpenseRecurrenceRow(
        id: map['recurrence_id'] as String?,
        dueDate: map['recurrence_due_date'] as String?,
        frequency: map['recurrence_frequency'] as String?,
        nextDueDate: map['recurrence_next_due_date'] as String?,
        stoppedAt: map['recurrence_stopped_at'] as String?,
        wanted: map['recurrence_wanted'] as String?,
        skipsPending: map['recurrence_skips_pending'] as String?,
        stopPending:
            ((map['recurrence_stop_pending'] as num?)?.toInt() ?? 0) != 0,
      );

  /// Lecture du delta : ne lève jamais, une forme inattendue se lit absente.
  factory ExpenseRecurrenceRow.fromWire(Map<Object?, Object?> raw) {
    String? day(Object? value) {
      final parsed = value is String ? ExpenseDay.tryParse(value.trim()) : null;
      return parsed == null ? null : ExpenseDay.format(parsed);
    }

    String? text(Object? value) =>
        value is String && value.trim().isNotEmpty ? value.trim() : null;

    final series = raw['recurrence'];
    final of = series is Map ? series : const <Object?, Object?>{};
    return ExpenseRecurrenceRow(
      carried: raw.containsKey('recurrenceId'),
      id: text(raw['recurrenceId']),
      dueDate: day(raw['recurrenceDueDate']),
      frequency: text(of['frequency']),
      nextDueDate: day(of['nextDueDate']),
      stoppedAt: DateTime.tryParse(
        text(of['stoppedAt']) ?? '',
      )?.toUtc().toIso8601String(),
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'recurrence_id': id,
    'recurrence_due_date': dueDate,
    'recurrence_frequency': frequency,
    'recurrence_next_due_date': nextDueDate,
    'recurrence_stopped_at': stoppedAt,
    'recurrence_wanted': wanted,
    'recurrence_skips_pending': skipsPending,
    'recurrence_stop_pending': stopPending ? 1 : 0,
  };

  /// Ce qu'un delta réécrit : jamais ce qui attend sur le poste. Sorti de la
  /// série par le serveur, le lien s'efface (`null` explicite).
  Map<String, Object?> toServerMap() => !carried
      ? const {}
      : <String, Object?>{
          'recurrence_id': id,
          'recurrence_due_date': dueDate,
          'recurrence_frequency': frequency,
          'recurrence_next_due_date': nextDueDate,
          'recurrence_stopped_at': stoppedAt,
        };

  /// Ce qu'une saisie réécrit : la case, et le lien si elle l'abandonne. Le
  /// reste est au serveur, un accusé a pu le poser depuis la lecture.
  Map<String, Object?> toLocalWriteMap() => <String, Object?>{
    'recurrence_wanted': wanted,
    if (detached) ...{'recurrence_id': null, 'recurrence_due_date': null},
  };

  /// La ligne après une saisie. [refused] : le serveur a refusé la dépense
  /// pour sa série ; corrigée, elle repart hors d'elle.
  ExpenseRecurrenceRow edited({String? wanted, bool refused = false}) =>
      ExpenseRecurrenceRow(
        id: refused ? null : id,
        dueDate: refused ? null : dueDate,
        frequency: frequency,
        nextDueDate: nextDueDate,
        stoppedAt: stoppedAt,
        wanted: wanted,
        skipsPending: skipsPending,
        stopPending: stopPending,
        detached: refused,
      );

  DateTime? get dueDay => ExpenseDay.tryParse(dueDate);

  ExpenseRecurrenceFrequency? get wantedFrequency =>
      ExpenseRecurrenceFrequency.fromWire(wanted);

  Set<DateTime> get skippedDays => {
    for (final day in (skipsPending ?? '').split(','))
      ?ExpenseDay.tryParse(day),
  };

  ExpenseRecurrence? get series {
    final rhythm = ExpenseRecurrenceFrequency.fromWire(frequency);
    if (rhythm == null) return null;
    final stopped = stoppedAt;
    return ExpenseRecurrence(
      frequency: rhythm,
      nextDueDate: ExpenseDay.tryParse(nextDueDate),
      stoppedAt: stopped == null ? null : DateTime.tryParse(stopped)?.toUtc(),
      pendingSkips: skippedDays,
      stopPending: stopPending,
    );
  }
}

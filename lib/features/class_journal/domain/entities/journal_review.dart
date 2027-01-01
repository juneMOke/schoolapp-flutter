import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_fill_rule.dart';

/// Une réponse de l'enseignant à une remarque.
class ReviewReply extends Equatable {
  final String id;
  final String text;
  final DateTime at;
  final RecordSyncState syncState;

  const ReviewReply({
    required this.id,
    required this.text,
    required this.at,
    this.syncState = RecordSyncState.synced,
  });

  @override
  List<Object?> get props => [id, text, at, syncState];
}

/// Une remarque de la direction, sur une séance ou sur la journée.
class ReviewRemark extends Equatable {
  final String id;
  final DateTime day;
  final String? coursId;
  final String? timeSlotId;
  final String text;
  final String? by;
  final DateTime at;
  final bool read;
  final List<ReviewReply> replies;

  const ReviewRemark({
    required this.id,
    required this.day,
    required this.text,
    required this.at,
    this.coursId,
    this.timeSlotId,
    this.by,
    this.read = false,
    this.replies = const [],
  });

  bool get onWholeDay => timeSlotId == null;

  @override
  List<Object?> get props => [
    id,
    day,
    coursId,
    timeSlotId,
    text,
    by,
    at,
    read,
    replies,
  ];
}

/// Une séance rappelée, et ce que la tablette en a écrit.
class RemindedSession extends Equatable {
  final String coursId;
  final String timeSlotId;
  final DateTime day;
  final JournalFields fields;

  const RemindedSession({
    required this.coursId,
    required this.timeSlotId,
    required this.day,
    this.fields = JournalFields.empty,
  });

  @override
  List<Object?> get props => [coursId, timeSlotId, day, fields];
}

/// La direction demande de compléter des séances.
class ReviewReminder extends Equatable {
  final String id;
  final String text;
  final String? by;
  final DateTime at;
  final List<RemindedSession> sessions;

  const ReviewReminder({
    required this.id,
    required this.text,
    required this.at,
    this.by,
    this.sessions = const [],
  });

  /// Ce qui manque encore ; rien : le rappel a fait son temps.
  List<RemindedSession> left(JournalFillRule rule) => [
    for (final s in sessions)
      if (rule.missing(s.fields, date: s.day).isNotEmpty) s,
  ];

  @override
  List<Object?> get props => [id, text, by, at, sessions];
}

/// Ce que la direction a dit du journal, lu sur la tablette.
class JournalReview extends Equatable {
  /// Qui a visé, et quand, par jour.
  final Map<DateTime, ({String? by, DateTime at})> visas;
  final List<ReviewRemark> remarks;

  /// Le plus récent d'abord.
  final List<ReviewReminder> reminders;

  const JournalReview({
    this.visas = const {},
    this.remarks = const [],
    this.reminders = const [],
  });

  static const empty = JournalReview();

  List<ReviewRemark> onDay(DateTime day) => [
    for (final r in remarks)
      if (r.onWholeDay && r.day == day) r,
  ];

  List<ReviewRemark> onLine(JournalLine line, DateTime day) => [
    for (final r in remarks)
      if (!r.onWholeDay &&
          r.day == day &&
          r.timeSlotId == line.timeSlotId &&
          r.coursId == line.coursId)
        r,
  ];

  bool hasUnread(DateTime day) => remarks.any((r) => !r.read && r.day == day);

  /// Les jours où une remarque attend d'être lue, le plus ancien d'abord.
  List<DateTime> get unreadDays => {
    for (final r in remarks)
      if (!r.read) r.day,
  }.toList()..sort();

  /// Une journée visée ne se modifie plus ; une séance qui y manque, si.
  bool locks(JournalLine line, DateTime day) =>
      line.isFilled && visas.containsKey(day);

  /// Le rappel encore utile, et ses séances à remplir.
  (ReviewReminder, List<RemindedSession>)? pending(JournalFillRule rule) {
    for (final reminder in reminders) {
      final left = reminder.left(rule);
      if (left.isNotEmpty) return (reminder, left);
    }
    return null;
  }

  @override
  List<Object?> get props => [visas, remarks, reminders];
}

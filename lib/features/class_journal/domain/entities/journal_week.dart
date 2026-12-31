import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day.dart';

/// Six pages du journal, du lundi au samedi.
class JournalWeek extends Equatable {
  /// Le lundi (minuit, heure locale).
  final DateTime monday;
  final List<JournalDay> days;

  /// Le professeur a au moins une séance à l'emploi du temps ou au journal.
  final bool hasCourses;

  const JournalWeek({
    required this.monday,
    required this.days,
    this.hasCourses = true,
  });

  /// La page de [date] ; un dimanche n'en a pas.
  JournalDay? dayOf(DateTime date) =>
      days.where((d) => d.date == date).firstOrNull;

  @override
  List<Object?> get props => [monday, days, hasCourses];
}

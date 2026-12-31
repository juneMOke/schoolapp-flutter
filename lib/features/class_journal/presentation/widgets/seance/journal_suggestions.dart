import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les formules proposées sous l'évaluation et l'observation.
abstract final class JournalSuggestions {
  static List<String> of(AppLocalizations l10n, JournalField field) =>
      switch (field) {
        JournalField.evaluation => [
          l10n.crsJnSuggestExercises,
          l10n.crsJnSuggestOral,
          l10n.crsJnSuggestHomework,
          l10n.crsJnSuggestGroup,
        ],
        JournalField.observation => [
          l10n.crsJnSuggestReached,
          l10n.crsJnSuggestRemedial,
          l10n.crsJnSuggestShort,
          l10n.crsJnSuggestActive,
        ],
        _ => const [],
      };

  /// [suggestion] à la suite de [text], une seule fois.
  static String add(String text, String suggestion) {
    final current = text.trim();
    if (current.toLowerCase().contains(suggestion.toLowerCase())) return text;
    if (current.isEmpty) return suggestion;
    final glue = current.endsWith('.') ? ' ' : ', ';
    final next = glue == ' '
        ? suggestion
        : '${suggestion[0].toLowerCase()}${suggestion.substring(1)}';
    return '$current$glue$next';
  }
}

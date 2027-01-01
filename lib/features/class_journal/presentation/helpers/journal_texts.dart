import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_class_tones.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_fill_rule.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_display.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les libellés d'une séance dans « Mon journal ».
abstract final class JournalTexts {
  static String course(AppLocalizations l10n, JournalLine line) =>
      line.classroomLabel.isEmpty
      ? line.subjectLabel
      : l10n.crsJnCourse(line.subjectLabel, line.classroomLabel);

  static String classAndRoom(JournalLine line) => [
    line.classroomLabel,
    ?line.room,
  ].where((t) => t.trim().isNotEmpty).join(' · ');

  /// « 09:10 à 10:00 » ; `null` pour un créneau disparu de la grille.
  static String? range(AppLocalizations l10n, JournalLine line) =>
      switch (line.slot) {
        final slot? => l10n.crsJnRange(
          journalHhmm(slot.startTime),
          journalHhmm(slot.endTime),
        ),
        null => null,
      };

  static String start(AppLocalizations l10n, JournalLine line) =>
      switch (line.slot) {
        final slot? => journalHhmm(slot.startTime),
        null => l10n.journalEmptyCell,
      };

  /// La première ligne du contenu : la leçon, telle que la ligne la nomme.
  static String? lesson(JournalLine line) {
    final contenu = line.entry?.fields.contenu.trim() ?? '';
    return contenu.isEmpty ? null : contenu.split('\n').first.trim();
  }

  static String chapter(AppLocalizations l10n, JournalChapterTag tag) =>
      switch ((tag.lesson, tag.seanceNo)) {
        (final l?, _) => l10n.crsJnChapterLessonOf(tag.number, l.rank, l.count),
        (_, final n?) => l10n.crsJnChapterLesson(tag.number, n),
        _ => l10n.crsJnChapter(tag.number),
      };

  /// « Il manque l'objectif et le contenu. »
  static String missing(
    AppLocalizations l10n,
    Set<JournalRequirement> missing,
  ) {
    final names = [
      for (final m in missing)
        switch (m) {
          JournalRequirement.objectif => l10n.crsJnTheObjective,
          JournalRequirement.contenu => l10n.crsJnTheContent,
          JournalRequirement.evaluation => l10n.crsJnTheEvaluation,
        },
    ];
    return l10n.crsJnMissing(
      names.length < 2
          ? names.join()
          : l10n.crsNwAnd(names.take(names.length - 1).join(', '), names.last),
    );
  }

  static Color tone(JournalLine line) =>
      CoursClassTones.forIndex(line.classRank).accent;
}

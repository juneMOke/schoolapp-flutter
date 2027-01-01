import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'icône et les mots d'un type de bloc.
abstract final class LessonBlockVisual {
  static IconData icon(LessonBlockType type) => switch (type) {
    LessonBlockType.title => Icons.title_rounded,
    LessonBlockType.paragraph => Icons.notes_rounded,
    LessonBlockType.list => Icons.format_list_bulleted_rounded,
    LessonBlockType.keyPoint => Icons.push_pin_outlined,
    LessonBlockType.example => Icons.edit_outlined,
    LessonBlockType.situation => Icons.chat_bubble_outline_rounded,
    LessonBlockType.exercise => Icons.quiz_outlined,
  };

  static String label(AppLocalizations l10n, LessonBlockType type) =>
      switch (type) {
        LessonBlockType.title => l10n.blocTypeTitre,
        LessonBlockType.paragraph => l10n.blocTypeParagraphe,
        LessonBlockType.list => l10n.blocTypeListe,
        LessonBlockType.keyPoint => l10n.blocTypeEncadre,
        LessonBlockType.example => l10n.blocTypeExemple,
        LessonBlockType.situation => l10n.crsChBlockSituation,
        LessonBlockType.exercise => l10n.crsChBlockExercise,
      };

  static String hint(AppLocalizations l10n, LessonBlockType type) =>
      switch (type) {
        LessonBlockType.title => l10n.blocHintTitre,
        LessonBlockType.paragraph => l10n.blocHintParagraphe,
        LessonBlockType.list => l10n.blocHintListe,
        LessonBlockType.keyPoint => l10n.blocHintEncadre,
        LessonBlockType.example => l10n.blocHintExemple,
        LessonBlockType.situation => l10n.crsChHintSituation,
        LessonBlockType.exercise => l10n.crsChHintExercise,
      };
}

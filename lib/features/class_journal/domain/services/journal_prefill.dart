import 'package:school_app_flutter/features/class_journal/domain/entities/journal_entry.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day_sources.dart';

/// Ce que le journal reprend du programme : il n'invente pas le contenu
/// pédagogique, il le recopie du chapitre — librement ajustable ensuite.
abstract final class JournalPrefill {
  /// [current] avec objectif, contenu, stratégie et ressources repris de
  /// [chapitre] (ressources chargées). La C.B, l'évaluation et l'observation
  /// ne viennent pas du chapitre : elles restent celles de [current].
  ///
  /// Avec une [lesson], le contenu est la sienne, et son objectif passe avant
  /// ceux du chapitre.
  static JournalFields fromChapitre(
    Chapitre chapitre, {
    JournalLessonRef? lesson,
    JournalFields current = JournalFields.empty,
  }) {
    final objectifs = chapitre.objectifs;
    final objectif = objectifs
        .where((o) => !o.atteint)
        .followedBy(objectifs)
        .firstOrNull;
    return current.copyWith(
      objectif: _fit(lesson?.goal ?? objectif?.texte ?? ''),
      contenu: _fit(lesson == null ? chapitre.titre : _plain(lesson.title)),
      strategie: _fit(chapitre.strategies.join(', ')),
      ressources: _fit(chapitre.ressources.map((r) => r.nom).join(' ; ')),
    );
  }

  /// Une fraction s'écrit `[[1/2]]` dans une leçon, « 1/2 » dans le journal.
  static String _plain(String text) =>
      text.replaceAll('[[', '').replaceAll(']]', '');

  static String _fit(String text) => text.length <= JournalFields.maxLength
      ? text
      : text.substring(0, JournalFields.maxLength);

  /// La C.B à proposer sur une séance vierge : la dernière saisie pour ce
  /// cours (date, puis rang du créneau), vide s'il n'y en a pas.
  static String lastCb(
    Iterable<JournalEntry> entriesOfCours, {
    required Map<String, int> slotOrder,
  }) {
    JournalEntry? last;
    for (final e in entriesOfCours) {
      if (e.fields.cb.trim().isEmpty) continue;
      if (last == null || _isAfter(e, last, slotOrder)) last = e;
    }
    return last?.fields.cb ?? '';
  }

  static bool _isAfter(
    JournalEntry a,
    JournalEntry b,
    Map<String, int> slotOrder,
  ) {
    final byDate = a.date.compareTo(b.date);
    if (byDate != 0) return byDate > 0;
    return (slotOrder[a.timeSlotId] ?? JournalLine.unknownSlotOrder) >
        (slotOrder[b.timeSlotId] ?? JournalLine.unknownSlotOrder);
  }
}

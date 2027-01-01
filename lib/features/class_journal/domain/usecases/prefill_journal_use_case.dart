import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_prefill.dart';
import 'package:school_app_flutter/features/class_journal/domain/usecases/journal_entry_use_cases.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day_sources.dart';

/// Une séance vierge remplie depuis un chapitre de Mes cours : objectif,
/// contenu, stratégies et ressources, avec la dernière compétence de base
/// écrite pour ce cours. `null` si le chapitre n'est plus lisible.
class PrefillJournalUseCase {
  final LoadJournalFormSeedUseCase _seed;
  final LoadJournalChapterUseCase _chapter;

  const PrefillJournalUseCase({
    required LoadJournalFormSeedUseCase seed,
    required LoadJournalChapterUseCase chapter,
  }) : _seed = seed,
       _chapter = chapter;

  Future<JournalFields?> call(
    String coursId,
    String chapitreId, {
    required Map<String, int> slotOrder,
    JournalLessonRef? lesson,
    JournalFields? current,
  }) async {
    final chapitre = await _chapter(chapitreId);
    if (chapitre == null) return null;
    final kept =
        current ??
        JournalFields(cb: (await _seed(coursId, slotOrder: slotOrder)).lastCb);
    return JournalPrefill.fromChapitre(chapitre, lesson: lesson, current: kept);
  }

  /// Les chapitres du cours, dans l'ordre du programme.
  Future<List<Chapitre>> chapters(
    String coursId, {
    required Map<String, int> slotOrder,
  }) async => (await _seed(coursId, slotOrder: slotOrder)).chapters;
}

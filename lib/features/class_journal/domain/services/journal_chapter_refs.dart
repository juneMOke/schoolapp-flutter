import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_enums.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day_sources.dart';
import 'package:school_app_flutter/features/course_programme/domain/repositories/programme_repository.dart';

/// Ce que le journal lit du programme d'un cours.
typedef JournalProgramme = ({
  Map<String, JournalChapterRef> chapters,
  JournalChapterRef? planned,
});

/// Les chapitres de cours, tels qu'une étiquette les montre : leur numéro est
/// leur rang dans le programme du cours. Un programme illisible n'en donne
/// aucun — la séance se lit sans étiquette.
///
/// Les programmes se lisent en parallèle. Avec [remember], chacun n'est lu
/// qu'une fois : c'est la lecture en ligne de la direction, qu'une navigation
/// jour par jour referait sinon à chaque page.
class JournalChapterRefs {
  final ProgrammeRepository _programme;
  final bool remember;
  final Map<String, JournalProgramme> _known = {};

  JournalChapterRefs(this._programme, {this.remember = false});

  /// Le programme des cours [coursIds], par cours. Seule une lecture réussie
  /// est retenue : une panne passagère se relit à la page suivante.
  Future<Map<String, JournalProgramme>> of(Set<String> coursIds) async {
    final missing = coursIds.where((c) => !_known.containsKey(c)).toList();
    final read = await Future.wait(missing.map(_read));
    final programmes = {for (final c in coursIds) c: ?_known[c]};
    for (final (i, coursId) in missing.indexed) {
      final programme = read[i];
      if (programme == null) continue;
      programmes[coursId] = programme;
      if (remember) _known[coursId] = programme;
    }
    return programmes;
  }

  Future<JournalProgramme?> _read(
    String coursId,
  ) async => (await _programme.loadProgramme(coursId)).fold((_) => null, (p) {
    final chapters = [for (final row in p.chapitres) row.chapitre];
    final refs = {
      for (final (i, c) in chapters.indexed)
        c.id: JournalChapterRef(id: c.id, number: i + 1, title: c.titre),
    };
    final next =
        chapters.where((c) => c.statut == ChapitreStatut.enCours).firstOrNull ??
        chapters.where((c) => c.statut == ChapitreStatut.planifie).firstOrNull;
    return (chapters: refs, planned: refs[next?.id]);
  });
}

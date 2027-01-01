import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/evaluation_row.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/note_evaluation_row.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/sujet/sujet_codecs.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_marks.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/classes/data/datasources/offline/classroom_local_data_source.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// L'état d'une évaluation à partir de ses lignes locales : fiche (geste en
/// attente compris), notes de la classe actuelle, publications.
class TrackedEvaluationReader {
  final Database _db;
  final AcademicsLocalDataSource _academics;
  final ClassroomLocalDataSource _classrooms;

  const TrackedEvaluationReader(
    this._db, {
    required AcademicsLocalDataSource academics,
    required ClassroomLocalDataSource classrooms,
  }) : _academics = academics,
       _classrooms = classrooms;

  Future<List<TrackedEvaluation>> ofCourse(
    List<EvaluationRow> rows, {
    required String classroomId,
    bool stopped = false,
  }) async {
    if (rows.isEmpty) return const [];
    final ids = [for (final r in rows) r.id];
    // Les notes refusées par le serveur n'y sont pas : elles restent à saisir.
    final notes = await _academics.getNotesForEvaluations(ids);
    final students = {
      for (final m in await _classrooms.getRoster(classroomId)) m.studentId,
    };
    final extras = {
      for (final r in await _db.query(
        AcademicsLocalDataSource.evaluationTable,
        columns: ['id', 'duree_minutes', 'publication_json'],
        where: 'id IN (${List.filled(ids.length, '?').join(', ')})',
        whereArgs: ids,
      ))
        r['id']! as String: r,
    };
    return [
      for (final row in rows)
        TrackedEvaluation(
          id: row.id,
          coursId: row.coursId,
          type: TypeEvaluationX.fromApiValue(row.type),
          titre: row.titre,
          date: _instant(row.evalDate)!,
          maxPoints: row.maxPoints,
          poids: row.poids,
          sousPeriodeId: row.sousPeriodeId,
          periodeScolaireId: row.periodeScolaireId,
          chapitreIds: row.chapitreIds,
          dureeMinutes: (extras[row.id]?['duree_minutes'] as num?)?.toInt(),
          brouillon: row.brouillon,
          annonceLe: _instant(row.annonceLe),
          sourceEvaluationId: row.sourceEvaluationId,
          variante: row.variante,
          publications: SujetCodecs.publicationsFromJson(
            SujetCodecs.decodeColumn(extras[row.id]?['publication_json']),
          ),
          rejectionCode: row.syncState == SyncState.syncError
              ? row.rejectionCode ?? 'REJECTED'
              : null,
          cadreRejectionCode: row.cadreRejectionCode,
          annonceRejectionCode: row.annonceRejectionCode,
          coursArrete: stopped,
          direction: row.direction,
          statuts: {
            for (final n in notes[row.id] ?? const <NoteEvaluationRow>[])
              n.studentId: StatutNoteX.fromApiValue(n.statut),
          },
          marks: EvaluationMarks.of(
            [
              for (final n in notes[row.id] ?? const <NoteEvaluationRow>[])
                (
                  studentId: n.studentId,
                  statut: StatutNoteX.fromApiValue(n.statut),
                  points: n.pointsObtenus,
                ),
            ],
            students: students,
            maxPoints: row.maxPoints,
          ),
        ),
    ];
  }

  static DateTime? _instant(int? ms) =>
      ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}

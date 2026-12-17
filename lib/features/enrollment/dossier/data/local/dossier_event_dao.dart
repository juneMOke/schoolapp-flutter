import 'dart:convert';

import 'package:school_app_flutter/features/enrollment/dossier/data/sync/dossier_event_dto.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Une ligne du journal relue en base.
class DossierEventRow {
  final String id;
  final String kind;
  final List<String> sections;
  final List<String> missing;
  final String occurredAt;
  final String? authorId;
  final String? authorName;

  const DossierEventRow({
    required this.id,
    required this.kind,
    required this.sections,
    required this.missing,
    required this.occurredAt,
    this.authorId,
    this.authorName,
  });
}

/// La copie locale du journal du dossier (`enrollment_dossier_events`).
///
/// Le serveur n'ajoute que des lignes : la descente les recopie en REPLACE
/// sur l'id, rejouer une page ne change rien.
class DossierEventDao {
  final Database _db;

  const DossierEventDao(this._db);

  static const String table = 'enrollment_dossier_events';

  Future<int> applyPulled(List<DossierEventDto> items) async {
    if (items.isEmpty) return 0;
    final batch = _db.batch();
    for (final e in items) {
      batch.insert(table, {
        'id': e.id,
        'enrollment_id': e.enrollmentId,
        'student_id': e.studentId,
        'academic_year_id': e.academicYearId,
        'kind': e.kind,
        'sections': jsonEncode(e.sections),
        'missing': jsonEncode(e.missing),
        'occurred_at': e.occurredAt,
        'author_id': e.author?.id,
        'author_name': e.author?.name,
        'server_updated_at': e.serverUpdatedAt,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
    return items.length;
  }

  Future<List<DossierEventRow>> eventsOf(String enrollmentId) async {
    final rows = await _db.query(
      table,
      where: 'enrollment_id = ?',
      whereArgs: [enrollmentId],
      orderBy: 'occurred_at DESC, id',
    );
    return [
      for (final r in rows)
        DossierEventRow(
          id: r['id']! as String,
          kind: r['kind']! as String,
          sections: _codes(r['sections']),
          missing: _codes(r['missing']),
          occurredAt: r['occurred_at']! as String,
          authorId: r['author_id'] as String?,
          authorName: r['author_name'] as String?,
        ),
    ];
  }

  static List<String> _codes(Object? stored) {
    if (stored is! String || stored.isEmpty) return const [];
    try {
      final raw = jsonDecode(stored);
      return raw is List
          ? [
              for (final c in raw)
                if (c is String) c,
            ]
          : const [];
    } on FormatException {
      return const [];
    }
  }
}

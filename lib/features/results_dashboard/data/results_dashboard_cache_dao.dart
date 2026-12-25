import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

/// Une réponse gardée, son `ETag` et l'heure où le serveur l'a donnée.
typedef ResultsCachedPayload = ({
  Map<String, dynamic> payload,
  String? etag,
  DateTime fetchedAt,
});

/// Ce qu'une copie garde : la page, ou le remplissage des notes.
enum ResultsCachedView {
  dashboard(''),
  filling('remplissage|');

  const ResultsCachedView(this.prefix);

  /// Vide pour la page : les copies d'avant la v2 restent lisibles.
  final String prefix;
}

/// Les copies (`results_dashboard_cache`), par année, vue et question.
class ResultsDashboardCacheDao {
  static const String _table = 'results_dashboard_cache';

  /// Les questions gardées au plus : chaque réponse pèse quelques dizaines de
  /// Ko, et une direction ne revient pas sur cent périmètres.
  static const int keep = 60;

  final Database _db;

  const ResultsDashboardCacheDao(this._db);

  /// La clé d'une question : la cible et le périmètre, jamais décodés.
  static String keyOf(
    ResultsQuestion question, [
    ResultsCachedView view = ResultsCachedView.dashboard,
  ]) =>
      view.prefix +
      [
        question.cibleKey ?? '',
        question.scope.wire,
        question.scopeId ?? '',
      ].join('|');

  Future<void> write({
    required String academicYearId,
    required ResultsQuestion question,
    ResultsCachedView view = ResultsCachedView.dashboard,
    required Map<String, dynamic> payload,
    required String? etag,
    required DateTime fetchedAt,
  }) async {
    await _db.insert(_table, {
      'academic_year_id': academicYearId,
      'question_key': keyOf(question, view),
      'etag': etag,
      'payload': jsonEncode(payload),
      'fetched_at': fetchedAt.millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await _db.rawDelete(
      'DELETE FROM $_table WHERE rowid NOT IN '
      '(SELECT rowid FROM $_table ORDER BY fetched_at DESC LIMIT ?)',
      [keep],
    );
  }

  /// `null` sans copie — ou avec une copie illisible, qui ne vaut pas mieux.
  Future<ResultsCachedPayload?> read({
    required String academicYearId,
    required ResultsQuestion question,
    ResultsCachedView view = ResultsCachedView.dashboard,
  }) async {
    final rows = await _db.query(
      _table,
      columns: const ['payload', 'etag', 'fetched_at'],
      where: 'academic_year_id = ? AND question_key = ?',
      whereArgs: [academicYearId, keyOf(question, view)],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first['payload'] as String);
    if (decoded is! Map<String, dynamic>) return null;
    return (
      payload: decoded,
      etag: rows.first['etag'] as String?,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(
        rows.first['fetched_at'] as int,
      ),
    );
  }

  /// Rafraîchit l'heure d'une copie confirmée par un `304`.
  Future<void> touch({
    required String academicYearId,
    required ResultsQuestion question,
    ResultsCachedView view = ResultsCachedView.dashboard,
    required DateTime fetchedAt,
  }) => _db.update(
    _table,
    {'fetched_at': fetchedAt.millisecondsSinceEpoch},
    where: 'academic_year_id = ? AND question_key = ?',
    whereArgs: [academicYearId, keyOf(question, view)],
  );
}

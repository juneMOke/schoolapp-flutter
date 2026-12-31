import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_gesture.dart';

/// Accès sqflite aux gestes d'une évaluation (fiche, annonce).
///
/// Un geste n'écrase pas les valeurs du serveur : il est gardé à côté
/// (`<geste>_pending`, JSON) et `EvaluationRow` le lit par-dessus. Un refus
/// l'efface et les vraies valeurs reviennent ; une descente peut écrire les
/// siennes à tout moment sans faire disparaître une modification en attente.
class EvaluationGestureLocalDataSource {
  final Database _db;

  const EvaluationGestureLocalDataSource(this._db);

  static const String _table = 'evaluation';

  /// Garde le geste et enfile son envoi, dans une transaction. Horloge
  /// monotone : une montre qui recule ne fait pas perdre le dernier geste.
  /// Rend `false` si l'évaluation n'existe pas (rien n'est écrit).
  Future<bool> save({
    required EvaluationGesture gesture,
    required String evaluationId,
    required Map<String, dynamic> values,
    required int now,
    required OutboxEntry Function(int clientUpdatedAt) buildOutboxEntry,
  }) => _db.transaction((txn) async {
    final clock = '${gesture.column}_updated_at';
    final rows = await txn.query(
      _table,
      columns: [clock],
      where: 'id = ?',
      whereArgs: [evaluationId],
      limit: 1,
    );
    if (rows.isEmpty) return false;
    final previous = (rows.single[clock] as num?)?.toInt();
    final clientUpdatedAt = previous != null && previous >= now
        ? previous + 1
        : now;
    await txn.update(
      _table,
      {
        '${gesture.column}_pending': jsonEncode(values),
        clock: clientUpdatedAt,
        '${gesture.column}_rejection_code': null,
      },
      where: 'id = ?',
      whereArgs: [evaluationId],
    );
    await OutboxDao(txn).enqueue(buildOutboxEntry(clientUpdatedAt));
    return true;
  });

  /// L'envoi de [pushedUpdatedAt] a eu sa réponse : les valeurs du serveur
  /// (déjà écrites) prennent la place du geste. Un geste refait pendant
  /// l'envoi reste en attente. [rejectionCode] : refus définitif.
  Future<void> settle({
    required EvaluationGesture gesture,
    required String evaluationId,
    required int pushedUpdatedAt,
    String? rejectionCode,
  }) async {
    await _db.update(
      _table,
      {
        '${gesture.column}_pending': null,
        '${gesture.column}_rejection_code': rejectionCode,
      },
      where: 'id = ? AND ${gesture.column}_updated_at = ?',
      whereArgs: [evaluationId, pushedUpdatedAt],
    );
  }

  /// « J'ai compris » : le motif s'efface, et l'envoi refusé quitte la file.
  /// Sinon l'application resterait « en conflit » sans rien à y faire.
  Future<void> dismissRefusal(EvaluationGesture gesture, String evaluationId) =>
      _db.transaction((txn) async {
        await txn.update(
          _table,
          {'${gesture.column}_rejection_code': null},
          where: 'id = ?',
          whereArgs: [evaluationId],
        );
        await OutboxDao(txn).deleteRefused(gesture.outboxId(evaluationId));
      });

  /// Reprend l'horloge du serveur ([clientUpdatedAt]) sans jamais reculer :
  /// le prochain geste d'ici doit passer après celui d'une autre tablette.
  Future<void> applyPulledClock(
    DatabaseExecutor executor, {
    required EvaluationGesture gesture,
    required String evaluationId,
    required int? clientUpdatedAt,
  }) async {
    if (clientUpdatedAt == null) return;
    final clock = '${gesture.column}_updated_at';
    await executor.update(
      _table,
      {clock: clientUpdatedAt},
      where:
          'id = ? AND ${gesture.column}_pending IS NULL '
          'AND ($clock IS NULL OR $clock < ?)',
      whereArgs: [evaluationId, clientUpdatedAt],
    );
  }
}

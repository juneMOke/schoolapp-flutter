import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Clés de routage des deux flux du suivi, côté client. Le curseur est scopé
/// par école et par année (`<clé>@<école>@<année>`).
const String kRecoveryMarksResource = 'recovery_marks';
const String kPaymentPromisesResource = 'payment_promises';

/// Ce que les deux accès locaux du suivi partagent.
abstract final class FollowUpSyncSupport {
  /// Un autre geste de la même ligne attend-il encore l'envoi ? Tant que oui,
  /// la ligne reste « en attente » : le dernier accusé dira l'état final.
  static Future<bool> hasOtherPending(
    DatabaseExecutor db, {
    required String aggregateType,
    required String aggregateId,
    required String entryId,
  }) async {
    final rows = await db.query(
      OutboxDao.table,
      columns: ['id'],
      where:
          'aggregate_type = ? AND aggregate_id = ? AND id != ? AND status = ?',
      whereArgs: [
        aggregateType,
        aggregateId,
        entryId,
        OutboxStatus.pending.dbValue,
      ],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Rembobine le flux [resource] : la prochaine descente ramène la ligne du
  /// serveur, celle qu'un geste plus récent ou un refus a laissée en place.
  ///
  /// Nécessaire parce que la ligne locale a été réécrite par le geste : la
  /// version du serveur, déjà descendue avant lui, ne repasserait jamais
  /// sous le curseur.
  static Future<void> rewind(DatabaseExecutor db, String resource) =>
      SyncMetaDao(db).deleteCursorsOf(resource);
}

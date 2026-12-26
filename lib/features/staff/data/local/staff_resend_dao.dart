import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_contract_write_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_document_write_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_member_write_dao.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// « Réessayer » sur un agent : ses envois refusés — fiche, contrats, pièces —
/// repartent tels quels, avec les mêmes identifiants.
///
/// L'entrée d'outbox et la ligne qu'elle porte changent d'état dans la même
/// transaction : une ligne dite « sur la tablette » a toujours son envoi en
/// file. Une ligne refusée dont l'envoi n'existe plus reste refusée.
///
/// Une correction de contrat refusée n'est pas du lot, exprès : son refus a
/// déjà rendu la période d'origine et effacé le remplaçant du poste
/// (`StaffContractSyncDao.rejectCorrection`). La fiche montre le refus sur la
/// période et y rouvre « Corriger » ; la rejouer ici enverrait un remplaçant
/// que plus aucun écran ne montre.
class StaffResendDao {
  final Database _db;

  const StaffResendDao(this._db);

  static const Map<String, String> _tables = {
    StaffMemberWriteDao.aggregateType: StaffMemberWriteDao.table,
    StaffContractWriteDao.contractAggregateType: StaffContractWriteDao.table,
    StaffDocumentWriteDao.aggregateType: StaffDocumentWriteDao.table,
  };

  /// Rend le nombre d'envois remis en file. [withContracts] : faux pour un
  /// compte sans droit sur la paie, qui ne renvoie pas le contrat d'un autre.
  Future<int> resend(
    String staffMemberId, {
    required String schoolId,
    required int nowMs,
    bool withContracts = true,
  }) => _db.transaction((txn) async {
    final outbox = OutboxDao(txn);
    var count = 0;
    for (final MapEntry(key: type, value: table) in _tables.entries) {
      if (!withContracts && table == StaffContractWriteDao.table) continue;
      final entries = await txn.query(
        OutboxDao.table,
        columns: ['id'],
        where:
            'aggregate_type = ? AND aggregate_id = ? AND school_id = ? '
            'AND status = ?',
        whereArgs: [
          type,
          staffMemberId,
          schoolId,
          OutboxStatus.syncError.dbValue,
        ],
      );
      for (final entry in entries) {
        final id = entry['id']! as String;
        if (await outbox.requeue(id) == 0) continue;
        count++;
        await txn.update(
          table,
          {
            'sync_status': RecordSyncState.pending.dbValue,
            'sync_error': null,
            'sync_error_code': null,
            'updated_at': nowMs,
          },
          where: 'id = ? AND sync_status = ?',
          whereArgs: [
            // `STAFF_CONTRACT:<id>` : l'entrée nomme la ligne qu'elle porte.
            id.substring(type.length + 1),
            RecordSyncState.failed.dbValue,
          ],
        );
      }
    }
    return count;
  });
}

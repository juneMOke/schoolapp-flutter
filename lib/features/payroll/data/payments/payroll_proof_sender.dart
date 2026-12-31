import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_read.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_api.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_proof_blobs.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_thread_dao.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_refusal.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_push_failure.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les preuves au moment de l'envoi : relire leurs octets, retirer celles que
/// le serveur refuse. Une preuve ne bloque jamais l'argent qu'elle accompagne.
class PayrollProofSender {
  final Database _db;
  final PayrollProofBlobs _blobs;

  const PayrollProofSender(this._db, this._blobs);

  /// Le refus rangé quand les octets ne sont plus sur la tablette.
  static const String bytesLostCode = 'LOCAL_BYTES_LOST';

  /// Les preuves encore à joindre parmi [ids], dans l'ordre. Lève si le
  /// magasin ne répond pas : l'envoi se rejoue, rien n'est condamné.
  Future<List<PayrollProofFile>> load(List<String> ids) async {
    final files = <PayrollProofFile>[];
    for (final id in ids) {
      final rows = await _db.query(
        PayrollThreadDao.proofsTable,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (rows.isEmpty) continue;
      final proof = PayrollThreadDao.proofOf(rows.single);
      if (proof.isRefused) continue;
      switch (await _blobs.read(id)) {
        case BlobFound(:final blob):
          files.add((
            id: id,
            fileName: proof.fileName,
            contentType: proof.contentType,
            bytes: blob.bytes,
          ));
        case BlobGone():
          await PayrollThreadDao.markProof(
            _db,
            id,
            RecordSyncState.failed,
            code: bytesLostCode,
          );
        case BlobUnavailable():
          throw StateError('Magasin des preuves indisponible');
      }
    }
    return files;
  }

  static Future<void> acknowledge(
    DatabaseExecutor txn,
    List<PayrollProofFile> files,
  ) async {
    for (final file in files) {
      await PayrollThreadDao.markProof(txn, file.id, RecordSyncState.synced);
    }
  }

  /// Le refus vise-t-il une preuve de l'envoi ? Alors elle est retirée — celle
  /// que le serveur nomme, sinon toutes — et `true` dit de repartir sans.
  Future<bool> drop(List<String> ids, StaffPushFailure failure) async {
    if (PayrollPaymentRefusal.effectOf(failure.detailCode) !=
        PayrollRefusalEffect.dropProof) {
      return false;
    }
    final named = failure.details?.text('proofId');
    final targets = [
      for (final id in ids)
        if (named == null || !ids.contains(named) || id == named) id,
    ];
    var dropped = false;
    for (final id in targets) {
      final rows = await _db.query(
        PayrollThreadDao.proofsTable,
        where: 'id = ? AND sync_status = ?',
        whereArgs: [id, RecordSyncState.pending.dbValue],
      );
      if (rows.isEmpty) continue;
      await refuse(id, failure);
      dropped = true;
    }
    return dropped;
  }

  /// Retire une preuve : sa ligne reste pour dire pourquoi, ses octets non.
  Future<void> refuse(String proofId, StaffPushFailure failure) async {
    await PayrollThreadDao.markProof(
      _db,
      proofId,
      RecordSyncState.failed,
      code: failure.storedCode,
      reason: failure.reason,
    );
    await _blobs.delete(proofId);
  }
}

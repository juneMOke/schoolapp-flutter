import 'dart:typed_data';

import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';

/// Les octets des preuves d'accord, dans leur magasin chiffré : `p_` + l'uuid
/// de la preuve.
class PayrollProofBlobs {
  final EncryptedBlobStore _store;

  const PayrollProofBlobs(this._store);

  static String idOf(String proofId) => 'p_$proofId';

  /// Scelle [bytes] ; `false` si rien n'a pu être écrit : l'appelant ne met
  /// alors rien en file.
  Future<bool> write(String proofId, Uint8List bytes) async {
    final id = idOf(proofId);
    final staged = await _store.stage(id: id, bytes: bytes);
    if (staged == null || !await _store.commit(id)) {
      await _store.discard(id);
      return false;
    }
    return true;
  }

  Future<BlobRead> read(String proofId) => _store.read(idOf(proofId));

  Future<void> delete(String proofId) => _store.delete(idOf(proofId));
}

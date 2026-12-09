import 'dart:typed_data';

import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/bulletins/data/local/bulletins_list_cache.dart';
import 'package:sqflite_common/sqlite_api.dart';

export 'package:school_app_flutter/features/bulletins/data/local/bulletins_list_cache.dart'
    show BulletinsCachedList;

/// Un PDF gardé et relu : ses octets vérifiés et son `ETag`.
typedef BulletinsCachedPdf = ({Uint8List bytes, String? etag});

/// La copie locale des bulletins (contrat du 2026-12-08, D4) : les listes en
/// base, les PDF chiffrés dans leur propre magasin.
///
/// Un magasin à part, et non le cache de l'éditique : celui-ci n'est ouvert
/// qu'aux comptes qui ont `editique.read`, et le compte de saisie lit ses
/// bulletins sans ce droit (D1).
///
/// Comme tout cache, il ne lève jamais : une copie qu'on n'a pas su garder ou
/// relire se retélécharge. Les écritures sont sérialisées — deux écritures de
/// la même pièce laisseraient un fichier qui ne décrit pas sa ligne.
class BulletinsLocalStore {
  static const String _pdfs = 'bulletins_pdf_cache';

  final Database _db;
  final BulletinsListCache _lists;
  final EncryptedBlobStore _blobs;
  final IdGenerator _ids;
  final Clock _now;
  final int _budgetBytes;

  Future<void> _pending = Future<void>.value();

  BulletinsLocalStore({
    required Database db,
    required EncryptedBlobStore blobs,
    required IdGenerator ids,
    Clock now = systemClock,
    int budgetBytes = AppConstants.bulletinsCacheBudgetBytes,
  }) : _db = db,
       _lists = BulletinsListCache(db, now: now),
       _blobs = blobs,
       _ids = ids,
       _now = now,
       _budgetBytes = budgetBytes;

  /// La clé d'index du bulletin d'un élève.
  static String eleveKey(String editiqueDocumentId) =>
      'doc:$editiqueDocumentId';

  /// La clé d'index du PDF d'une classe pour une étape ou une période.
  static String classeKey(String classroomId, String cibleId) =>
      'class:$classroomId:$cibleId';

  // ── Listes ─────────────────────────────────────────────────────────────────

  Future<BulletinsCachedList?> readList(String classroomId, String cibleId) =>
      _lists.read(classroomId, cibleId);

  /// Garde la réponse du serveur ; [payload] nul (un `304`) ne fait que
  /// redater la copie en place.
  Future<void> writeList({
    required String classroomId,
    required String cibleId,
    required Object? payload,
    required String? etag,
  }) => _lists.write(
    classroomId: classroomId,
    cibleId: cibleId,
    payload: payload,
    etag: etag,
  );

  // ── PDF ────────────────────────────────────────────────────────────────────

  /// L'`ETag` du PDF gardé sous [key], sans en lire les octets.
  Future<String?> pdfEtag(String key) async {
    try {
      final rows = await _db.query(
        _pdfs,
        columns: const ['etag'],
        where: 'cache_key = ?',
        whereArgs: [key],
        limit: 1,
      );
      return rows.isEmpty ? null : rows.first['etag'] as String?;
    } catch (_) {
      return null;
    }
  }

  /// Vrai si un PDF est gardé sous [key] avec cette empreinte.
  Future<bool> holdsPdf(String key, String sha256) async {
    try {
      final rows = await _db.query(
        _pdfs,
        columns: const ['sha256'],
        where: 'cache_key = ?',
        whereArgs: [key],
        limit: 1,
      );
      return rows.isNotEmpty && rows.first['sha256'] == sha256;
    } catch (_) {
      return false;
    }
  }

  /// Le PDF gardé sous [key], relu et vérifié. Avec [expectedSha256], une
  /// copie d'une autre empreinte (pièce remplacée depuis) n'est pas rendue.
  Future<BulletinsCachedPdf?> readPdf(
    String key, {
    String? expectedSha256,
  }) async {
    try {
      final rows = await _db.query(
        _pdfs,
        where: 'cache_key = ?',
        whereArgs: [key],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      final row = rows.first;
      final sha = row['sha256'] as String;
      if (expectedSha256 != null && expectedSha256 != sha) return null;
      final blobId = row['blob_id'] as String;
      switch (await _blobs.read(blobId)) {
        case BlobFound(:final blob) when blob.sha256Hex == sha:
          await _db.update(
            _pdfs,
            {'accessed_at': _now()},
            where: 'cache_key = ?',
            whereArgs: [key],
          );
          return (bytes: blob.bytes, etag: row['etag'] as String?);
        case BlobFound():
        case BlobGone():
          // Le fichier ne décrit pas sa ligne, ou n'est plus : la ligne part,
          // la pièce se retéléchargera.
          await _exclusive(() => _forget(key, blobId));
          return null;
        case BlobUnavailable():
          return null;
      }
    } catch (_) {
      return null;
    }
  }

  /// Garde [bytes] sous [key]. Avec [expectedSha256], des octets d'une autre
  /// empreinte ne sont pas gardés (ils restent servis à l'écran).
  Future<void> putPdf({
    required String key,
    required Uint8List bytes,
    String? etag,
    String? expectedSha256,
  }) => _exclusive(() async {
    if (bytes.isEmpty) return;
    try {
      final previous = await _db.query(
        _pdfs,
        columns: const ['blob_id'],
        where: 'cache_key = ?',
        whereArgs: [key],
        limit: 1,
      );
      final blobId = previous.isEmpty
          ? _ids.newId()
          : previous.first['blob_id'] as String;
      final stored = await _blobs.stage(id: blobId, bytes: bytes);
      if (stored == null) return;
      if (expectedSha256 != null && stored.sha256Hex != expectedSha256) {
        await _blobs.discard(blobId);
        return;
      }
      if (!await _blobs.commit(blobId)) return;
      await _db.insert(_pdfs, {
        'cache_key': key,
        'blob_id': blobId,
        'etag': etag,
        'sha256': stored.sha256Hex,
        'size_bytes': stored.clearSizeBytes,
        'accessed_at': _now(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await _sweep(keep: key);
    } catch (_) {
      // Une copie de moins : la pièce reste servie en ligne.
    }
  });

  /// Redate l'accès d'une copie confirmée par un `304`.
  Future<void> touchPdf(String key) async {
    try {
      await _db.update(
        _pdfs,
        {'accessed_at': _now()},
        where: 'cache_key = ?',
        whereArgs: [key],
      );
    } catch (_) {}
  }

  /// La clé du magasin s'est révélée neuve : ses fichiers sont partis, l'index
  /// de cette école les suit.
  Future<void> forgetAllPdfs() async {
    try {
      await _db.delete(_pdfs);
    } catch (_) {}
  }

  /// Évince les PDF les moins récemment ouverts jusqu'à repasser sous le
  /// budget, sans jamais toucher à celui qu'on vient de garder.
  Future<void> _sweep({required String keep}) async {
    final total = await _db.rawQuery(
      'SELECT COALESCE(SUM(size_bytes), 0) AS total FROM $_pdfs',
    );
    var size = (total.first['total'] as num?)?.toInt() ?? 0;
    if (size <= _budgetBytes) return;
    final rows = await _db.query(
      _pdfs,
      columns: const ['cache_key', 'blob_id', 'size_bytes'],
      where: 'cache_key <> ?',
      whereArgs: [keep],
      orderBy: 'accessed_at ASC',
    );
    for (final row in rows) {
      if (size <= _budgetBytes) break;
      final key = row['cache_key'] as String;
      if (await _forget(key, row['blob_id'] as String)) {
        size -= (row['size_bytes'] as num).toInt();
      }
    }
  }

  /// Le fichier d'abord, la ligne ensuite : une ligne sans fichier se
  /// retélécharge, un fichier sans ligne ne serait plus jamais réclamé.
  Future<bool> _forget(String key, String blobId) async {
    if (!await _blobs.delete(blobId)) return false;
    await _db.delete(_pdfs, where: 'cache_key = ?', whereArgs: [key]);
    return true;
  }

  Future<T> _exclusive<T>(Future<T> Function() action) {
    final run = _pending.then((_) => action());
    _pending = run.then<void>((_) {}, onError: (_) {});
    return run;
  }
}

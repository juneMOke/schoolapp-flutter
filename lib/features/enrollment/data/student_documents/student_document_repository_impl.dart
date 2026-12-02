import 'dart:async';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/report_card_levels_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/student_document_repository.dart';

class StudentDocumentRepositoryImpl implements StudentDocumentRepository {
  final StudentDocumentDao _dao;
  final ReportCardLevelsDao? _levels;
  final EncryptedBlobStore _store;
  final CurrentUserContext _currentUser;
  final IdGenerator _ids;
  final SyncEngine? _syncEngine;
  final DateTime Function() _now;

  const StudentDocumentRepositoryImpl({
    required StudentDocumentDao dao,
    ReportCardLevelsDao? levels,
    required EncryptedBlobStore store,
    required CurrentUserContext currentUser,
    required IdGenerator ids,
    SyncEngine? syncEngine,
    DateTime Function() now = DateTime.now,
  }) : _dao = dao,
       _levels = levels,
       _store = store,
       _currentUser = currentUser,
       _ids = ids,
       _syncEngine = syncEngine,
       _now = now;

  @override
  Future<Either<Failure, List<StudentDocument>>> documentsOf(
    String studentId,
  ) async {
    try {
      return Right(await _dao.live(studentId));
    } catch (e) {
      return Left(StorageFailure('Lecture des pièces : $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> add({
    required String studentId,
    required String? academicYearId,
    required StudentDocumentKind kind,
    ReportCardLevel? level,
    required CapturedDocument document,
  }) async {
    final schoolId = _currentUser.schoolId ?? '';
    final id = _ids.newId();
    // Les octets d'abord, scellés et promus : la ligne ne désigne jamais une
    // pièce absente (même ordre que les pièces du dossier agent).
    final stored = await _store.stage(id: id, bytes: document.bytes);
    if (stored == null || !await _store.commit(id)) {
      await _store.discard(id);
      return const Left(StorageFailure('Pièce non scellée sur la tablette'));
    }
    final now = _now();
    final List<String> replaced;
    try {
      replaced = await _dao.add(
        StudentDocumentUpload(
          id: id,
          studentId: studentId,
          academicYearId: academicYearId,
          kind: kind,
          level: kind == StudentDocumentKind.reportCard ? level : null,
          fileName: document.fileName,
          mimeType: document.mimeType.value,
          sizeBytes: document.sizeBytes,
          sha256: document.sha256Hex,
          capturedAt: document.capturedAt.toUtc().toIso8601String(),
          authorId: _currentUser.uid,
        ),
        schoolId: schoolId,
        nowMs: now.millisecondsSinceEpoch,
      );
    } catch (e) {
      await _store.delete(id);
      return Left(StorageFailure('Écriture de la pièce : $e'));
    }
    // L'ancien acte de naissance remplacé ne garde pas ses octets.
    for (final old in replaced) {
      await _store.delete(old);
    }
    _flush();
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> remove(StudentDocument document) async {
    try {
      final erased = await _dao.remove(
        document.id,
        schoolId: _currentUser.schoolId ?? '',
        nowMs: _now().millisecondsSinceEpoch,
      );
      if (erased) await _store.delete(document.id);
      _flush();
      return const Right(unit);
    } catch (e) {
      return Left(StorageFailure('Retrait de la pièce : $e'));
    }
  }

  @override
  Future<List<ReportCardLevel>> reportCardLevelsBelow(
    String? targetLevelId,
  ) async {
    try {
      return await _levels?.below(targetLevelId) ?? const [];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<Uint8List?> bytesOf(String documentId) async {
    try {
      final read = await _store.read(documentId);
      return read is BlobFound ? read.blob.bytes : null;
    } catch (_) {
      return null;
    }
  }

  void _flush() {
    final engine = _syncEngine;
    if (engine != null) unawaited(engine.flush());
  }
}

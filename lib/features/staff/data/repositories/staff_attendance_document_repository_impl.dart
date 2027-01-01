import 'dart:async';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/crypto/sha256_hex.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_document_dao.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_pull_repository_impl.dart'
    show staffCursorKey;
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_document_api.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_document_dto.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_content.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_attendance_document_repository.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_attendance_repository.dart';

/// La pièce jointe d'une justification : sa fiche dans la base, ses octets
/// chiffrés dans le magasin des pièces du personnel, sous le même `id`.
class StaffAttendanceDocumentRepositoryImpl
    implements StaffAttendanceDocumentRepository {
  final StaffAttendanceDocumentDao _dao;
  final StaffAttendanceDocumentApi _api;
  final EncryptedBlobStore _store;
  final KeysetPullRunner _runner;
  final CurrentUserContext _currentUser;
  final IdGenerator _ids;
  final Map<String, dynamic> _extras;
  final SyncEngine? _syncEngine;
  final DateTime Function() _now;

  const StaffAttendanceDocumentRepositoryImpl({
    required StaffAttendanceDocumentDao dao,
    required StaffAttendanceDocumentApi api,
    required EncryptedBlobStore store,
    required KeysetPullRunner runner,
    required CurrentUserContext currentUser,
    required IdGenerator ids,
    required Map<String, dynamic> extras,
    SyncEngine? syncEngine,
    DateTime Function() now = DateTime.now,
  }) : _dao = dao,
       _api = api,
       _store = store,
       _runner = runner,
       _currentUser = currentUser,
       _ids = ids,
       _extras = extras,
       _syncEngine = syncEngine,
       _now = now;

  static const int pageLimit = 100;

  @override
  Future<Either<Failure, StaffAttendanceDocument?>> of(
    String attendanceId,
  ) async {
    try {
      return Right((await _dao.current(attendanceId))?.toEntity());
    } catch (e) {
      return Left(StorageFailure('Lecture de la pièce jointe : $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> attach(
    StaffAttendanceRecord record,
    CapturedDocument document,
  ) => _deposit(
    record,
    document.bytes,
    mimeType: document.mimeType.value,
    sha256: document.sha256Hex,
    fileName: document.fileName,
  );

  @override
  Future<Either<Failure, Unit>> resend(
    StaffAttendanceRecord record,
    StaffAttendanceDocument document,
  ) async {
    // La copie d'ici, seule : le serveur n'a pas, ou plus, cette pièce.
    final local = await _store.read(document.id);
    if (local is! BlobFound) {
      return const Left(StorageFailure('Octets de la pièce perdus'));
    }
    final bytes = local.blob.bytes;
    return _deposit(
      record,
      bytes,
      mimeType: document.mimeType,
      sha256: await sha256Hex(bytes),
      fileName: document.fileName,
    );
  }

  Future<Either<Failure, Unit>> _deposit(
    StaffAttendanceRecord record,
    Uint8List bytes, {
    required String mimeType,
    required String sha256,
    String? fileName,
  }) async {
    final schoolId = _currentUser.schoolId ?? '';
    final authorId = _currentUser.uid;
    if (schoolId.isEmpty || authorId == null) {
      return const Left(AuthFailure('Aucune session pour joindre'));
    }
    final id = _ids.newId();
    // Les octets d'abord : la ligne ne désigne jamais une pièce absente.
    if (await _store.stage(id: id, bytes: bytes) == null ||
        !await _store.commit(id)) {
      await _store.discard(id);
      return const Left(StorageFailure('Pièce non scellée sur la tablette'));
    }
    try {
      final replaced = await _dao.attach(
        StaffAttendanceDocumentDto(
          id: id,
          attendanceId: record.id,
          staffMemberId: record.staffMemberId,
          workDate: record.workDate,
          fileName: fileName,
          mimeType: mimeType,
          sizeBytes: bytes.length,
          sha256: sha256,
        ),
        authorId: authorId,
        schoolId: schoolId,
        nowMs: _now().millisecondsSinceEpoch,
      );
      await _erase(replaced);
    } catch (e) {
      await _store.delete(id);
      return Left(StorageFailure('Écriture de la pièce jointe : $e'));
    }
    _flush();
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> remove(String attendanceId) async {
    final authorId = _currentUser.uid;
    if (authorId == null) {
      return const Left(AuthFailure('Aucune session pour retirer'));
    }
    try {
      await _dao.remove(
        attendanceId,
        authorId: authorId,
        nowMs: _now().millisecondsSinceEpoch,
      );
    } catch (e) {
      return Left(StorageFailure('Retrait de la pièce jointe : $e'));
    }
    _flush();
    return const Right(unit);
  }

  @override
  Future<Either<Failure, StaffDocumentContent>> open(
    StaffAttendanceDocument document,
  ) async {
    StaffDocumentContent content(Uint8List bytes) => StaffDocumentContent(
      bytes: bytes,
      mimeType: document.mimeType,
      fileName: document.fileName ?? document.id,
    );
    try {
      final row = await _dao.find(document.id);
      if (row == null) return const Left(NotFoundFailure('Pièce inconnue'));
      final local = await _store.read(document.id);
      if (local case BlobFound(:final blob)) return Right(content(blob.bytes));
      final bytes = await _api.download(_extras, document.id);
      // L'empreinte rangée fait foi : ni montrés ni gardés sans elle.
      if (await sha256Hex(bytes) != row.sha256) {
        return const Left(IntegrityFailure());
      }
      if (await _store.stage(id: document.id, bytes: bytes) != null) {
        await _store.commit(document.id);
      }
      return Right(content(bytes));
    } on DioException catch (e) {
      return Left(switch (e.response?.statusCode) {
        null => const NetworkFailure(),
        401 || 403 => const UnauthorizedFailure(),
        404 || 410 => const NotFoundFailure(),
        _ => const ServerFailure(),
      });
    } catch (e) {
      return Left(StorageFailure('Ouverture de la pièce jointe : $e'));
    }
  }

  @override
  Future<HeldStaffAttendanceDocument?> hold(String attendanceId) async {
    final document = (await of(attendanceId)).fold((_) => null, (doc) => doc);
    if (document == null) return null;
    final local = await _store.read(document.id);
    return HeldStaffAttendanceDocument(
      document,
      local is BlobFound
          ? Future.value(local.blob.bytes)
          : open(
              document,
            ).then((opened) => opened.fold((_) => null, (c) => c.bytes)),
    );
  }

  @override
  Future<Either<Failure, Unit>> restore(
    StaffAttendanceRecord record,
    HeldStaffAttendanceDocument held,
  ) async {
    final bytes = await held.bytes;
    if (bytes == null) {
      return const Left(StorageFailure('Octets de la pièce perdus'));
    }
    return _deposit(
      record,
      bytes,
      mimeType: held.document.mimeType,
      sha256: await sha256Hex(bytes),
      fileName: held.document.fileName,
    );
  }

  @override
  Future<Either<Failure, KeysetPullResult>> sync() async {
    final schoolId = _currentUser.schoolId ?? '';
    if (schoolId.isEmpty) {
      return const Left(ServerFailure('Aucune école courante'));
    }
    return _runner.run<StaffAttendanceDocumentDto>(
      cursorKey: staffCursorKey(kStaffAttendanceDocumentsResource, schoolId),
      label: kStaffAttendanceDocumentsResource,
      fetch: (cursor) => _api.pull(_extras, cursor, pageLimit),
      apply: (items, nowMs) async {
        final gone = await _dao.applyPulled(
          items,
          schoolId: schoolId,
          nowMs: nowMs,
        );
        await _erase(gone);
        return items.length;
      },
    );
  }

  Future<void> _erase(List<String> ids) async {
    for (final id in ids) {
      await _store.delete(id);
    }
  }

  void _flush() {
    final engine = _syncEngine;
    if (engine != null) unawaited(engine.flush());
  }
}

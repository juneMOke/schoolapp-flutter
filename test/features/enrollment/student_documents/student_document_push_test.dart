import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/crypto/sha256_hex.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_dependency_gate.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_cipher.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_key_service.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_api.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_outbox_handlers.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../offline_full_db.dart';

class _MockApi extends Mock implements StudentDocumentApi {}

class _FakeKeyService implements BlobKeyService {
  @override
  String get storageKey => 'test';

  @override
  Future<BlobKey> getOrCreate() async => BlobKey(
    bytes: Uint8List.fromList(List<int>.generate(32, (i) => i)),
    createdNow: false,
  );

  @override
  Future<void> destroy() async {}
}

DioException _http(int status, {String? detailCode}) => DioException(
  requestOptions: RequestOptions(path: '/'),
  response: Response(
    requestOptions: RequestOptions(path: '/'),
    statusCode: status,
    data: detailCode == null ? null : {'detailCode': detailCode},
  ),
);

final _bytes = Uint8List.fromList(List<int>.generate(64, (i) => i));

void main() {
  late Database db;
  late Directory base;
  late EncryptedBlobStore store;
  late _MockApi api;
  late StudentDocumentDao dao;
  late StudentDocumentRepositoryImpl repo;
  late OutboxDependencyState dependency;
  late StudentDocumentUploadHandler upload;
  late StudentDocumentDeleteHandler delete;

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(
      const StudentDocumentUpload(
        id: 'x',
        studentId: 'x',
        academicYearId: null,
        kind: StudentDocumentKind.other,
        fileName: null,
        mimeType: 'x',
        sizeBytes: 0,
        sha256: null,
        capturedAt: 'x',
      ),
    );
  });

  setUp(() async {
    db = await openFullOfflineDb();
    base = await Directory.systemTemp.createTemp('eteelo-student-documents-');
    store = EncryptedBlobStore(
      directoryName: 'student_documents',
      keyService: _FakeKeyService(),
      cipher: runBlobCipherTask,
      baseDirectory: () async => base,
    );
    api = _MockApi();
    dao = StudentDocumentDao(db);
    final user = CurrentUserContext()..set('u-1', schoolId: 's-1');
    repo = StudentDocumentRepositoryImpl(
      dao: dao,
      store: store,
      currentUser: user,
      ids: const IdGenerator(Uuid()),
      now: () => DateTime.utc(2026, 9, 29, 8),
    );
    dependency = OutboxDependencyState.ready;
    upload = StudentDocumentUploadHandler(
      api: api,
      dao: dao,
      store: store,
      dependency: (_, _) async => dependency,
      currentUser: user,
      extras: const {},
      now: () => 42,
    );
    delete = StudentDocumentDeleteHandler(
      api: api,
      dao: dao,
      store: store,
      currentUser: user,
      extras: const {},
    );
  });

  tearDown(() async {
    await db.close();
    await base.delete(recursive: true);
  });

  Future<CapturedDocument> captured({String name = 'acte.pdf'}) async =>
      CapturedDocument(
        bytes: _bytes,
        mimeType: DocumentMimeType.pdf,
        source: DocumentCaptureSource.import,
        sha256Hex: await sha256Hex(_bytes),
        capturedAt: DateTime.utc(2026, 9, 29, 7),
        fileName: name,
      );

  Future<void> add(StudentDocumentKind kind, {String name = 'a.pdf'}) async {
    final result = await repo.add(
      studentId: 'stu-1',
      academicYearId: 'ay-1',
      kind: kind,
      document: await captured(name: name),
    );
    expect(result.isRight(), isTrue);
  }

  Future<List<OutboxEntry>> pending() => OutboxDao(db).pendingAll();

  Future<OutboxEntry> uploadEntry() async => (await pending()).singleWhere(
    (e) => e.aggregateType == StudentDocumentDao.uploadType,
  );

  test('ajouter scelle les octets, écrit la pièce et UNE entrée', () async {
    await add(StudentDocumentKind.reportCard);
    final docs = await dao.live('stu-1');
    expect(docs.single.state, StudentDocumentState.pending);
    expect(await uploadEntry(), isNotNull);
    expect(await repo.bytesOf(docs.single.id), isNotNull);
  });

  test(
    'un nouvel acte de naissance remplace l\'ancien, octets compris',
    () async {
      await add(StudentDocumentKind.birthCertificate, name: 'ancien.pdf');
      final old = (await dao.live('stu-1')).single;
      await add(StudentDocumentKind.birthCertificate, name: 'nouveau.pdf');
      final docs = await dao.live('stu-1');
      expect(docs.single.fileName, 'nouveau.pdf');
      expect(await repo.bytesOf(old.id), isNull);
      expect(await pending(), hasLength(1));
    },
  );

  test('les bulletins s\'accumulent', () async {
    await add(StudentDocumentKind.reportCard);
    await add(StudentDocumentKind.reportCard);
    expect(await dao.live('stu-1'), hasLength(2));
  });

  group('envoi', () {
    test('attend l\'accusé du dossier, sans rien envoyer', () async {
      await add(StudentDocumentKind.other);
      dependency = OutboxDependencyState.waiting;
      final result = await upload.dispatch(await uploadEntry());
      expect(result.outcome, OutboxDispatchOutcome.blocked);
      verifyNever(() => api.upload(any(), any(), any()));
    });

    test('200 : la pièce passe envoyée', () async {
      await add(StudentDocumentKind.other);
      when(
        () => api.upload(any(), any(), any()),
      ).thenAnswer((_) async => false);
      final result = await upload.dispatch(await uploadEntry());
      expect(result.outcome, OutboxDispatchOutcome.acked);
      expect(
        (await dao.live('stu-1')).single.state,
        StudentDocumentState.synced,
      );
    });

    test('rejeu d\'une pièce déjà envoyée : rien ne repart', () async {
      await add(StudentDocumentKind.other);
      final entry = await uploadEntry();
      when(
        () => api.upload(any(), any(), any()),
      ).thenAnswer((_) async => false);
      await upload.dispatch(entry);
      await upload.dispatch(entry);
      verify(() => api.upload(any(), any(), any())).called(1);
    });

    test('rejeu après retrait au serveur : la copie locale se purge', () async {
      await add(StudentDocumentKind.other);
      when(() => api.upload(any(), any(), any())).thenAnswer((_) async => true);
      final result = await upload.dispatch(await uploadEntry());
      expect(result.outcome, OutboxDispatchOutcome.acked);
      expect(await dao.live('stu-1'), isEmpty);
    });

    test('409 STUDENT_NOT_YET_SYNCED : attente, pas refus', () async {
      await add(StudentDocumentKind.other);
      when(
        () => api.upload(any(), any(), any()),
      ).thenThrow(_http(409, detailCode: 'STUDENT_NOT_YET_SYNCED'));
      final result = await upload.dispatch(await uploadEntry());
      expect(result.outcome, OutboxDispatchOutcome.retry);
      expect(
        (await dao.live('stu-1')).single.state,
        StudentDocumentState.pending,
      );
    });

    test('409 DOCUMENT_ID_CONFLICT : refus définitif, malgré le 409', () async {
      await add(StudentDocumentKind.other);
      when(
        () => api.upload(any(), any(), any()),
      ).thenThrow(_http(409, detailCode: 'DOCUMENT_ID_CONFLICT'));
      final result = await upload.dispatch(await uploadEntry());
      expect(result.outcome, OutboxDispatchOutcome.failed);
      final doc = (await dao.live('stu-1')).single;
      expect(doc.state, StudentDocumentState.refused);
      expect(doc.refusalCode, 'DOCUMENT_ID_CONFLICT');
    });

    test('422 quota : refus rangé sur la pièce', () async {
      await add(StudentDocumentKind.other);
      when(
        () => api.upload(any(), any(), any()),
      ).thenThrow(_http(422, detailCode: 'STUDENT_DOCUMENTS_QUOTA_EXCEEDED'));
      await upload.dispatch(await uploadEntry());
      expect(
        (await dao.live('stu-1')).single.refusalCode,
        'STUDENT_DOCUMENTS_QUOTA_EXCEEDED',
      );
    });

    test('404 élève inconnu : rejouable, la pièce reste en attente', () async {
      await add(StudentDocumentKind.other);
      when(() => api.upload(any(), any(), any())).thenThrow(_http(404));
      final result = await upload.dispatch(await uploadEntry());
      expect(result.outcome, OutboxDispatchOutcome.retry);
      expect(
        (await dao.live('stu-1')).single.state,
        StudentDocumentState.pending,
      );
    });
  });

  group('retrait', () {
    test('jamais partie : effacée sur place, son envoi soldé', () async {
      await add(StudentDocumentKind.other);
      final doc = (await dao.live('stu-1')).single;
      await repo.remove(doc);
      expect(await dao.live('stu-1'), isEmpty);
      expect(await pending(), isEmpty);
      expect(await repo.bytesOf(doc.id), isNull);
    });

    test('déjà au serveur : retrait mis en file, puis accusé', () async {
      await add(StudentDocumentKind.other);
      when(
        () => api.upload(any(), any(), any()),
      ).thenAnswer((_) async => false);
      await upload.dispatch(await uploadEntry());
      final doc = (await dao.live('stu-1')).single;
      await repo.remove(doc);
      expect(await dao.live('stu-1'), isEmpty);
      final entry = (await pending()).singleWhere(
        (e) => e.aggregateType == StudentDocumentDao.deleteType,
      );
      when(
        () => api.delete(
          any(),
          studentId: any(named: 'studentId'),
          documentId: any(named: 'documentId'),
        ),
      ).thenAnswer((_) async {});
      final result = await delete.dispatch(entry);
      expect(result.outcome, OutboxDispatchOutcome.acked);
      expect(await dao.find(doc.id), isNull);
    });
  });
}

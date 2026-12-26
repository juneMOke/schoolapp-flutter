import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_cipher.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_key_service.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_api.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_dao.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_outbox_handler.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_payload.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_repository_impl.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_local_model.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_read_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_write_dao.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_gesture_receipts_impl.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_sync_models.dart';
import 'package:school_app_flutter/features/expense/data/voucher/expense_voucher_blobs.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_receipts.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../../offline_full_db.dart';

class _Api extends Mock implements ExpenseAttachmentApi {}

class _Engine extends Mock implements SyncEngine {}

class _Ids implements IdGenerator {
  @override
  String newId() => const Uuid().v4();
}

class _Keys implements BlobKeyService {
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

DioException _http(int? status, [String? detail]) => DioException(
  requestOptions: RequestOptions(path: '/'),
  response: status == null
      ? null
      : Response(
          requestOptions: RequestOptions(path: '/'),
          statusCode: status,
          data: detail == null ? null : {'detailCode': detail},
        ),
);

void main() {
  late Database db;
  late Directory base;
  late _Api api;
  late ExpenseVoucherBlobs blobs;
  late ExpenseAttachmentRepositoryImpl repository;
  late ExpenseAttachmentOutboxHandler handler;

  final photo = Uint8List.fromList(List<int>.generate(64, (i) => i));

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(
      const ExpenseAttachmentPayload(
        id: 'x',
        expenseId: 'x',
        kind: ExpenseAttachmentKind.invoice,
        contentType: 'image/jpeg',
        sizeBytes: 1,
        authorId: 'x',
      ),
    );
  });

  setUp(() async {
    db = await openFullOfflineDb();
    base = await Directory.systemTemp.createTemp('expense_attachment_test');
    api = _Api();
    blobs = ExpenseVoucherBlobs(
      EncryptedBlobStore(
        directoryName: 'expense_vouchers',
        keyService: _Keys(),
        cipher: runBlobCipherTask,
        baseDirectory: () async => base,
      ),
    );
    final user = CurrentUserContext()..set('u-1', schoolId: 'school-1');
    final dao = ExpenseAttachmentDao(db);
    repository = ExpenseAttachmentRepositoryImpl(
      dao: dao,
      api: api,
      blobs: blobs,
      outbox: OutboxDao(db),
      currentUser: user,
      ids: _Ids(),
      extras: const {},
    );
    handler = ExpenseAttachmentOutboxHandler(
      api: api,
      dao: dao,
      blobs: blobs,
      currentUser: user,
      extras: const {},
    );
  });

  tearDown(() async {
    await db.close();
    await base.delete(recursive: true);
  });

  Future<void> seed({String? number = 'DEP-1'}) => db.insert(
    'expenses',
    ExpenseLocalModel(
      id: 'e-1',
      schoolId: 'school-1',
      expenseNumber: number,
      typeId: 't',
      title: 'Craies',
      amountInCents: 900,
      currency: 'USD',
      status: 'PAID',
      expenseDate: '2026-09-03',
      clientUpdatedAt: '2026-09-03T09:00:00.000Z',
      syncStatus: 'SYNCED',
    ).toMap(),
  );

  CapturedDocument document({Uint8List? bytes}) => CapturedDocument(
    bytes: bytes ?? photo,
    mimeType: DocumentMimeType.jpeg,
    source: DocumentCaptureSource.import,
    sha256Hex: '',
    capturedAt: DateTime(2026, 9, 3),
  );

  Future<ExpenseAttachment> attach() async => (await repository.attach(
    'e-1',
    ExpenseAttachmentKind.invoice,
    document(),
  )).getOrElse(() => throw 'Left');

  Future<OutboxEntry> entry(ExpenseAttachment a) async =>
      (await OutboxDao(db).byId(ExpenseAttachmentDao.entryId(a.id)))!;

  test('joindre scelle les octets et se lit avant tout envoi', () async {
    await seed();
    final attached = await attach();
    final expense = (await ExpenseReadDao(db).find('e-1'))!.toEntity()!;
    expect(await repository.of(expense), [attached]);
    final opened = await repository.open('e-1', attached);
    expect(opened.getOrElse(() => null)!.bytes, photo);
    verifyZeroInteractions(api);
  });

  test('une pièce vide est refusée sans rien écrire', () async {
    await seed();
    final result = await repository.attach(
      'e-1',
      ExpenseAttachmentKind.invoice,
      document(bytes: Uint8List(0)),
    );
    expect(result.isLeft(), isTrue);
    expect(await db.query(OutboxDao.table), isEmpty);
  });

  test('la dépense part d’abord : la pièce attend sans essai perdu', () async {
    await seed(number: null);
    final result = await handler.dispatch(await entry(await attach()));
    expect(result.outcome, OutboxDispatchOutcome.blocked);
    verifyZeroInteractions(api);
  });

  final answers = {
    'réseau coupé': (_http(null), OutboxDispatchOutcome.retry),
    'route absente': (_http(404), OutboxDispatchOutcome.retry),
    'dépense pas encore vue': (
      _http(409, 'EXPENSE_NOT_YET_SYNCED'),
      OutboxDispatchOutcome.retry,
    ),
    'pièce déjà en place': (
      _http(422, 'ATTACHMENT_LOCKED'),
      OutboxDispatchOutcome.failed,
    ),
    'format refusé': (
      _http(422, 'ATTACHMENT_UNSUPPORTED_TYPE'),
      OutboxDispatchOutcome.failed,
    ),
  };
  for (final MapEntry(key: name, value: (error, outcome)) in answers.entries) {
    test('$name ⇒ ${outcome.name}, la dépense reste saine', () async {
      await seed();
      when(() => api.submit(any(), any(), any())).thenThrow(error);
      final result = await handler.dispatch(await entry(await attach()));
      expect(result.outcome, outcome);
      final row = (await ExpenseReadDao(db).find('e-1'))!;
      expect(row.syncStatus, 'SYNCED');
    });
  }

  test('l’accusé range la liste du serveur', () async {
    await seed();
    final attached = await attach();
    when(() => api.submit(any(), any(), any())).thenAnswer(
      (_) async => ExpenseSyncResponseDto.fromJson({
        'expense': {
          'id': 'e-1',
          'expenseNumber': 'DEP-1',
          'typeId': 't',
          'title': 'Craies',
          'amountInCents': 900,
          'currency': 'USD',
          'status': 'PAID',
          'expenseDate': '2026-09-03',
          'clientUpdatedAt': '2026-09-03T09:00:00.000Z',
          'version': 2,
          'serverUpdatedAt': '2026-09-03T09:14:02Z',
          'attachments': [
            {
              'id': attached.id,
              'kind': 'INVOICE',
              'contentType': 'image/jpeg',
              'sizeBytes': 64,
              'uploadedAt': '2026-09-03T09:14:02Z',
            },
          ],
        },
      }),
    );
    final result = await handler.dispatch(await entry(attached));
    expect(result.outcome, OutboxDispatchOutcome.acked);
    final expense = (await ExpenseReadDao(db).find('e-1'))!.toEntity()!;
    expect(expense.attachments.single.id, attached.id);
  });

  group('accusé d’une décision', () {
    late _Engine engine;
    late ExpenseGestureReceipts receipts;

    setUp(() {
      engine = _Engine();
      when(() => engine.isFlushing).thenReturn(false);
      when(
        () => engine.flush(),
      ).thenAnswer((_) async => const SyncFlushReport());
      receipts = ExpenseGestureReceiptsImpl(
        db,
        engine,
        step: Duration.zero,
        rounds: 3,
      );
    });

    Future<String> gesture(int at) async {
      final id = ExpenseWriteDao.gestureEntryId('m-$at');
      await OutboxDao(db).enqueue(
        OutboxEntry(
          id: id,
          aggregateType: ExpenseWriteDao.gestureAggregateType,
          aggregateId: 'e-1',
          operation: OutboxOperation.create,
          payload: '{}',
          schoolId: 'school-1',
          createdAt: at,
        ),
      );
      return id;
    }

    test('sans réponse : en cours d’envoi, jamais refusée', () async {
      await gesture(1);
      expect(await receipts.ofLatest('e-1'), ExpenseReceipt.sending);
      verify(() => engine.flush()).called(3);
    });

    test('juge le dernier geste, pas un ancien refus', () async {
      await OutboxDao(db).markSyncError(await gesture(1), 'refus');
      expect(await receipts.ofLatest('e-1'), ExpenseReceipt.refused);
      await OutboxDao(db).markAcked(await gesture(2));
      await db.delete('expenses');
      // Purgée par le serveur (410) : rien n'a été décidé.
      expect(await receipts.ofLatest('e-1'), ExpenseReceipt.refused);
      await seed();
      expect(await receipts.ofLatest('e-1'), ExpenseReceipt.accepted);
    });
  });
}

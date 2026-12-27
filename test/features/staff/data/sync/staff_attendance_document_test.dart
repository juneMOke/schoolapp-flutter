import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/crypto/sha256_hex.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_cipher.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_key_service.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_document_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_write_dao.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_attendance_document_repository_impl.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_document_api.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_document_dto.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_document_outbox_handler.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_dto.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../../offline_full_db.dart';

class _MockApi extends Mock implements StaffAttendanceDocumentApi {}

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

DioException _http(int status, [String? code]) => DioException(
  requestOptions: RequestOptions(path: '/'),
  response: Response(
    requestOptions: RequestOptions(path: '/'),
    statusCode: status,
    data: code == null ? null : {'detailCode': code},
  ),
);

/// La pièce jointe d'une justification : elle part après le pointage, une
/// seule vit par pointage, et retirer le motif l'emporte.
void main() {
  const day = '2026-09-04';
  final bytes = Uint8List.fromList(List<int>.generate(64, (i) => i));
  const record = StaffAttendanceRecord(
    id: 'r-1',
    staffMemberId: 'm-1',
    workDate: day,
    status: PresenceStatus.absent,
  );

  late Database db;
  late Directory base;
  late EncryptedBlobStore store;
  late _MockApi api;
  late StaffAttendanceDocumentDao dao;
  late StaffAttendanceDocumentRepositoryImpl repo;
  late StaffAttendanceDocumentOutboxHandler handler;
  late DateTime now;

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(
      const StaffAttendanceDocumentGestureDto(
        id: 'x',
        attendanceId: 'x',
        authorId: 'x',
      ),
    );
  });

  setUp(() async {
    db = await openFullOfflineDb();
    base = await Directory.systemTemp.createTemp('eteelo-attendance-doc-');
    store = EncryptedBlobStore(
      directoryName: 'staff_documents',
      keyService: _FakeKeyService(),
      cipher: runBlobCipherTask,
      baseDirectory: () async => base,
    );
    api = _MockApi();
    dao = StaffAttendanceDocumentDao(db);
    now = DateTime.utc(2026, 9, 4, 8);
    final user = CurrentUserContext()..set('u-1', schoolId: 's-1');
    repo = StaffAttendanceDocumentRepositoryImpl(
      dao: dao,
      api: api,
      store: store,
      runner: KeysetPullRunner(SyncMetaDao(db)),
      currentUser: user,
      ids: const IdGenerator(Uuid()),
      extras: const {},
      now: () => now,
    );
    handler = StaffAttendanceDocumentOutboxHandler(
      api: api,
      dao: dao,
      records: StaffAttendanceDao(db),
      store: store,
      currentUser: user,
      extras: const {},
      now: () => 42,
    );
  });
  tearDown(() async {
    await db.close();
    await base.delete(recursive: true);
  });

  /// Le pointage sur la tablette, justifié ou non, accusé ou en file.
  Future<void> seedRecord({
    bool justified = true,
    RecordSyncState state = RecordSyncState.synced,
  }) async {
    await StaffAttendanceWriteDao(db).save(
      [
        StaffAttendanceSyncRequestDto(
          staffAttendance: StaffAttendanceDto(
            id: 'r-1',
            staffMemberId: 'm-1',
            workDate: day,
            status: 'ABSENT',
            justificationReason: justified ? 'MALADIE' : null,
            clientUpdatedAt: '2026-09-04T08:00:00.000Z',
          ),
          authorId: 'u-1',
        ),
      ],
      schoolId: 's-1',
      nowMs: 1,
    );
    await db.update('staff_attendance_records', {'sync_status': state.dbValue});
  }

  Future<void> attach([String name = 'certificat.pdf']) async {
    now = now.add(const Duration(minutes: 1));
    final done = await repo.attach(
      record,
      CapturedDocument(
        bytes: bytes,
        mimeType: DocumentMimeType.pdf,
        source: DocumentCaptureSource.import,
        sha256Hex: await sha256Hex(bytes),
        capturedAt: now,
        fileName: name,
      ),
    );
    expect(done.isRight(), isTrue);
  }

  Future<StaffAttendanceDocument?> shown() async =>
      (await repo.of('r-1')).fold((f) => fail('$f'), (doc) => doc);

  Future<List<OutboxEntry>> queue() async => [
    for (final entry in await OutboxDao(db).pendingAll())
      if (entry.aggregateType == StaffAttendanceDocumentDao.aggregateType)
        entry,
  ];

  StaffAttendanceDocumentDto server(
    String id, {
    String? removedAt,
    String? replacedById,
  }) => StaffAttendanceDocumentDto(
    id: id,
    attendanceId: 'r-1',
    staffMemberId: 'm-1',
    workDate: day,
    fileName: '$id.pdf',
    mimeType: 'application/pdf',
    sizeBytes: 64,
    sha256: 'abc',
    version: 0,
    removedAt: removedAt,
    replacedById: replacedById,
    serverUpdatedAt: '2026-09-04T09:00:00Z',
  );

  void answer(Future<StaffAttendanceDocumentDto> Function(String id) reply) =>
      when(
        () => api.upload(
          any(),
          any(),
          any(),
          mimeType: any(named: 'mimeType'),
          fileName: any(named: 'fileName'),
        ),
      ).thenAnswer(
        (call) => reply(
          (call.positionalArguments[1] as StaffAttendanceDocumentGestureDto).id,
        ),
      );

  Future<OutboxDispatchOutcome> send() async =>
      (await handler.dispatch((await queue()).single)).outcome;

  test('jointe : visible aussitôt, envoyée après le pointage accusé', () async {
    await seedRecord(state: RecordSyncState.pending);
    await attach();
    expect((await shown())?.syncState, RecordSyncState.pending);
    expect(await send(), OutboxDispatchOutcome.blocked);

    await seedRecord();
    answer((id) async => server(id));
    expect(await send(), OutboxDispatchOutcome.acked);
    expect((await shown())?.syncState, RecordSyncState.synced);
  });

  test('409 « pointage pas encore reçu » attend, sans tentative', () async {
    await seedRecord();
    await attach();
    answer((_) => throw _http(409, 'STAFF_ATTENDANCE_NOT_YET_SYNCED'));
    expect(await send(), OutboxDispatchOutcome.blocked);
  });

  test('remplacer avant l’envoi : une seule pièce, une seule entrée', () async {
    await seedRecord();
    await attach('premier.pdf');
    final first = (await shown())!.id;
    await attach('second.pdf');
    expect((await shown())?.fileName, 'second.pdf');
    expect(await queue(), hasLength(1));
    expect(await store.read(first), isA<BlobGone>());
  });

  test('remplacer une pièce du serveur : l’ancienne part à l’accusé', () async {
    await seedRecord();
    await dao.applyPulled([server('old')], schoolId: 's-1', nowMs: 1);
    await attach('neuf.pdf');
    expect((await shown())?.fileName, 'neuf.pdf');
    expect(await dao.find('old'), isNotNull);

    answer((id) async => server(id));
    await send();
    expect(await dao.find('old'), isNull);
  });

  test('refusée : elle reste, et le dit', () async {
    await seedRecord();
    await attach();
    answer((_) => throw _http(422, 'MONTH_CLOSED'));
    expect(await send(), OutboxDispatchOutcome.failed);
    expect((await shown())?.syncState, RecordSyncState.failed);
  });

  test('motif retiré avant l’envoi : rien ne part, les octets non plus '
      'ne restent', () async {
    await seedRecord();
    await attach();
    final id = (await shown())!.id;
    await seedRecord(justified: false);
    expect(await shown(), isNull);
    expect(await send(), OutboxDispatchOutcome.acked);
    expect(await store.read(id), isA<BlobGone>());
    verifyZeroInteractions(api);
  });

  test('motif retiré par un autre poste avant le dépôt : la seule copie '
      'reste, à remettre', () async {
    await seedRecord();
    await attach();
    await db.update('staff_attendance_records', {'justification_reason': null});
    expect(await send(), OutboxDispatchOutcome.acked);
    final kept = await shown();
    expect(kept?.isWithdrawn, isTrue);
    expect(await store.read(kept!.id), isA<BlobFound>());
  });

  test('« Annuler » rend la pièce, même partie avec le motif', () async {
    await seedRecord();
    await attach();
    final first = (await shown())!.id;
    final held = await repo.hold('r-1');
    await seedRecord(justified: false);
    await send();
    expect(await store.read(first), isA<BlobGone>());

    await seedRecord();
    expect((await repo.restore(record, held!)).isRight(), isTrue);
    final back = (await shown())!;
    expect(back.id, isNot(first));
    expect(back.fileName, 'certificat.pdf');
    expect(await store.read(back.id), isA<BlobFound>());
  });

  test('aucune pièce : rien à garder', () async {
    await seedRecord();
    expect(await repo.hold('r-1'), isNull);
  });

  group('retirer', () {
    test('cachée aussitôt, effacée à l’accusé ; la descente ne la rend '
        'pas', () async {
      await seedRecord();
      await dao.applyPulled([server('d')], schoolId: 's-1', nowMs: 1);
      await repo.remove('r-1');
      expect(await shown(), isNull);
      await dao.applyPulled([server('d')], schoolId: 's-1', nowMs: 2);
      expect(await shown(), isNull);

      when(() => api.remove(any(), any())).thenAnswer((_) async {});
      expect(await send(), OutboxDispatchOutcome.acked);
      expect(await dao.find('d'), isNull);
    });

    test('mois clos : la pièce du serveur redevient visible', () async {
      await seedRecord();
      await dao.applyPulled([server('d')], schoolId: 's-1', nowMs: 1);
      await repo.remove('r-1');
      when(
        () => api.remove(any(), any()),
      ).thenThrow(_http(422, 'MONTH_CLOSED'));
      expect(await send(), OutboxDispatchOutcome.failed);
      expect((await shown())?.id, 'd');
    });

    test('jamais envoyée : le serveur ne la connaît pas, c’est fini', () async {
      await seedRecord();
      await attach();
      await repo.remove('r-1');
      when(() => api.remove(any(), any())).thenThrow(_http(404));
      expect(await send(), OutboxDispatchOutcome.acked);
    });
  });

  test('retirée au serveur : la ligne et les octets partent', () async {
    await seedRecord();
    await dao.applyPulled([server('d')], schoolId: 's-1', nowMs: 1);
    await store.stage(id: 'd', bytes: bytes);
    await store.commit('d');
    when(() => api.pull(any(), any(), any())).thenAnswer(
      (_) async => StaffAttendanceDocumentPageDto.fromJson({
        'items': [
          {
            'id': 'd',
            'attendanceId': 'r-1',
            'staffMemberId': 'm-1',
            'workDate': day,
            'mimeType': 'application/pdf',
            'sizeBytes': 64,
            'sha256': 'abc',
            'removedAt': '2026-09-04T10:00:00Z',
          },
        ],
        'hasMore': false,
        'serverTime': '2026-09-04T10:00:00Z',
      }),
    );
    expect((await repo.sync()).isRight(), isTrue);
    expect(await shown(), isNull);
    expect(await store.read('d'), isA<BlobGone>());
  });

  group('retirée au serveur, jointe ici', () {
    late String id;
    Future<void> sent() async {
      await seedRecord();
      await attach();
      id = (await shown())!.id;
      answer((id) async => server(id));
      await send();
      await db.delete('outbox');
    }

    Future<void> removed({String? by}) => dao.applyPulled(
      [server(id, removedAt: '2026-09-04T10:00:00Z', replacedById: by)],
      schoolId: 's-1',
      nowMs: 3,
    );

    test('avec le motif, par un autre poste : la copie reste et repart sous '
        'un nouvel identifiant', () async {
      await sent();
      await db.update('staff_attendance_records', {
        'justification_reason': null,
      });
      await removed();
      final kept = (await shown())!;
      expect(kept.isWithdrawn, isTrue);

      await seedRecord();
      expect((await repo.resend(record, kept)).isRight(), isTrue);
      final again = (await shown())!;
      expect(again.id, isNot(id));
      expect(again.isWithdrawn, isFalse);
      expect(again.fileName, kept.fileName);
      expect(await store.read(id), isA<BlobGone>());
    });

    test('seule, le motif resté : un retrait voulu, rien ne reste', () async {
      await sent();
      await removed();
      expect(await shown(), isNull);
    });

    test('remplacée : rien ne reste', () async {
      await sent();
      await db.update('staff_attendance_records', {
        'justification_reason': null,
      });
      await removed(by: 'autre');
      expect(await shown(), isNull);
    });

    test('motif retiré par ce poste : rien ne reste', () async {
      await sent();
      await seedRecord(justified: false);
      await removed();
      expect(await shown(), isNull);
    });
  });

  test('la clôture attend une pièce en file, pas celle d’un pointage '
      'refusé', () async {
    await seedRecord();
    await attach();
    Future<bool> waits() => dao.hasQueuedIn(
      's-1',
      from: '2026-09-01',
      to: '2026-09-30',
      queuedBefore: now.millisecondsSinceEpoch,
    );
    expect(await waits(), isTrue);
    await seedRecord(state: RecordSyncState.failed);
    expect(await waits(), isFalse);
  });
}

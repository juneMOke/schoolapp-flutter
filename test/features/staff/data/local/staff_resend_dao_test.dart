import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_contract_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_contract_sync_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_document_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_member_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_resend_dao.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_contract_dto.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_document_dto.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_member_dto.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../offline_full_db.dart';
import '../../staff_fixtures.dart';

void main() {
  late Database db;
  late OutboxDao outbox;

  setUp(() async {
    db = await openFullOfflineDb();
    outbox = OutboxDao(db);
    await StaffMemberDao(db).applyPulled(
      [
        for (final id in ['m-1', 'm-2'])
          StaffMemberDeltaDto.tryParse(staffMemberJson(id))!,
      ],
      schoolId: 'school-1',
      nowMs: 1,
    );
    await StaffContractDao(db).applyPulled(
      [StaffContractDeltaDto.tryParse(staffContractJson('c-1'))!],
      schoolId: 'school-1',
      nowMs: 1,
    );
    await StaffDocumentDao(db).applyPulled(
      [StaffDocumentDeltaDto.tryParse(staffDocumentJson('d-1'))!],
      schoolId: 'school-1',
      nowMs: 1,
    );
  });
  tearDown(() async => db.close());

  Future<void> refuse(
    String table,
    String type,
    String id, {
    String member = 'm-1',
    bool queued = true,
  }) async {
    await db.update(
      table,
      {
        'sync_status': RecordSyncState.failed.dbValue,
        'sync_error': 'refus',
        'sync_error_code': 'X',
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    if (!queued) return;
    await outbox.enqueue(
      OutboxEntry(
        id: '$type:$id',
        aggregateType: type,
        aggregateId: member,
        operation: OutboxOperation.create,
        payload: '{}',
        schoolId: 'school-1',
        createdAt: 1,
      ),
    );
    await db.update(
      'outbox',
      {'status': OutboxStatus.syncError.dbValue, 'attempts': 4},
      where: 'id = ?',
      whereArgs: ['$type:$id'],
    );
  }

  Future<Map<String, Object?>> row(String table, String id) async =>
      (await db.query(table, where: 'id = ?', whereArgs: [id])).single;

  Future<int> resend() =>
      StaffResendDao(db).resend('m-1', schoolId: 'school-1', nowMs: 9);

  test('fiche, contrat et pièce refusés repartent ensemble', () async {
    await refuse('staff_members', 'STAFF_MEMBER', 'm-1');
    await refuse('staff_contracts', 'STAFF_CONTRACT', 'c-1');
    await refuse('staff_documents', 'STAFF_DOCUMENT', 'd-1');

    expect(await resend(), 3);

    for (final (table, id) in [
      ('staff_members', 'm-1'),
      ('staff_contracts', 'c-1'),
      ('staff_documents', 'd-1'),
    ]) {
      final line = await row(table, id);
      expect(line['sync_status'], RecordSyncState.pending.dbValue);
      expect(line['sync_error'], isNull);
    }
    final entry = await outbox.byId('STAFF_CONTRACT:c-1');
    expect(entry!.attempts, 0);
    expect(await outbox.errorCount(), 0);
  });

  test("l'agent voisin garde son refus", () async {
    await refuse('staff_members', 'STAFF_MEMBER', 'm-1');
    await refuse('staff_members', 'STAFF_MEMBER', 'm-2', member: 'm-2');

    expect(await resend(), 1);
    expect(
      (await row('staff_members', 'm-2'))['sync_status'],
      RecordSyncState.failed.dbValue,
    );
  });

  test('une ligne refusée sans envoi en file reste refusée', () async {
    await refuse('staff_documents', 'STAFF_DOCUMENT', 'd-1', queued: false);

    expect(await resend(), 0);
    expect(
      (await row('staff_documents', 'd-1'))['sync_status'],
      RecordSyncState.failed.dbValue,
    );
  });

  test('une correction refusée ne repart pas : sa période, rendue à la frise, '
      'se corrige de nouveau', () async {
    // Ce que laisse le refus : le motif sur la période, elle-même intacte.
    await StaffContractSyncDao(db).rejectCorrection(
      contractId: 'c-1',
      replacementId: 'c-2',
      code: 'CONTRACT_START_TAKEN',
      reason: 'Une période commence déjà ce jour',
      nowMs: 5,
    );
    const id = 'STAFF_CONTRACT_CORRECTION:g-1';
    await outbox.enqueue(
      const OutboxEntry(
        id: id,
        aggregateType: 'STAFF_CONTRACT_CORRECTION',
        aggregateId: 'm-1',
        operation: OutboxOperation.create,
        payload: '{}',
        schoolId: 'school-1',
        createdAt: 1,
      ),
    );
    await db.update(
      'outbox',
      {'status': OutboxStatus.syncError.dbValue},
      where: 'id = ?',
      whereArgs: [id],
    );

    expect(await resend(), 0);

    expect((await outbox.byId(id))!.status, OutboxStatus.syncError);
    final period = await row('staff_contracts', 'c-1');
    // Synchronisée et sans correction en vol : la fiche y offre « Corriger ».
    expect(period['sync_status'], RecordSyncState.synced.dbValue);
    expect(period['correction_pending_id'], isNull);
    expect(period['sync_error'], 'Une période commence déjà ce jour');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_contract_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_contract_sync_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_contract_write_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_document_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_document_type_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_member_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_member_write_dao.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_contract_input_mapper.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_repository_impl.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_contract_dto.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_contract_push_dto.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_member_dto.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../offline_full_db.dart';
import '../../staff_fixtures.dart';

/// Un geste de contrat pas encore accepté se voit dans le fichier et se compte
/// au tableau de bord — y compris une correction refusée, dont la période
/// d'origine est, elle, bien synchronisée.
void main() {
  late Database db;
  late StaffContractWriteDao writer;

  setUp(() async {
    db = await openFullOfflineDb();
    writer = StaffContractWriteDao(db);
    await StaffMemberDao(db).applyPulled(
      [StaffMemberDeltaDto.tryParse(staffMemberJson('m-1'))!],
      schoolId: 's-1',
      nowMs: 1,
    );
    await StaffContractDao(db).applyPulled(
      [StaffContractDeltaDto.tryParse(staffContractJson('c-1'))!],
      schoolId: 's-1',
      nowMs: 1,
    );
  });
  tearDown(() async => db.close());

  Future<StaffFileSnapshot> load({List<String>? permissions}) async =>
      (await StaffRepositoryImpl(
        members: StaffMemberDao(db),
        contracts: StaffContractDao(db),
        writer: StaffMemberWriteDao(db),
        documents: StaffDocumentDao(db),
        types: StaffDocumentTypeDao(db),
        syncMeta: SyncMetaDao(db),
        currentUser: CurrentUserContext()..set('u-1', schoolId: 's-1'),
        permissions: () async => permissions,
      ).loadFile()).fold((f) => fail('$f'), (s) => s);

  Future<void> correct(String id, String replacement) => writer.correct(
    request: StaffContractCorrectionRequestDto(
      correctionId: id,
      contractId: 'c-1',
      staffMemberId: 'm-1',
      correctedAt: '2026-09-29T09:00:00.000Z',
      replacement: StaffContractInputMapper.of(
        const StaffContractDraft(
          kind: StaffContractKind.permanent,
          effectiveFrom: '2026-10-01',
          amount: '320',
          currency: 'USD',
        ),
        id: replacement,
        recordedAt: '2026-09-29T09:00:00.000Z',
      ),
      authorId: 'u-1',
    ),
    schoolId: 's-1',
    nowMs: 2,
  );

  test('contrat accepté : rien n attend', () async {
    final file = await load();
    expect(file.contractSyncByMember['m-1'], RecordSyncState.synced);
    expect(file.pendingContracts, 0);
  });

  test('compte sans droit sur la paie : le contrat d un autre ne se voit '
      'pas en attente', () async {
    await correct('k-1', 'c-2');
    final file = await load(permissions: const ['hr.staff.read']);
    expect(file.contractSyncByMember, isEmpty);
    expect(file.pendingContracts, 0);
    final paid = await load(permissions: const ['hr.pay.read']);
    expect(paid.pendingContracts, 1);
  });

  test('correction en attente : un seul geste, pas deux', () async {
    await correct('k-1', 'c-2');
    final file = await load();
    expect(file.contractSyncByMember['m-1'], RecordSyncState.pending);
    expect(file.pendingContracts, 1);
  });

  test('correction refusée : en échec, puis en attente une fois '
      'refaite', () async {
    await correct('k-1', 'c-2');
    await StaffContractSyncDao(db).rejectCorrection(
      contractId: 'c-1',
      replacementId: 'c-2',
      code: 'AMOUNT_REQUIRED',
      reason: 'Montant manquant',
      nowMs: 3,
    );
    final refused = await load();
    expect(refused.contractSyncByMember['m-1'], RecordSyncState.failed);
    expect(refused.pendingContracts, 1);

    await correct('k-2', 'c-3');
    final redone = await load();
    expect(redone.contractSyncByMember['m-1'], RecordSyncState.pending);
    expect(redone.pendingContracts, 1);
  });
}

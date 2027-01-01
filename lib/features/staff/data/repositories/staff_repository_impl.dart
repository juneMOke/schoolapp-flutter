import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/person_name_comparator.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_contract_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_document_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_document_type_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_document_type_mapping.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_member_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_member_write_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_resend_dao.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_local_writer.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_member_input_mapper.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_pull_repository_impl.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_member_push_dto.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_pull_repository.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_repository.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_row.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_timeline_merge.dart';
import 'package:uuid/uuid.dart';

/// Le fichier du personnel lu sur la tablette, modèles convertis en entités
/// ici et nulle part ailleurs (règle n°3).
class StaffRepositoryImpl implements StaffRepository {
  final StaffMemberDao _members;
  final StaffContractDao _contracts;
  final StaffMemberWriteDao _writer;
  final StaffDocumentDao _documents;
  final StaffResendDao? _resend;
  final StaffDocumentTypeDao _types;
  final SyncMetaDao _syncMeta;
  final CurrentUserContext _currentUser;
  final IdGenerator _ids;
  final StaffLocalWriter _local;
  final DateTime Function() _now;

  /// Les droits du compte ouvert ; `null` quand on ne les connaît pas.
  final Future<List<String>?> Function()? _permissions;

  StaffRepositoryImpl({
    required StaffMemberDao members,
    required StaffContractDao contracts,
    required StaffMemberWriteDao writer,
    required StaffDocumentDao documents,
    required StaffDocumentTypeDao types,
    required SyncMetaDao syncMeta,
    required CurrentUserContext currentUser,
    StaffResendDao? resend,
    IdGenerator ids = const IdGenerator(Uuid()),
    SyncEngine? syncEngine,
    Future<List<String>?> Function()? permissions,
    DateTime Function() now = DateTime.now,
  }) : _members = members,
       _contracts = contracts,
       _writer = writer,
       _documents = documents,
       _resend = resend,
       _types = types,
       _syncMeta = syncMeta,
       _currentUser = currentUser,
       _ids = ids,
       _local = StaffLocalWriter(
         currentUser: currentUser,
         syncEngine: syncEngine,
       ),
       _permissions = permissions,
       _now = now;

  /// Faux seulement quand on le sait : sur une tablette partagée, le compte
  /// sans droit sur la paie ne voit ni ne renvoie les contrats d'un autre.
  Future<bool> _readsPay() async =>
      (await _permissions?.call())?.contains(Perm.hrPayRead.wire) ?? true;

  /// Nom → Post-nom → Prénom, accents et casse repliés : `COLLATE NOCASE`
  /// rangerait « Émile » après « Zacharie ».
  static final Comparator<StaffMember> _byName = PersonNameComparator.by(
    lastName: (m) => m.lastName,
    surname: (m) => m.middleName,
    firstName: (m) => m.firstName,
    id: (m) => m.id,
  );

  @override
  Future<Either<Failure, StaffFileSnapshot>> loadFile() async {
    final schoolId = _currentUser.schoolId ?? '';
    if (schoolId.isEmpty) return const Right(StaffFileSnapshot.empty);
    try {
      final local = <String, List<StaffContract>>{};
      for (final row in await _contracts.forSchool(schoolId)) {
        final contract = row.toEntity();
        local.putIfAbsent(contract.staffMemberId, () => []).add(contract);
      }
      final members = [
        for (final row in await _members.listForSchool(schoolId))
          if (row.toEntity() case final member)
            _withLocalContracts(member, local[member.id] ?? const []),
      ]..sort(_byName);
      final sending = await _readsPay()
          ? local
          : const <String, List<StaffContract>>{};
      final documents = <String, List<StaffDocument>>{};
      for (final row in await _documents.listForSchool(schoolId)) {
        final document = row.toEntity();
        documents.putIfAbsent(document.staffMemberId, () => []).add(document);
      }
      final syncedAt = await _syncMeta.getSyncedAt(
        staffCursorKey(kStaffMembersResource, schoolId),
      );
      return Right(
        StaffFileSnapshot(
          members: members,
          documentsByMember: documents,
          contractSyncByMember: {
            for (final MapEntry(:key, :value) in sending.entries)
              key: value
                  .map((contract) => contract.sendState)
                  .reduce(StaffFileRow.worse),
          },
          pendingContracts: sending.values.fold(
            0,
            (sum, contracts) => sum + _unsent(contracts),
          ),
          documentTypes: [
            for (final type in await _types.forSchool(schoolId))
              type.toEntity(),
          ],
          hasEverSynced: syncedAt != null,
        ),
      );
    } catch (e) {
      return Left(StorageFailure('Lecture du fichier du personnel : $e'));
    }
  }

  /// Une correction tient en deux lignes, la corrigée et son remplaçant : c'est
  /// un seul geste, compté sur le remplaçant — ou sur elle, si elle annule.
  static int _unsent(List<StaffContract> contracts) {
    final open = contracts
        .where((c) => c.syncState != RecordSyncState.synced)
        .length;
    final refused = contracts.where((c) => c.correctionRefused).length;
    final cancels = open == 0 && contracts.any((c) => c.correctionPending);
    return open + refused + (cancels ? 1 : 0);
  }

  @override
  Future<Either<Failure, StaffMember>> findMember(String staffMemberId) async {
    try {
      final row = await _members.find(staffMemberId);
      if (row == null) {
        return const Left(NotFoundFailure('Agent inconnu sur la tablette'));
      }
      final local = [
        for (final contract in await _contracts.forMember(staffMemberId))
          contract.toEntity(),
      ];
      return Right(_withLocalContracts(row.toEntity(), local));
    } catch (e) {
      return Left(StorageFailure('Lecture de la fiche : $e'));
    }
  }

  @override
  Future<Either<Failure, String>> saveMember(StaffMemberDraft draft) async {
    final session = _local.session();
    if (session == null) return const Left(StaffLocalWriter.noSession);
    final now = _now();
    var id = draft.id;
    StaffMemberInputDto? input;
    try {
      final row = (await _members.find(draft.id))?.row;
      input = StaffMemberInputMapper.of(
        draft,
        clientUpdatedAt: now.toUtc().toIso8601String(),
        gradeKnown: row?['grade'] != null,
      );
      if (input == null) {
        return const Left(ValidationFailure('Fiche incomplète'));
      }
      if (row?['sync_error_code'] == StaffMemberWriteDao.idConflictCode) {
        id = _ids.newId();
        await _writer.rekey(oldId: draft.id, newId: id);
        input = input.withId(id);
      }
    } catch (e) {
      return Left(StorageFailure('Écriture de la fiche : $e'));
    }
    final request = StaffMemberSyncRequestDto(
      staffMember: input,
      authorId: session.authorId,
    );
    final written = await _local.run(
      'Écriture de la fiche',
      () => _writer.save(
        request: request,
        schoolId: session.schoolId,
        nowMs: now.millisecondsSinceEpoch,
      ),
    );
    return written.map((_) => id);
  }

  @override
  Future<Either<Failure, int>> resend(String staffMemberId) async {
    final dao = _resend;
    final session = _local.session();
    if (session == null || dao == null) {
      return const Left(StaffLocalWriter.noSession);
    }
    var count = 0;
    var id = staffMemberId;
    final row = await _refused(staffMemberId);
    if (row != null) {
      // La fiche repart par le même chemin que depuis sa page : une horloge
      // neuve, et un autre identifiant si le sien était pris.
      final saved = await saveMember(StaffMemberDraft.of(row));
      saved.fold((_) {}, (written) {
        id = written;
        count++;
      });
    }
    final withContracts = await _readsPay();
    final written = await _local.run('Renvoi de la fiche', () async {
      count += await dao.resend(
        id,
        schoolId: session.schoolId,
        nowMs: _now().millisecondsSinceEpoch,
        withContracts: withContracts,
      );
    });
    return written.map((_) => count);
  }

  /// La fiche si le serveur l'a refusée, sinon `null`.
  Future<StaffMember?> _refused(String staffMemberId) async {
    try {
      final member = (await _members.find(staffMemberId))?.toEntity();
      return member?.syncState == RecordSyncState.failed ? member : null;
    } catch (_) {
      return null;
    }
  }

  /// La frise de la fiche complétée par les périodes que le poste connaît
  /// mieux qu'elle — sans quoi un contrat posé hors ligne n'apparaîtrait
  /// nulle part.
  static StaffMember _withLocalContracts(
    StaffMember member,
    List<StaffContract> local,
  ) => local.isEmpty
      ? member
      : member.withContracts(StaffTimelineMerge.merge(member.contracts, local));
}

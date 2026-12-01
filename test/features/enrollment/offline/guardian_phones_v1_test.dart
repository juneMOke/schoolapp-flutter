import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/review_note.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_ack_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_dao_support.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/guardian_probe_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_pull_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_models.dart';

import '../../offline_full_db.dart';

/// Tuteurs, refonte Inscriptions v1 : trois numéros dont un principal (R11),
/// un numéro = un parent (R13, E.164 complet), même tuteur deux fois (R14),
/// tuteur principal stocké, accusé `parentConflicts`.
void main() {
  late Database db;

  setUp(() async => db = await openFullOfflineDb());
  tearDown(() async => db.close());

  ParentDraft draft(
    String id, {
    String? phone,
    List<String> secondaries = const [],
    bool? primary,
    String lastName = 'Kabongo',
    bool linked = false,
  }) => ParentDraft(
    parent: ParentLocalModel(
      id: id,
      firstName: 'Joseph',
      lastName: lastName,
      surname: 'Mwamba',
      phoneNumber: phone,
    ),
    relationshipType: 'FATHER',
    secondaryPhones: secondaries,
    primaryGuardian: primary,
    linkedToExisting: linked,
  );

  Future<void> save(List<ParentDraft> parents, {String student = 'stu-1'}) =>
      EnrollmentDraftDao(db).replaceDraftParents(
        student,
        parents,
        nowMs: 1,
        enforcePhoneUniqueness: true,
      );

  Future<void> seedDossier() async {
    await db.insert('students', {
      'id': 'stu-1',
      'first_name': 'Daniel',
      'last_name': 'Kabongo',
      'gender': 'MALE',
      'date_of_birth': '2013-09-10',
      'sync_status': 'DRAFT',
      'updated_at': 1,
    });
    await db.insert('enrollments', {
      'id': 'e1',
      'student_id': 'stu-1',
      'enrollment_type': 'NEW_ENROLLMENT',
      'status': 'IN_PROGRESS',
      'academic_year_id': 'ay-1',
      'enrollment_date': '2026-09-01',
      'sync_status': 'PENDING_SYNC',
      'updated_at': 1,
    });
  }

  group('écriture', () {
    test('secondaires et tuteur principal relus au détail', () async {
      await seedDossier();
      await save([
        draft('p1', phone: '+243816939060', secondaries: ['+243991234567']),
        draft('p2', phone: '+243822222222', primary: true, lastName: 'Mbuyi'),
      ]);
      final detail = await EnrollmentReadDao(db).getDetail('e1');
      final byId = {for (final p in detail!.parents) p.id: p};
      expect(byId['p1']!.secondaryPhones, ['+243991234567']);
      expect(byId['p1']!.primaryGuardian, isFalse);
      expect(byId['p2']!.primaryGuardian, isTrue);
    });

    test('au plus deux secondaires, jamais le principal en double', () async {
      await save([
        draft(
          'p1',
          phone: '+243816939060',
          secondaries: [
            '0816939060',
            '+243991234567',
            '+243991234567',
            '+243990000001',
            '+243990000002',
          ],
        ),
      ]);
      expect(await secondaryPhonesOf(db, 'p1'), [
        '+243991234567',
        '+243990000001',
      ]);
    });

    test('R13 : un secondaire déjà à un autre parent est refusé', () async {
      await save([draft('owner', phone: '+243991234567')], student: 'stu-9');
      await expectLater(
        save([
          draft('p1', phone: '+243816939060', secondaries: ['0991234567']),
        ]),
        throwsA(isA<ParentPhoneConflictException>()),
      );
    });

    test(
      'R13 : le principal d\'un autre trouvé dans ses SECONDAIRES',
      () async {
        await save([
          draft(
            'owner',
            phone: '+243811111111',
            secondaries: ['+243991234567'],
          ),
        ], student: 'stu-9');
        await expectLater(
          save([draft('p1', phone: '+243991234567')]),
          throwsA(isA<ParentPhoneConflictException>()),
        );
      },
    );

    test(
      'R13 compare l\'E.164 complet : +242 et +243 ne se confondent pas',
      () async {
        await save([draft('owner', phone: '+242816939060')], student: 'stu-9');
        await save([draft('p1', phone: '+243816939060')]);
        expect(await findParentIdByPhone(db, '+243816939060'), 'p1');
        expect(await findParentIdByPhone(db, '+242816939060'), 'owner');
      },
    );

    test(
      'R13 entre deux tuteurs du même élève : refusé avant écriture',
      () async {
        await expectLater(
          save([
            draft('p1', phone: '+243816939060'),
            draft('p2', phone: '+243991234567', secondaries: ['0816939060']),
          ]),
          throwsA(
            isA<GuardianInputContradictionException>().having(
              (e) => e.code,
              'code',
              GuardianInputContradictionException.sharedPhone,
            ),
          ),
        );
        expect(await db.query('student_parent'), isEmpty);
      },
    );

    test('R14 : le même tuteur deux fois sur l\'élève', () async {
      await expectLater(
        save([draft('p1'), draft('p1', lastName: 'Autre')]),
        throwsA(
          isA<GuardianInputContradictionException>().having(
            (e) => e.code,
            'code',
            GuardianInputContradictionException.duplicateGuardian,
          ),
        ),
      );
    });

    test('deux tuteurs principaux : refusé avant écriture', () async {
      await expectLater(
        save([
          draft('p1', primary: true),
          draft('p2', primary: true, lastName: 'Mbuyi'),
        ]),
        throwsA(isA<GuardianInputContradictionException>()),
      );
    });

    test('changer de tuteur principal démote l\'ancien', () async {
      await save([draft('p1', primary: true), draft('p2', lastName: 'Mbuyi')]);
      await save([
        draft('p1', primary: false),
        draft('p2', lastName: 'Mbuyi', primary: true),
      ]);
      final rows = await db.query(
        'student_parent',
        where: 'primary_guardian = 1',
      );
      expect(rows.single['parent_id'], 'p2');
    });
  });

  group('accusé parentConflicts', () {
    Map<String, dynamic> ack(List<Map<String, dynamic>> conflicts) => {
      'enrollment': {'id': 'e1'},
      'student': {'id': 'stu-1'},
      'parentConflicts': conflicts,
    };

    test(
      'le principal refusé : le premier secondaire monte, note posée',
      () async {
        await seedDossier();
        await save([
          draft('p1', phone: '+243816939060', secondaries: ['+243991234567']),
        ]);
        await EnrollmentAckDao(db).applyEnrollmentAck(
          EnrollmentAggregateResponse.fromJson(
            ack([
              {
                'parentClientId': 'p1',
                'canonicalParentId': 'p1',
                'phone': '+243816939060',
                'ownerName': 'Mbuyi Tshala Antoine',
                'code': 'PHONE_OWNED_BY_OTHER_PARENT',
              },
            ]),
          ),
          enrollmentId: 'e1',
          nowMs: 2,
        );
        final parent = await db.query('parents', where: "id = 'p1'");
        expect(parent.single['phone_number'], '+243991234567');
        expect(await secondaryPhonesOf(db, 'p1'), isEmpty);
        final note = await db.query('enrollments', columns: ['review_note']);
        expect(
          ReviewNote.decode(note.single['review_note'] as String?).single,
          const ReviewNoteItem(
            ReviewNoteItem.phoneOwnedByOtherParent,
            phone: '+243816939060',
            ownerName: 'Mbuyi Tshala Antoine',
          ),
        );
      },
    );

    test('un accusé sans conflit lève la note', () async {
      await seedDossier();
      await db.update('enrollments', {'review_note': '[]x'});
      await EnrollmentAckDao(db).applyEnrollmentAck(
        EnrollmentAggregateResponse.fromJson(ack(const [])),
        enrollmentId: 'e1',
        nowMs: 2,
      );
      final note = await db.query('enrollments', columns: ['review_note']);
      expect(note.single['review_note'], isNull);
    });
  });

  group('fil', () {
    test('phones : principal en tête, un seul primary ; primaryGuardian', () {
      const payload = ParentPayload(
        clientId: 'p1',
        firstName: 'Joseph',
        lastName: 'Kabongo',
        phoneNumber: '+243816939060',
        relationshipType: 'FATHER',
        secondaryPhones: ['+243991234567'],
        primaryGuardian: true,
      );
      final restored = ParentPayload.fromJson(payload.toJson());
      final json = EnrollmentAggregateRequest(
        EnrollmentCommand(
          enrollment: const EnrollmentPayload(
            id: 'e1',
            enrollmentType: 'NEW_ENROLLMENT',
            status: 'IN_PROGRESS',
            academicYearId: 'ay-1',
            enrollmentDate: '2026-09-01',
          ),
          student: const StudentPayload(
            id: 'stu-1',
            firstName: 'Daniel',
            lastName: 'Kabongo',
            surname: 'Mwamba',
            gender: 'MALE',
            dateOfBirth: '2013-09-10',
            birthPlace: 'Kinshasa',
            nationality: 'CD',
          ),
          parents: [restored],
          emitDocument: true,
        ),
      ).toJson();
      final parent = (json['parents'] as List).single as Map<String, dynamic>;
      expect(parent['phoneNumber'], '+243816939060');
      expect(parent['phones'], [
        {'number': '+243816939060', 'primary': true},
        {'number': '+243991234567', 'primary': false},
      ]);
      expect(parent['primaryGuardian'], isTrue);
    });

    test('un payload figé avant la v1 : aucun secondaire, rien de désigné', () {
      final legacy = ParentPayload.fromJson({
        'clientId': 'p1',
        'firstName': 'Joseph',
        'lastName': 'Kabongo',
        'phoneNumber': '+243816939060',
        'relationshipType': 'FATHER',
      });
      expect(legacy.secondaryPhones, isEmpty);
      expect(legacy.primaryGuardian, isNull);
    });

    test('snapshot : phones lus sous les deux formes, principal en tête', () {
      final asMaps = ParentSnapshotDto.fromJson({
        'id': 'p1',
        'lastName': 'Kabongo',
        'relationshipType': 'FATHER',
        'phoneNumber': '+243816939060',
        'phones': [
          {'number': '+243991234567', 'primary': false},
          {'number': '+243816939060', 'primary': true},
        ],
        'primaryGuardian': true,
      });
      expect(asMaps.phones, ['+243816939060', '+243991234567']);
      expect(asMaps.secondaryPhones, ['+243991234567']);
      expect(asMaps.primaryGuardian, isTrue);
      final silent = ParentSnapshotDto.fromJson({
        'id': 'p1',
        'lastName': 'Kabongo',
        'relationshipType': 'FATHER',
      });
      expect(silent.phones, isNull);
    });
  });

  group('sonde', () {
    test('propriétaire d\'un numéro secondaire, soi-même exclu', () async {
      await save([
        draft('owner', phone: '+243811111111', secondaries: ['+243991234567']),
      ], student: 'stu-9');
      final dao = GuardianProbeDao(db);
      expect((await dao.ownerOfPhone('0991234567'))?.id, 'owner');
      expect(await dao.ownerOfPhone('0991234567', excludedId: 'owner'), isNull);
    });

    test('homonyme exact, casse et espaces repliés', () async {
      await save([draft('owner')], student: 'stu-9');
      final dao = GuardianProbeDao(db);
      expect(
        (await dao.homonymOf(
          lastName: ' kabongo',
          surname: 'MWAMBA',
          firstName: 'joseph ',
        ))?.id,
        'owner',
      );
      expect(
        await dao.homonymOf(
          lastName: 'Kabongo',
          surname: '',
          firstName: 'Joseph',
        ),
        isNull,
      );
    });
  });
}

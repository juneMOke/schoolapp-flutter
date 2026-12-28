import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_board_dao.dart';
import 'package:school_app_flutter/features/classes/data/datasources/offline/classroom_local_data_source.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_member_dto.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_reason.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../classes_v2_fixtures.dart';

void main() {
  late Database db;

  setUp(() async => db = await openSchoolDb());
  tearDown(() => db.close());

  Future<ClassesBoard> read() => ClassesBoardDao(db).read(kYear);

  Future<void> place(String id, String classroomId, {String? placement}) =>
      ClassroomLocalDataSource(db).upsertMembers(
        members: [
          ClassroomMemberDto.fromJson(
            memberJson(id, classroomId, placement: placement),
          ),
        ],
        syncedAt: 1,
      );

  test('l’état d’un niveau suit ses classes et ses inscrits', () async {
    await seedLevel(db);
    for (final id in ['a', 'b', 'c']) {
      await seedStudent(db, id);
    }
    BoardLevel level(ClassesBoard board) => board.level(kLevel)!;
    expect(level(await read()).distribution, LevelDistribution.toDistribute);

    await place('a', '$kLevel-A');
    expect(level(await read()).distribution, LevelDistribution.newcomers);
    await place('b', '$kLevel-A');
    await place('c', '$kLevel-A');
    final uneven = level(await read());
    expect(uneven.distribution, LevelDistribution.uneven);
    expect(uneven.gap, 3);
    await place('c', '$kLevel-B');
    expect(level(await read()).distribution, LevelDistribution.balanced);
  });

  test('une classe unique le reste, même avec un élève à placer', () async {
    await seedLevel(db, classrooms: const ['A']);
    await seedStudent(db, 'a');
    final level = (await read()).level(kLevel)!;
    expect(level.distribution, LevelDistribution.single);
    expect(level.needsWork, isTrue);
  });

  test('l’élève désactivé garde sa classe et sort de l’effectif', () async {
    await seedLevel(db);
    await seedStudent(db, 'a');
    await seedStudent(db, 'b');
    await place('a', '$kLevel-A');
    for (final id in ['a', 'b']) {
      await db.insert('enrollment_suspensions', {
        'id': 'sus-$id',
        'school_id': kSchool,
        'enrollment_id': 'e-$id',
        'student_id': id,
        'academic_year_id': kYear,
        'suspended_at': '2026-12-01T08:00:00Z',
        'reason': 'MEDICAL',
        'updated_at': 1,
      });
    }
    final level = (await read()).level(kLevel)!;
    expect(level.classes.first.load.total, 0);
    expect(
      level.classes.first.suspended.single.suspension!.reason,
      SuspensionReason.medical,
    );
    expect(level.unplaced, isEmpty, reason: 'un désactivé ne se place pas');
  });

  test('sans les inscriptions, le statut du membre suffit', () async {
    await seedLevel(db);
    await ClassroomLocalDataSource(db).upsertMembers(
      members: [
        ClassroomMemberDto.fromJson(
          memberJson('x', '$kLevel-A', status: 'INACTIVE'),
        ),
      ],
      syncedAt: 1,
    );
    final student = (await read()).classes.first.students.single;
    expect(student.isSuspended, isTrue);
    expect(student.suspension!.reason, isNull);
    expect(student.matricule, 'MAT-x');
  });

  test('toutes ses inscriptions annulées, l’élève disparaît', () async {
    await seedLevel(db);
    await seedStudent(db, 'a', status: 'CANCELLED');
    await place('a', '$kLevel-A');
    expect((await read()).classes.first.students, isEmpty);

    await db.insert('enrollments', {
      'id': 'e-a-2',
      'student_id': 'a',
      'academic_year_id': kYear,
      'school_level_id': kLevel,
      'enrollment_type': 'RE_ENROLLMENT',
      'status': 'COMPLETED',
      'enrollment_date': '2026-10-01',
      'sync_status': 'SYNCED',
    });
    expect((await read()).classes.first.students, hasLength(1));
  });

  test('brouillon et pré-inscription ne sont pas à placer', () async {
    await seedLevel(db);
    await seedStudent(db, 'a', status: 'PRE_REGISTERED');
    await seedStudent(db, 'b', status: 'IN_PROGRESS', syncStatus: 'DRAFT');
    expect((await read()).level(kLevel)!.unplaced, isEmpty);
  });

  test('le placement et le responsable principal sont lus', () async {
    await seedLevel(db);
    await seedStudent(db, 'a');
    await place('a', '$kLevel-A', placement: 'MANUAL');
    for (final (id, primary) in [('p1', 0), ('p2', 1)]) {
      await db.insert('parents', {
        'id': id,
        'first_name': 'Parent',
        'last_name': id.toUpperCase(),
        'phone_number': '+243810000000',
      });
      await db.insert('student_parent', {
        'student_id': 'a',
        'parent_id': id,
        'relationship_type': 'MOTHER',
        'primary_guardian': primary,
      });
    }
    final student = (await read()).classes.first.students.single;
    expect(student.placement, StudentPlacement.manual);
    expect(student.guardian!.lastName, 'P2');
    expect(student.guardian!.relationship, 'MOTHER');
  });

  test('les options se rangent sous Humanités, dans l’ordre', () async {
    await seedLevel(db);
    await seedLevel(
      db,
      id: 'sci',
      name: '1ère scientifique',
      code: 'HG-SCI-1',
      cycleId: 'c-sci',
      cycleName: 'Scientifique',
      cycleCode: 'HG-SCI',
      order: 2,
    );
    await seedLevel(
      db,
      id: 'meca',
      name: '1ère mécanique',
      code: 'HT-MECA-1',
      cycleId: 'c-meca',
      cycleName: 'Mécanique',
      cycleCode: 'HT-MECA',
      order: 3,
    );
    await seedLevel(
      db,
      id: 'cteb',
      name: '7ème',
      code: 'CTEB7',
      cycleId: 'c-cteb',
      cycleName: 'CTEB',
      cycleCode: 'CTEB',
      order: 1,
    );
    final cycles = (await read()).cycles;
    expect(cycles.map((c) => c.family), [
      CycleFamily.primaire,
      CycleFamily.cteb,
      CycleFamily.humanites,
    ]);
    expect(cycles.last.levels.map((l) => l.id), ['sci', 'meca']);
  });

  test('réduit aux classes d’un enseignant', () async {
    await seedLevel(db);
    await seedStudent(db, 'a');
    final board = (await read()).restrictedTo({'$kLevel-B'});
    expect(board.classes.map((c) => c.letter), ['B']);
    expect(board.levels.single.unplaced, isEmpty);
  });
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_past_year_source.dart';
import 'package:school_app_flutter/features/classes/data/datasources/offline/classroom_member_pull_api.dart';
import 'package:school_app_flutter/features/classes/data/datasources/offline/classroom_pull_api.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_reason.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../core/offline/offline_full_test_db.dart';

class _Classrooms extends Mock implements ClassroomPullApi {}

class _Members extends Mock implements ClassroomMemberPullApi {}

void main() {
  late Database db;
  setUp(() async => db = await openFullOfflineDb());
  tearDown(() async => db.close());

  // TB8, TB10 : le motif et la date d'un inactif de l'an dernier.
  test('les périodes de l’année passée donnent motif et date', () async {
    await db.insert('ref_school_level_groups', {
      'id': 'g', 'academic_year_id': 'ay-0', 'name': 'Primaire', //
      'code': 'PRIM', 'display_order': 1,
    });
    await db.insert('ref_school_levels', {
      'id': 'l', 'level_group_id': 'g', 'name': '1ère', //
      'code': 'P1', 'display_order': 1,
    });
    Map<String, Object?> member(String id, String status) => {
      'id': 'm-$id', 'classroom_id': 'a', 'student_id': id, //
      'academic_year_id': 'ay-0', 'student_first_name': 'Jean',
      'student_last_name': 'KABEYA', 'student_gender': 'MALE',
      'status': status,
    };
    await db.insert('classroom_year_snapshots', {
      'academic_year_id': 'ay-0',
      'payload': jsonEncode({
        'classrooms': [
          {
            'id': 'a', 'name': '1ère A', 'school_level_id': 'l', //
            'academic_year_id': 'ay-0',
          },
        ],
        'members': [member('s1', 'INACTIVE'), member('s2', 'ACTIVE')],
      }),
      'fetched_at': 1,
    });
    for (final id in ['s1', 's2']) {
      await db.insert('enrollment_suspensions', {
        'id': 'p-$id', 'enrollment_id': 'e-$id', 'student_id': id, //
        'academic_year_id': 'ay-0', 'reason': 'DROPPED_OUT',
        'suspended_at': '2026-03-01T08:00:00Z',
        'school_id': 'e', 'updated_at': 1,
      });
    }
    final kept = await ClassesPastYearSource(
      db: db,
      classrooms: _Classrooms(),
      members: _Members(),
      requiredAuth: const {},
    ).read('ay-0');
    final room = kept!.$1.classes.single;
    expect(room.active.map((s) => s.id), ['s2']);
    final left = room.students.singleWhere((s) => s.id == 's1');
    expect(left.suspension!.reason, SuspensionReason.droppedOut);
    expect(left.suspension!.since, isNotNull);
  });
}

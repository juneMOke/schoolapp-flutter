import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/features/hr_presence/data/local/hr_absence_retention_dao.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_gesture_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_lock_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_settings_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_write_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_contract_dao.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_attendance_repository_impl.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_local_writer.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_settings.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_repository.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_attendance_editor.dart';
import 'package:school_app_flutter/core/presence/domain/presence_rules.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/offline/offline_full_test_db.dart';

class _MockStaff extends Mock implements StaffRepository {}

/// U3 : un jour validé accepte encore une justification, jusqu'à la clôture
/// du mois — et rien d'autre.
void main() {
  const day = '2026-09-04';
  final editor = StaffAttendanceEditor(
    PresenceRules(StaffAttendanceSettings.defaults),
  );
  final absent = editor.mark(
    StaffAttendanceEditor.blank(staffMemberId: 'a-1', workDate: day),
    PresenceStatus.absent,
    ClockTime.tryParse('08:00')!,
  );
  final justified = editor.justify(
    absent,
    StaffAttendanceJustification(reason: StaffAbsenceReason.values.first),
  );

  late Database db;
  late DateTime now;
  late StaffAttendanceRepositoryImpl repo;

  setUp(() async {
    db = await openFullOfflineDb();
    now = DateTime.utc(2026, 9, 4, 8);
    final user = CurrentUserContext()..set('u-1', schoolId: 's');
    repo = StaffAttendanceRepositoryImpl(
      staff: _MockStaff(),
      records: StaffAttendanceDao(db),
      writer: StaffAttendanceWriteDao(db),
      locks: StaffAttendanceLockDao(db),
      gestures: StaffAttendanceGestureDao(db),
      settings: StaffAttendanceSettingsDao(db),
      contracts: StaffContractDao(db),
      local: StaffLocalWriter(currentUser: user),
      ids: const IdGenerator(Uuid()),
      now: () => now,
    );
  });
  tearDown(() => db.close());

  Future<void> later() async => now = now.add(const Duration(minutes: 5));

  Future<List<String>> queue() async => [
    for (final row in await db.query(
      'outbox',
      columns: ['aggregate_type'],
      orderBy: 'created_at, rowid',
    ))
      row['aggregate_type']! as String,
  ];

  test('la justification passe ; un statut changé reste refusé', () async {
    await repo.saveRecords([absent]);
    await later();
    await repo.recordGesture(StaffAttendanceGesture.validateDay, day);
    await later();
    expect(
      await repo.saveRecords([justified]),
      const Right<dynamic, Unit>(unit),
    );

    final present = editor.setArrival(absent, ClockTime.tryParse('07:30')!);
    expect((await repo.saveRecords([present])).isLeft(), isTrue);
  });

  test('le pointage en file garde son rang devant la validation', () async {
    await repo.saveRecords([absent]);
    await later();
    await repo.recordGesture(StaffAttendanceGesture.validateDay, day);
    await later();
    await repo.saveRecords([justified]);
    expect(await queue(), ['STAFF_ATTENDANCE', 'STAFF_ATTENDANCE_GESTURE']);
  });

  test('justifié pendant l\'envoi : l\'accusé de l\'ancien contenu n\'efface '
      'pas le motif', () async {
    await repo.saveRecords([absent]);
    final outbox = OutboxDao(db);
    final inFlight = (await outbox.pendingAll()).single;
    await repo.saveRecords([justified]);
    await outbox.markAcked(inFlight.id, expectedCreatedAt: inFlight.createdAt);
    await outbox.deleteAcked();
    expect(
      (await outbox.pendingAll()).single.payload,
      contains(StaffAbsenceReason.values.first.wire),
    );
  });

  test(
    'justifier défait « Retenir » ; retirer le motif ne le rend pas',
    () async {
      await repo.saveRecords([absent]);
      final choices = HrAbsenceRetentionDao(db);
      await choices.retain('s', [(staffMemberId: 'a-1', day: day)], nowMs: 1);
      await repo.saveRecords([justified]);
      expect(await choices.ofMonth('s', '2026-09'), isEmpty);
      await repo.saveRecords([absent]);
      expect(await choices.ofMonth('s', '2026-09'), isEmpty);
    },
  );

  test('mois clos : la justification est refusée', () async {
    await repo.saveRecords([absent]);
    await later();
    await repo.recordGesture(StaffAttendanceGesture.closeMonth, '2026-09-01');
    expect((await repo.saveRecords([justified])).isLeft(), isTrue);
  });
}

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_lock.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_settings.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_attendance_repository.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_commands.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_notice.dart';

import '../../staff_builders.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';

class _MockSave extends Mock implements SaveStaffAttendanceUseCase {}

class _MockGesture extends Mock
    implements RecordStaffAttendanceGestureUseCase {}

class _MockSettings extends Mock
    implements SaveStaffAttendanceSettingsUseCase {}

const _day = '2026-09-29';

StaffAttendanceSnapshot _snapshot({
  Map<String, Map<String, StaffAttendanceRecord>> records = const {},
  bool validated = false,
}) => StaffAttendanceSnapshot(
  members: [
    member('m-1', contracts: [period(StaffContractKind.permanent)]),
    member(
      'm-2',
      firstName: 'Élodie',
      contracts: [period(StaffContractKind.permanent)],
    ),
  ],
  records: records,
  locks: {
    if (validated)
      StaffAttendanceSnapshot.lockKey(
        StaffAttendanceLockKind.day,
        _day,
      ): const StaffAttendanceLock(
        kind: StaffAttendanceLockKind.day,
        periodStart: _day,
        locked: true,
      ),
  },
  settings: StaffAttendanceSettings.defaults,
  hasEverSynced: true,
);

void main() {
  late _MockSave save;
  late _MockGesture gesture;
  late StaffAttendanceCommands commands;

  setUpAll(() => registerFallbackValue(StaffAttendanceGesture.validateDay));

  setUp(() {
    save = _MockSave();
    gesture = _MockGesture();
    commands = StaffAttendanceCommands(
      save: save,
      gesture: gesture,
      settings: _MockSettings(),
      // 08:05, au-delà de 07:30 + 10 min.
      now: () => DateTime(2026, 9, 29, 8, 5),
    );
    when(() => save(any())).thenAnswer((_) async => const Right(unit));
    when(
      () => gesture(any(), any()),
    ).thenAnswer((_) async => const Right(unit));
  });

  StaffDayRegister registerOf(StaffAttendanceSnapshot snapshot) =>
      StaffDayRegister.build(snapshot, day: _day, query: StaffDayQuery.none);

  List<StaffAttendanceRecord> saved() =>
      verify(() => save(captureAny())).captured.single
          as List<StaffAttendanceRecord>;

  test(
    'un toucher sur « à pointer » pose présent à l\'heure de début',
    () async {
      final snapshot = _snapshot();

      await commands.cycle(snapshot, registerOf(snapshot).all.first);

      final record = saved().single;
      expect(record.status, PresenceStatus.present);
      expect(record.arrival, ClockTime.tryParse('07:30'));
      expect(record.staffMemberId, 'm-1');
      expect(record.workDate, _day);
    },
  );

  test('retoucher le statut actif l\'efface, et le dit', () async {
    final present = StaffAttendanceRecord(
      id: 'r-1',
      staffMemberId: 'm-1',
      workDate: _day,
      status: PresenceStatus.present,
      arrival: ClockTime.tryParse('07:30'),
    );
    final snapshot = _snapshot(
      records: {
        'm-1': {_day: present},
      },
    );

    final notice = await commands.choose(
      snapshot,
      registerOf(snapshot).all.first,
      PresenceStatus.present,
    );

    expect(saved().single.status, PresenceStatus.none);
    expect(notice?.kind, StaffAttendanceNoticeKind.cleared);
  });

  test('un jour validé refuse le geste sans rien écrire', () async {
    final snapshot = _snapshot(validated: true);

    final notice = await commands.cycle(
      snapshot,
      registerOf(snapshot).all.first,
    );

    expect(notice?.kind, StaffAttendanceNoticeKind.dayFrozen);
    verifyNever(() => save(any()));
  });

  test('valider en marquant les restants : les pointages partent AVANT le '
      'geste', () async {
    final snapshot = _snapshot();

    final notice = await commands.validateDay(
      snapshot,
      registerOf(snapshot),
      markRemaining: true,
    );

    verifyInOrder([
      () => save(any(that: hasLength(2))),
      () => gesture(StaffAttendanceGesture.validateDay, _day),
    ]);
    expect(notice?.kind, StaffAttendanceNoticeKind.reportValidated);
  });

  test('un refus local DAY_LOCKED se lit « jour figé »', () async {
    when(() => save(any())).thenAnswer(
      (_) async => const Left(ValidationFailure(kStaffDayLockedCode)),
    );
    final snapshot = _snapshot();

    final register = registerOf(snapshot);

    final notice = await commands.markUnmarked(
      snapshot,
      register,
      register.shownUnmarked,
      PresenceStatus.present,
    );

    expect(notice?.kind, StaffAttendanceNoticeKind.dayFrozen);
  });

  group('« Annuler »', () {
    final justified = StaffAttendanceRecord(
      id: 'r-1',
      staffMemberId: 'm-1',
      workDate: _day,
      status: PresenceStatus.late,
      arrival: ClockTime.tryParse('07:55'),
      departure: ClockTime.tryParse('12:30'),
      lateMinutes: 25,
      justification: StaffAttendanceJustification(
        reason: StaffAbsenceReason.values.first,
        note: 'Certificat remis',
      ),
    );

    test('« Arrivé » prend l\'heure de la tablette, annoncée', () async {
      final snapshot = _snapshot();
      final notice = await commands.arrive(
        snapshot,
        registerOf(snapshot).all.first,
        isToday: true,
      );
      expect(notice?.kind, StaffAttendanceNoticeKind.markedLate);
      expect(notice?.time, ClockTime.tryParse('08:05'));
      expect(saved().single.lateMinutes, 35);
    });

    test('un jour passé compte l\'arrivée au début des cours', () async {
      final snapshot = _snapshot();
      final notice = await commands.arrive(
        snapshot,
        registerOf(snapshot).all.first,
        isToday: false,
      );
      expect(notice?.kind, StaffAttendanceNoticeKind.markedPresent);
      expect(notice?.time, snapshot.settings.start);
    });

    test('remet l\'état exact : heures, retard et justification', () async {
      final snapshot = _snapshot(
        records: {
          'm-1': {_day: justified},
        },
      );
      final notice = await commands.markAbsent(
        snapshot,
        registerOf(snapshot).all.first,
        null,
      );
      expect(notice?.kind, StaffAttendanceNoticeKind.markedAbsent);
      clearInteractions(save);

      await commands.undo(snapshot, notice!);
      expect(saved().single, justified);
    });

    test('« Tous présents » se défait d\'un geste', () async {
      final snapshot = _snapshot();
      final register = registerOf(snapshot);
      final notice = await commands.markUnmarked(
        snapshot,
        register,
        register.shownUnmarked,
        PresenceStatus.present,
      );
      clearInteractions(save);

      await commands.undo(snapshot, notice!);
      expect(
        saved().map((record) => record.status),
        everyElement(PresenceStatus.none),
      );
    });

    test('refusé si le jour a été validé entre-temps', () async {
      final open = _snapshot();
      final notice = await commands.arrive(
        open,
        registerOf(open).all.first,
        isToday: true,
      );
      clearInteractions(save);
      final refused = await commands.undo(_snapshot(validated: true), notice!);
      expect(refused?.kind, StaffAttendanceNoticeKind.dayFrozen);
      verifyNever(() => save(any()));
    });
  });

  group('pointer les non pointés', () {
    test('présents à l\'heure de début, et annonce combien', () async {
      final snapshot = _snapshot();
      final register = registerOf(snapshot);

      final notice = await commands.markUnmarked(
        snapshot,
        register,
        register.shownUnmarked,
        PresenceStatus.present,
      );

      expect(notice?.kind, StaffAttendanceNoticeKind.remainingMarked);
      expect(notice?.count, 2);
      expect(
        saved().map((record) => record.arrival),
        everyElement(snapshot.settings.start),
      );
    });

    test('absents : sans heure d\'arrivée, annonce à part', () async {
      final snapshot = _snapshot();
      final register = registerOf(snapshot);

      final notice = await commands.markUnmarked(
        snapshot,
        register,
        register.shownUnmarked,
        PresenceStatus.absent,
      );

      expect(notice?.kind, StaffAttendanceNoticeKind.remainingMarkedAbsent);
      final records = saved();
      expect(records.map((r) => r.status), everyElement(PresenceStatus.absent));
      expect(records.map((r) => r.arrival), everyElement(isNull));
    });

    test('seulement les lignes données (les affichées)', () async {
      final snapshot = _snapshot();
      final register = registerOf(snapshot);

      final notice = await commands.markUnmarked(
        snapshot,
        register,
        register.shownUnmarked.take(1).toList(),
        PresenceStatus.present,
      );

      expect(notice?.count, 1);
      expect(saved(), hasLength(1));
    });

    test('rien à pointer : aucun envoi', () async {
      final snapshot = _snapshot();
      final register = registerOf(snapshot);

      final notice = await commands.markUnmarked(
        snapshot,
        register,
        const [],
        PresenceStatus.present,
      );

      expect(notice, isNull);
      verifyNever(() => save(any()));
    });
  });

  test('clore un mois pose le geste sur son 1er jour', () async {
    await commands.closeMonth('2026-09');

    verify(
      () => gesture(StaffAttendanceGesture.closeMonth, '2026-09-01'),
    ).called(1);
  });
}

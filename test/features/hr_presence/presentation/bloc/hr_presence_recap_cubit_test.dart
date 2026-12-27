import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/recap/hr_recap_closing.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_absence_retention_use_cases.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_attendance_stats_use_cases.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_cubit.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_lock.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_settings.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_commands.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_notice.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_sync_signals.dart';

import '../../hr_presence_builders.dart';

class _MockRecap extends Mock implements GetHrAttendanceRecapUseCase {}

class _MockLoad extends Mock implements LoadStaffAttendanceUseCase {}

class _MockCount extends Mock implements CountUnsyncedStaffAttendanceUseCase {}

class _MockCommands extends Mock implements StaffAttendanceCommands {}

class _MockRetentions extends Mock implements HrAbsenceRetentionUseCases {}

class _MockSignals extends Mock implements StaffSyncSignals {}

StaffAttendanceSnapshot snapshotWith({
  StaffAttendanceLock? lock,
  Map<String, Map<String, StaffAttendanceRecord>> records = const {},
}) => StaffAttendanceSnapshot(
  members: const [],
  records: records,
  locks: lock == null
      ? const {}
      : {StaffAttendanceSnapshot.lockKey(lock.kind, lock.periodStart): lock},
  settings: StaffAttendanceSettings.defaults,
  hasEverSynced: true,
);

void main() {
  late _MockRecap recap;
  late _MockLoad load;
  late _MockCount count;
  late _MockCommands commands;
  late _MockRetentions retentions;
  void Function()? onSignal;

  setUp(() {
    recap = _MockRecap();
    load = _MockLoad();
    count = _MockCount();
    commands = _MockCommands();
    retentions = _MockRetentions();
    when(
      () => retentions.ofMonth(any(), any()),
    ).thenAnswer((_) async => const Right(<String>{}));
    when(
      () => retentions.retain(any(), any(), nowMs: any(named: 'nowMs')),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => retentions.forget(any(), any(), any()),
    ).thenAnswer((_) async => const Right(unit));
    when(() => recap(any())).thenAnswer((_) async => Right(recapOf()));
    when(
      () => load(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => Right(snapshotWith()));
    when(
      () => count.byAgent(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => const Right({'a-1': 2}));
  });

  HrPresenceRecapCubit build() {
    final signals = _MockSignals();
    when(() => signals.watch(any())).thenAnswer((invocation) {
      onSignal = invocation.positionalArguments.first as void Function();
      return () {};
    });
    final cubit = HrPresenceRecapCubit(
      getRecap: recap,
      loadLocal: load,
      countUnsynced: count,
      commands: commands,
      signals: signals,
      retentions: retentions,
      schoolId: () => 'school-1',
      yearStart: DateTime(2026, 9, 1),
      now: () => DateTime(2026, 10, 23, 10),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('le mois en cours : le serveur, puis la tablette', () async {
    final cubit = build();
    await cubit.load();
    await settle();

    verify(() => recap('2026-10')).called(1);
    verify(() => count.byAgent(from: '2026-10-01', to: '2026-10-31')).called(1);
    expect(cubit.state.status, HrPresenceRecapStatus.ready);
    expect(cubit.state.unsynced, 2);
    expect(cubit.state.isClosed, isFalse);
  });

  test(
    'une clôture posée ici et pas encore reçue compte comme close',
    () async {
      when(
        () => load(
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer(
        (_) async => Right(
          snapshotWith(
            lock: const StaffAttendanceLock(
              kind: StaffAttendanceLockKind.month,
              periodStart: '2026-10-01',
              locked: true,
              syncState: RecordSyncState.pending,
            ),
          ),
        ),
      );
      final cubit = build();
      await cubit.load();
      await settle();

      expect(cubit.state.recap!.closed, isFalse);
      expect(cubit.state.isClosed, isTrue);
    },
  );

  test('clôturer passe par le geste du Pointage, une seule fois', () async {
    when(() => commands.closeMonth(any())).thenAnswer(
      (_) async => const StaffAttendanceNotice(
        StaffAttendanceNoticeKind.monthClosed,
        month: '2026-09',
      ),
    );
    final cubit = build();
    await cubit.applyLocation('2026-09');
    await settle();
    final notice = await cubit.closeMonth();

    verify(() => commands.closeMonth('2026-09')).called(1);
    expect(notice?.kind, StaffAttendanceNoticeKind.monthClosed);
    expect(cubit.state.closingBusy, isFalse);
  });

  test('un envoi achevé relit sans squelette', () async {
    final cubit = build();
    await cubit.load();
    await settle();
    final states = <HrPresenceRecapStatus>[];
    final sub = cubit.stream.listen((s) => states.add(s.status));
    onSignal!();
    await settle();
    await sub.cancel();

    expect(states, isNot(contains(HrPresenceRecapStatus.loading)));
    verify(() => recap('2026-10')).called(2);
  });

  test('puces de contrat et recherche', () async {
    final cubit = build();
    await cubit.load();
    await settle();
    expect(cubit.state.contractCounts, {
      StaffContractFilter.permanent: 1,
      StaffContractFilter.vacataire: 1,
      StaffContractFilter.conventionne: 1,
    });
    cubit.applyContract(StaffContractFilter.vacataire);
    expect(cubit.state.visibleRows.single.agent.staffMemberId, 'a-2');
    cubit.applyContract(null);
    expect(cubit.state.visibleRows, hasLength(3));
    cubit.setText('mayala');
    expect(cubit.state.visibleRows.single.agent.staffMemberId, 'a-3');
  });

  test('l\'adresse : un mois permis, sinon le mois en cours', () async {
    final cubit = build();
    await cubit.load();
    await cubit.applyLocation('2026-08');
    expect(cubit.state.month, '2026-10');
    await cubit.applyLocation('2026-09');
    expect(cubit.state.month, '2026-09');
  });

  test('le sélecteur : un mois permis, sinon rien', () async {
    final cubit = build();
    await cubit.load();
    await cubit.showMonth('2026-09');
    expect(cubit.state.month, '2026-09');
    await cubit.showMonth('2026-11');
    expect(cubit.state.month, '2026-09');
    await cubit.showMonth('2026-08');
    expect(cubit.state.month, '2026-09');
  });

  test('l\'adresse porte aussi le contrat', () async {
    final cubit = build();
    await cubit.load();
    cubit.applyContract(StaffContractFilter.vacataire);
    expect(cubit.state.contract, StaffContractFilter.vacataire);
    cubit.applyContract(null);
    expect(cubit.state.contract, isNull);
  });

  test('les pointages en attente, agent par agent, font le total', () async {
    when(
      () => count.byAgent(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => const Right({'a-1': 2, 'a-3': 1}));
    final cubit = build();
    await cubit.load();
    await settle();

    expect(cubit.state.unsyncedByAgent, {'a-1': 2, 'a-3': 1});
    expect(cubit.state.unsynced, 3);
    expect(cubit.state.unsyncedOf('a-2'), 0);
  });

  test('« avec retenue » venu de l\'adresse ne filtre pas une école qui ne '
      'retient pas', () async {
    when(
      () => recap(any()),
    ).thenAnswer((_) async => Right(recapOf(absenceDeductionEnabled: false)));
    final cubit = build();
    await cubit.load();
    await settle();
    cubit.applyDeducted(true);

    expect(cubit.state.deductedFilter, isFalse);
    expect(cubit.state.hasFilters, isFalse);
    expect(cubit.state.visibleRows.length, cubit.state.recap!.staff.length);
  });

  const absence = HrAttendanceUnjustifiedDay(
    staffMemberId: 'a-1',
    date: '2026-10-05',
    currency: 'USD',
    deductionInCents: 2182,
  );

  test(
    '« Retenir » s\'écrit sur la tablette et ne change aucun montant',
    () async {
      when(() => recap(any())).thenAnswer(
        (_) async => Right(recapOf(unjustifiedDays: const [absence])),
      );
      final cubit = build();
      await cubit.load();
      await settle();
      final before = cubit.state.recap;
      expect(cubit.state.closing!.toDecide, [absence]);

      expect(await cubit.retain([absence]), isTrue);

      verify(
        () => retentions.retain('school-1', [
          (staffMemberId: 'a-1', day: '2026-10-05'),
        ], nowMs: DateTime(2026, 10, 23, 10).millisecondsSinceEpoch),
      ).called(1);
      expect(cubit.state.closing!.toDecide, isEmpty);
      expect(cubit.state.recap, same(before));
      verify(() => recap('2026-10')).called(1);
    },
  );

  test('un choix qui ne s\'écrit pas laisse l\'absence à trancher', () async {
    when(
      () => recap(any()),
    ).thenAnswer((_) async => Right(recapOf(unjustifiedDays: const [absence])));
    when(
      () => retentions.retain(any(), any(), nowMs: any(named: 'nowMs')),
    ).thenAnswer((_) async => const Left(StorageFailure('disque plein')));
    final cubit = build();
    await cubit.load();
    await settle();

    expect(await cubit.retain([absence]), isFalse);
    expect(cubit.state.closing!.toDecide, [absence]);
  });

  test(
    'un choix déjà fait est lu avec le mois : jamais « à trancher »',
    () async {
      when(() => recap(any())).thenAnswer(
        (_) async => Right(recapOf(unjustifiedDays: const [absence])),
      );
      when(
        () => retentions.ofMonth('school-1', '2026-10'),
      ).thenAnswer((_) async => const Right({'a-1|2026-10-05'}));
      final cubit = build();
      final toDecide = <int>[];
      final sub = cubit.stream.listen(
        (s) => toDecide.add(s.closing?.toDecide.length ?? 0),
      );
      await cubit.load();
      await settle();
      await sub.cancel();

      expect(toDecide, everyElement(0));
    },
  );

  test('justifier efface le choix et relit les chiffres', () async {
    final cubit = build();
    await cubit.load();
    await settle();
    await cubit.justified('a-1', '2026-10-05');

    verify(() => retentions.forget('school-1', 'a-1', '2026-10-05')).called(1);
    verify(() => recap('2026-10')).called(2);
  });

  test('le tableau : la plus grosse retenue, puis le nom ; les devises ne se '
      'comparent pas', () async {
    HrAttendanceRecapPay pay(String currency, int deducted) =>
        HrAttendanceRecapPay(
          currency: currency,
          baseInCents: 10000000,
          grossInCents: 10000000,
          absenceDeductionInCents: deducted,
          grossAfterAbsenceInCents: 10000000 - deducted,
        );
    when(() => recap(any())).thenAnswer(
      (_) async => Right(
        recapOf(
          withCdf: true,
          staff: [
            recapRow('z', lastName: 'ZOLA', pay: pay('USD', 0)),
            recapRow('b', lastName: 'BOKO', pay: pay('USD', 1000)),
            recapRow('c', lastName: 'CIZA', pay: pay('CDF', 900000)),
            recapRow('d', lastName: 'DIBA', pay: pay('USD', 2000)),
            recapRow('a', lastName: 'ALOKI', pay: pay('USD', 0)),
          ],
        ),
      ),
    );
    final cubit = build();
    await cubit.load();
    await settle();

    expect(
      [for (final r in cubit.state.visibleRows) r.agent.staffMemberId],
      ['d', 'b', 'c', 'a', 'z'],
    );
  });

  test('un envoi refusé ramène à l\'étape 4', () async {
    when(
      () => load(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer(
      (_) async => Right(
        snapshotWith(
          lock: const StaffAttendanceLock(
            kind: StaffAttendanceLockKind.month,
            periodStart: '2026-10-01',
            locked: false,
            syncState: RecordSyncState.failed,
          ),
        ),
      ),
    );
    final cubit = build();
    await cubit.load();
    await settle();

    expect(cubit.state.closing!.sending, HrRecapSending.failed);
    expect(cubit.state.closing!.current, HrRecapStep.sent);
    expect(cubit.state.isClosed, isFalse);
  });
}

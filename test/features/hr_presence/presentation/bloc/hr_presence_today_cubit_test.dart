import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_attendance_stats_use_cases.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_today_cubit.dart';

import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';

import '../../hr_presence_builders.dart';
import '../hr_presence_dashboard_harness.dart';

void main() {
  late MockLoadRegister load;
  late FakeHrAttendanceStats stats;
  late void Function() signal;

  HrPresenceTodayCubit build({DateTime? now}) {
    final signals = MockStaffSyncSignals();
    when(() => signals.watch(any())).thenAnswer((call) {
      signal = call.positionalArguments.first as void Function();
      return () {};
    });
    final cubit = HrPresenceTodayCubit(
      loadRegister: load,
      getOverview: GetHrAttendanceOverviewUseCase(stats),
      signals: signals,
      now: () => now ?? DateTime.utc(2026, 10, 23, 9),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  void answer(Either<Failure, StaffAttendanceSnapshot> Function() value) =>
      when(
        () => load(
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) async => value());

  setUp(() {
    load = MockLoadRegister();
    stats = FakeHrAttendanceStats(dashboardOf());
    answer(() => Right(registerOf()));
  });

  test('lit le registre du jour et la vue d\'ensemble', () async {
    final cubit = build();
    await cubit.start();

    verify(() => load(from: '2026-10-23', to: '2026-10-23')).called(1);
    expect(cubit.state.board!.expected, 3);
    expect(cubit.state.overview, isNotNull);
    expect(cubit.state.members.keys, ['a-1', 'a-2', 'a-3']);
  });

  test('une vue d\'ensemble en échec laisse « Ce matin »', () async {
    stats.overviewFailure = const ServerFailure('500');
    final cubit = build();
    await cubit.start();

    expect(cubit.state.board, isNotNull);
    expect(cubit.state.overviewFailure, isA<ServerFailure>());

    stats.overviewFailure = null;
    await cubit.reload();
    expect(cubit.state.overviewFailure, isNull);
    expect(cubit.state.overview, isNotNull);
  });

  test('une relecture en échec garde ce qui est à l\'écran', () async {
    final cubit = build();
    await cubit.start();
    stats.overviewFailure = const NetworkFailure('hors ligne');
    await cubit.reload();

    expect(cubit.state.overview, isNotNull);
    expect(cubit.state.overviewFailure, isNull);
  });

  test('un pointage change « Ce matin » au signal suivant', () async {
    final cubit = build();
    await cubit.start();
    answer(
      () => Right(
        registerOf(
          marks: {'a-2': markOf('a-2', PresenceStatus.present, at: '07:20')},
        ),
      ),
    );
    signal();
    await pumpEventQueue();

    expect(cubit.state.board!.arrived, 1);
  });

  test('personne n\'est attendu un samedi, ni un jour fermé', () async {
    final saturday = build(now: DateTime.utc(2026, 10, 24, 9));
    await saturday.start();
    expect(saturday.state.expectedBoard, isNull);

    stats.overviewAnswer = overviewOf(classDay: false);
    final closed = build();
    await closed.start();
    expect(closed.state.expectedBoard, isNull);
  });
}

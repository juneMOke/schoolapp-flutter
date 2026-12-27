import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_absence_retention_use_cases.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_attendance_stats_use_cases.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_recap_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window_host.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_lock.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_settings.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_commands.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_notice.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_sync_signals.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../hr_presence_builders.dart';

class MockRecap extends Mock implements GetHrAttendanceRecapUseCase {}

class MockLoad extends Mock implements LoadStaffAttendanceUseCase {}

class MockCount extends Mock implements CountUnsyncedStaffAttendanceUseCase {}

class MockCommands extends Mock implements StaffAttendanceCommands {}

class MockSignals extends Mock implements StaffSyncSignals {}

class MockRetentions extends Mock implements HrAbsenceRetentionUseCases {}

class MockAuth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class MockSync extends MockCubit<SyncStatusState> implements SyncStatusCubit {}

/// La direction : lire, pointer, clore, rouvrir, voir la paie.
final recapDirection = [
  Perm.hrAttendanceRead.wire,
  Perm.hrAttendanceWrite.wire,
  Perm.hrAttendanceManage.wire,
  Perm.hrAttendanceReopen.wire,
  Perm.hrPayRead.wire,
];

const recapAbsences = [
  HrAttendanceUnjustifiedDay(
    staffMemberId: 'a-1',
    date: '2026-10-02',
    currency: 'USD',
    deductionInCents: 2182,
  ),
  HrAttendanceUnjustifiedDay(
    staffMemberId: 'a-3',
    date: '2026-10-05',
    currency: 'USD',
    deductionInCents: 1136,
  ),
];

StaffAttendanceLock recapLock({
  required bool locked,
  required RecordSyncState sync,
  String? code,
}) => StaffAttendanceLock(
  kind: StaffAttendanceLockKind.month,
  periodStart: '2026-10-01',
  locked: locked,
  syncState: sync,
  syncErrorCode: code,
);

class RecapHarness {
  final recap = MockRecap();
  final load = MockLoad();
  final commands = MockCommands();
  final retentions = MockRetentions();
  late final HrPresenceRecapCubit cubit;
}

/// Monte l'écran sur [answer] ; mouvement réduit par défaut, sans quoi le halo
/// de l'étape en cours tourne sans fin.
Future<RecapHarness> pumpRecap(
  WidgetTester tester, {
  HrAttendanceRecap? answer,
  Failure? failure,
  List<String>? permissions,
  StaffAttendanceLock? lock,
  Map<String, int> unsynced = const {},
  Set<String> retained = const {},
  bool offline = false,
  bool still = true,
  HrPresenceAgentOpener? openWindow,
  DateTime? now,
  Size? size = const Size(1196, 1900),
  Widget Function(Widget screen)? app,
}) async {
  if (size != null) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
  }
  final h = RecapHarness();
  final count = MockCount();
  final signals = MockSignals();
  when(() => signals.watch(any())).thenReturn(() {});
  when(() => h.recap(any())).thenAnswer(
    (_) async => failure == null ? Right(answer ?? recapOf()) : Left(failure),
  );
  when(
    () => h.load(
      from: any(named: 'from'),
      to: any(named: 'to'),
    ),
  ).thenAnswer(
    (_) async => Right(
      StaffAttendanceSnapshot(
        members: const [],
        records: const {},
        locks: lock == null
            ? const {}
            : {
                StaffAttendanceSnapshot.lockKey(lock.kind, lock.periodStart):
                    lock,
              },
        settings: StaffAttendanceSettings.defaults,
        hasEverSynced: true,
      ),
    ),
  );
  when(
    () => count.byAgent(
      from: any(named: 'from'),
      to: any(named: 'to'),
    ),
  ).thenAnswer((_) async => Right(unsynced));
  when(
    () => h.retentions.ofMonth(any(), any()),
  ).thenAnswer((_) async => Right(retained));
  when(
    () => h.retentions.retain(any(), any(), nowMs: any(named: 'nowMs')),
  ).thenAnswer((_) async => const Right(unit));
  when(() => h.commands.reopenMonth(any(), any())).thenAnswer(
    (_) async => const StaffAttendanceNotice(
      StaffAttendanceNoticeKind.monthReopened,
      month: '2026-10',
    ),
  );
  when(() => h.commands.closeMonth(any())).thenAnswer(
    (_) async => const StaffAttendanceNotice(
      StaffAttendanceNoticeKind.monthClosed,
      month: '2026-10',
    ),
  );
  h.cubit = HrPresenceRecapCubit(
    getRecap: h.recap,
    loadLocal: h.load,
    countUnsynced: count,
    commands: h.commands,
    signals: signals,
    retentions: h.retentions,
    schoolId: () => 'school-1',
    yearStart: DateTime(2026, 9, 1),
    now: () => now ?? DateTime(2026, 10, 23, 10),
  );
  addTearDown(h.cubit.close);

  final auth = MockAuth();
  final session = AuthState(
    status: AuthStatus.authenticated,
    permissions: permissions ?? recapDirection,
  );
  whenListen(auth, const Stream<AuthState>.empty(), initialState: session);
  final sync = MockSync();
  whenListen(
    sync,
    const Stream<SyncStatusState>.empty(),
    initialState: SyncStatusState(
      status: offline ? SyncStatus.offline : SyncStatus.synced,
    ),
  );
  final screen = MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>.value(value: auth),
      BlocProvider<SyncStatusCubit>.value(value: sync),
      BlocProvider<HrPresenceRecapCubit>.value(value: h.cubit..load()),
    ],
    child: HrPresenceRecapScreen(openWindow: openWindow),
  );
  await tester.pumpWidget(
    app?.call(screen) ??
        MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            child: child!,
          ),
          home: screen,
        ),
  );
  await tester.pump();
  await tester.pump();
  if (still) await tester.pumpAndSettle();
  return h;
}

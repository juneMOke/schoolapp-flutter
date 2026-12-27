import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_absence_retention_use_cases.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_attendance_stats_use_cases.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_attendance_report_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/fiche/hr_presence_fiche_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_lock.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_settings.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_document_use_cases.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_commands.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_snapshot_source.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../staff/staff_builders.dart';
import '../hr_presence_builders.dart';

class _MockLoadDocument extends Mock
    implements LoadStaffAttendanceDocumentUseCase {}

class MockAgentMonth extends Mock implements GetHrAttendanceAgentMonthUseCase {}

class MockAgentYear extends Mock implements GetHrAttendanceAgentYearUseCase {}

class MockProfiles extends Mock implements GetHrAttendanceProfilesUseCase {}

class MockForget extends Mock implements ForgetHrAbsenceRetentionUseCase {}

class MockSource extends Mock implements StaffSnapshotSource {}

class MockLoad extends Mock implements LoadStaffAttendanceUseCase {}

class MockSave extends Mock implements SaveStaffAttendanceUseCase {}

class _Gesture extends Mock implements RecordStaffAttendanceGestureUseCase {}

class _Settings extends Mock implements SaveStaffAttendanceSettingsUseCase {}

class MockReport extends Mock implements GetHrAttendanceReportUseCase {}

class MockSheet extends Mock implements GetHrAttendanceAgentSheetUseCase {}

class MockProfilesReport extends Mock
    implements GetHrAttendanceProfilesReportUseCase {}

/// Tout ce que la Fiche individuelle et la fenêtre d'un agent demandent au
/// conteneur, sur octobre 2026 (le 23).
class HrPresenceFileHarness {
  final month = MockAgentMonth();
  final year = MockAgentYear();
  final profiles = MockProfiles();
  final forget = MockForget();
  final source = MockSource();
  final load = MockLoad();
  final save = MockSave();
  final sheet = MockSheet();
  final profilesReport = MockProfilesReport();

  /// Le mois affiché est-il clos sur la tablette ?
  bool closed = false;
  int unsent = 0;
  List<StaffMember> members = [
    member(
      'a-1',
      lastName: 'MWAMBA',
      middleName: 'ILUNGA',
      firstName: 'Clarisse',
      jobTitle: 'Secrétaire',
      phoneNumber: '+243816939060',
      contracts: [period(StaffContractKind.permanent)],
    ),
  ];

  static DateTime now() => DateTime(2026, 10, 23, 10);

  static void registerFallbacks() {
    registerFallbackValue(() {});
    registerFallbackValue(const HrProfileScope.year());
    registerFallbackValue(<StaffAttendanceRecord>[]);
  }

  void register() {
    when(() => month(any(), month: any(named: 'month'))).thenAnswer((
      call,
    ) async {
      return Right(
        agentMonthOf(
          id: call.positionalArguments.single as String,
          month: call.namedArguments[#month] as String,
          averageArrival: '07:39',
        ),
      );
    });
    when(() => year(any())).thenAnswer((_) async => Right(agentYearOf()));
    when(
      () => forget(
        staffMemberId: any(named: 'staffMemberId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) async => const Right(unit));
    when(() => source.watch(any())).thenReturn(() {});
    when(() => source.read()).thenAnswer(
      (_) async => Right(
        StaffFileSnapshot(
          members: members,
          documentsByMember: const {},
          documentTypes: const [],
          hasEverSynced: true,
        ),
      ),
    );
    when(
      () => load(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => Right(_snapshot()));
    when(() => save(any())).thenAnswer((_) async => const Right(unit));
    when(() => profiles(any())).thenAnswer((_) async => Right(profilesOf()));
    when(
      () => profilesReport(
        any(),
        search: any(named: 'search'),
        category: any(named: 'category'),
        profile: any(named: 'profile'),
      ),
    ).thenAnswer((_) async => const Left(ServerFailure('—')));
    // Aucune pièce jointe.
    final document = _MockLoadDocument();
    when(() => document(any())).thenAnswer((_) async => const Right(null));
    getIt
      ..registerFactoryParam<HrPresenceProfilesCubit, DateTime?, void>(
        (_, _) => HrPresenceProfilesCubit(
          getProfiles: profiles,
          yearStart: DateTime(2026, 9, 1),
          now: now,
        ),
      )
      ..registerFactoryParam<HrPresenceFicheCubit, HrPresenceFicheArgs, void>(
        (args, _) => HrPresenceFicheCubit(
          getMonth: month,
          getYear: year,
          source: source,
          loadAttendance: load,
          forgetRetention: forget,
          args: args,
          now: now,
        ),
      )
      ..registerFactory<HrAttendanceReportCubit>(
        () => HrAttendanceReportCubit(
          getReport: MockReport(),
          getAgentSheet: sheet,
          getProfilesReport: profilesReport,
        ),
      )
      ..registerFactory<LoadStaffAttendanceUseCase>(() => load)
      ..registerFactory<LoadStaffAttendanceDocumentUseCase>(() => document)
      ..registerFactory<StaffAttendanceCommands>(
        () => StaffAttendanceCommands(
          save: save,
          gesture: _Gesture(),
          settings: _Settings(),
          now: now,
        ),
      );
  }

  StaffAttendanceSnapshot _snapshot() => StaffAttendanceSnapshot(
    members: members,
    records: {
      'a-1': {
        '2026-10-05': StaffAttendanceRecord(
          id: 'r-5',
          staffMemberId: 'a-1',
          workDate: '2026-10-05',
          status: PresenceStatus.absent,
          syncState: unsent > 0
              ? RecordSyncState.pending
              : RecordSyncState.synced,
        ),
      },
    },
    locks: {
      if (closed)
        StaffAttendanceSnapshot.lockKey(
          StaffAttendanceLockKind.month,
          '2026-10-01',
        ): const StaffAttendanceLock(
          kind: StaffAttendanceLockKind.month,
          periodStart: '2026-10-01',
          locked: true,
          syncState: RecordSyncState.synced,
        ),
    },
    settings: StaffAttendanceSettings.defaults,
    schoolYear: const SchoolYearBounds(start: '2026-09-01'),
    hasEverSynced: true,
  );
}

/// Pose [child] dans l'app, mouvement réduit pour que rien ne boucle.
Future<void> pumpFileApp(
  WidgetTester tester,
  Widget child, {
  bool still = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: app!,
      ),
      home: Scaffold(body: child),
    ),
  );
  await tester.pump();
}

const offlineFailure = NetworkFailure('—');

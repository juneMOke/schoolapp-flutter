import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_cubit.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_snapshot_source.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class MockStaffSnapshotSource extends Mock implements StaffSnapshotSource {}

class MockAcademicYearContextBloc
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class MockSchoolIdentityCubit extends MockCubit<SchoolIdentityState>
    implements SchoolIdentityCubit {}

class MockSyncStatusCubit extends MockCubit<SyncStatusState>
    implements SyncStatusCubit {}

/// Le réseau tel qu'un écran le voit.
MockSyncStatusCubit networkAt(SyncStatus status) {
  final cubit = MockSyncStatusCubit();
  whenListen(
    cubit,
    const Stream<SyncStatusState>.empty(),
    initialState: SyncStatusState(status: status),
  );
  when(cubit.notifyLocalWrite).thenAnswer((_) async {});
  return cubit;
}

/// Monte un écran RH · Personnel sur un fichier local donné, avec l'année
/// 2026-2027 et une école sans nom connu.
Future<HrPersonnelCubit> pumpHrScreen(
  WidgetTester tester, {
  required StaffFileSnapshot snapshot,
  Widget screen = const SizedBox.shrink(),

  // Monte ce routeur au lieu de [screen] : l'adresse compte.
  GoRouter? router,
  Size? size = const Size(1280, 1400),
  List<BlocProvider> extraProviders = const [],
  MockStaffSnapshotSource? source,
  SyncStatusCubit? network,
}) async {
  // `physicalSize`, pas `setSurfaceSize` : seul le premier change
  // `MediaQuery`. `null` : le format est déjà posé (test aux formats).
  if (size != null) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
  }

  // Une source fournie a déjà ses réponses.
  final mock = source ?? MockStaffSnapshotSource();
  if (source == null) {
    when(() => mock.watch(any())).thenReturn(() {});
    when(() => mock.pull()).thenAnswer((_) async {});
    when(() => mock.read()).thenAnswer((_) async => Right(snapshot));
  }

  final year = MockAcademicYearContextBloc();
  whenListen(
    year,
    const Stream<AcademicYearContextState>.empty(),
    initialState: const AcademicYearContextState(
      status: AcademicYearContextLoadStatus.success,
      context: AcademicYearContext(
        academicYear: AcademicYear(
          id: 'ay-1',
          name: '2026-2027',
          current: true,
        ),
        schoolLevelGroups: [],
      ),
    ),
  );
  final school = MockSchoolIdentityCubit();
  whenListen(
    school,
    const Stream<SchoolIdentityState>.empty(),
    initialState: const SchoolIdentityState.unknown(),
  );

  final cubit = HrPersonnelCubit(
    source: mock,
    now: () => DateTime(2026, 10, 24, 10),
  );
  addTearDown(cubit.close);

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AcademicYearContextBloc>.value(value: year),
        BlocProvider<SchoolIdentityCubit>.value(value: school),
        BlocProvider<HrPersonnelCubit>.value(value: cubit..load()),
        if (network != null)
          BlocProvider<SyncStatusCubit>.value(value: network),
        ...extraProviders,
      ],
      child: router == null
          ? MaterialApp(
              theme: AppTheme.light,
              locale: const Locale('fr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(body: screen),
            )
          : MaterialApp.router(
              theme: AppTheme.light,
              locale: const Locale('fr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return cubit;
}

/// Un réseau qui change en cours de test : chaque [push] arrive à l'écran.
class LiveNetwork {
  final MockSyncStatusCubit cubit = MockSyncStatusCubit();
  final _states = StreamController<SyncStatusState>.broadcast(sync: true);

  LiveNetwork(SyncStatus initial) {
    whenListen(
      cubit,
      _states.stream,
      initialState: SyncStatusState(status: initial),
    );
    addTearDown(_states.close);
  }

  void push(SyncStatus status) => _states.add(SyncStatusState(status: status));
}

/// Texte agrandi, le temps du test.
void scaleText(WidgetTester tester, double factor) {
  tester.platformDispatcher.textScaleFactorTestValue = factor;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Mouvement réduit, le temps du test.
void reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

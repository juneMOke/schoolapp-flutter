import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_school.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_class_filling_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_closure_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_filling_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_tab_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_closing_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_leaders_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/pages/results_dashboard_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../fixtures/results_fixtures.dart';

class MockResultsRepository extends Mock
    implements ResultsDashboardRepository {}

class _MockYear
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class _MockClassrooms
    extends MockBloc<ClassroomOfflineEvent, ClassroomOfflineState>
    implements ClassroomOfflineBloc {}

const resultsPath = '/resultats/resultats-tableau';
const _cycleId = '33333333-3333-3333-3333-333333333333';
const _levelId = '22222222-2222-2222-2222-222222222222';
const _classId = '11111111-1111-1111-1111-111111111111';

/// La vraie page, sur un dépôt simulé, sous un vrai routeur : l'adresse est
/// lue et écrite comme dans l'app. Sans `AuthBloc`, les gardes laissent
/// passer : la Clôture est montrée.
class ResultsDashboardHarness {
  final repository = MockResultsRepository();
  final year = _MockYear();
  final classrooms = _MockClassrooms();
  GoRouter? router;

  static void registerFallbacks() {
    registerFallbackValue(ResultsQuestion.opening);
    registerFallbackValue(ResultsStudentFilter.belowThreshold);
  }

  void setUp({ResultsDashboard Function()? dashboard}) {
    final getIt = GetIt.instance;
    getIt.registerSingleton<ResultsDashboardRepository>(repository);
    getIt.registerFactory(() => ResultsDashboardCubit(repository));
    getIt.registerFactory(ResultsTabCubit.new);
    getIt.registerFactory(() => ResultsFillingCubit(repository));
    getIt.registerFactory(() => ResultsClassFillingCubit(repository));
    getIt.registerFactory(() => ResultsClosureCubit(repository));
    getIt.registerFactory(() => SchoolClosingCubit(repository));
    getIt.registerFactory(() => SchoolLeadersCubit(repository));
    getIt.registerFactory<AcademicYearContextBloc>(() => year);
    getIt.registerFactory<ClassroomOfflineBloc>(() => classrooms);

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
          schoolLevelGroups: [
            SchoolLevelGroupBundle(
              group: SchoolLevelGroup(
                id: _cycleId,
                name: 'Primaire',
                code: 'PRI',
              ),
              levels: [
                SchoolLevel(
                  id: _levelId,
                  name: '6e primaire',
                  code: '6P',
                  displayOrder: 6,
                  splitIntoClassrooms: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
    whenListen(
      classrooms,
      const Stream<ClassroomOfflineState>.empty(),
      initialState: const ClassroomOfflineState(
        classroomsStatus: ClassroomStatus.success,
        classrooms: [
          OfflineClassroom(
            id: _classId,
            academicYearId: 'ay-1',
            schoolLevelId: _levelId,
            name: '6e C',
          ),
        ],
      ),
    );
    when(
      () => repository.lastDashboard(any(), any()),
    ).thenAnswer((_) async => null);
    when(
      () => repository.lastFilling(any(), any()),
    ).thenAnswer((_) async => null);
    when(
      () => repository.dashboard(any(), any()),
    ).thenAnswer((_) async => Right((dashboard ?? schoolDashboard)()));
    when(
      () => repository.filling(any(), any()),
    ).thenAnswer((_) async => Right(schoolFilling()));
    when(
      () => repository.classFilling(any(), cibleKey: any(named: 'cibleKey')),
    ).thenAnswer((_) async => Right(classFilling()));
    when(
      () => repository.closureBoard(any()),
    ).thenAnswer((_) async => Right(closureBoard()));
    when(
      () => repository.students(
        any(),
        any(),
        any(),
        page: any(named: 'page'),
        size: any(named: 'size'),
      ),
    ).thenAnswer((_) async => Right(studentsPage()));
    when(() => repository.courses(any(), any())).thenAnswer(
      (_) async => const Right([
        ResultsCourseAverage(brancheId: 'b1', libelle: 'Latin', moyenne: 41),
        ResultsCourseAverage(brancheId: 'b2', libelle: 'Vide'),
        ResultsCourseAverage(brancheId: 'b3', libelle: 'Chimie', moyenne: 48),
      ]),
    );
    when(
      () => repository.leaders(any(), any()),
    ).thenAnswer((_) async => Right(schoolLeaders()));
  }

  Future<void> tearDown() async {
    router?.dispose();
    await GetIt.instance.reset();
  }

  String get path => router!.routerDelegate.currentConfiguration.uri.path;

  Map<String, String> get address =>
      router!.routerDelegate.currentConfiguration.uri.queryParameters;

  Future<void> pump(
    WidgetTester tester, {
    String query = '',
    Size size = const Size(1280, 2400),
    double textScale = 1.0,
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    if (textScale != 1.0) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    router = GoRouter(
      initialLocation: query.isEmpty ? resultsPath : '$resultsPath?$query',
      routes: [
        GoRoute(
          path: resultsPath,
          builder: (_, _) => const Scaffold(body: ResultsDashboardPage()),
        ),
        // « Palmarès » (I12) quitte le tableau de bord pour sa page.
        GoRoute(
          path: AppRoutesNames.homeSubMenuPath(
            MenuConstants.resultatsPalmaresId,
          ),
          builder: (_, _) => const Scaffold(body: SizedBox.shrink()),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        theme: theme,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
  }
}

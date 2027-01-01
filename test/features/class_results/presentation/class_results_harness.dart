import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/student_finder_entry.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/student_finder_repository.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_documents_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_sheet_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_view_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/student_finder_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/pages/class_results_page.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../fixtures/class_results_rich.dart';

class MockClassResultsRepository extends Mock
    implements ClassResultsRepository {}

class _FakeFinder implements StudentFinderRepository {
  @override
  Future<List<StudentFinderEntry>> activeMembers(String academicYearId) async =>
      [
        StudentFinderEntry(
          studentId: studentIdOf(2),
          classroomId: classroomId,
          nom: 'MBAYA',
          postnom: 'NUMBI',
          prenom: 'Emmanuel',
          genre: ClassroomMemberGender.male,
        ),
        StudentFinderEntry(
          studentId: studentIdOf(42),
          classroomId: otherClassroomId,
          nom: 'KABAMBA',
          postnom: 'MUTOMBO',
          prenom: 'Élodie',
          genre: ClassroomMemberGender.female,
        ),
      ];
}

class _MockYear
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class _MockClassrooms
    extends MockBloc<ClassroomOfflineEvent, ClassroomOfflineState>
    implements ClassroomOfflineBloc {}

const classResultsPath = '/resultats/resultats-classe';
const _cycleId = '33333333-3333-4333-8333-333333333333';
const _levelId = '44444444-4444-4444-8444-444444444444';

/// La vraie page, sur un dépôt simulé, sous un vrai routeur. Sans
/// `AuthBloc`, les gardes laissent passer.
class ClassResultsHarness {
  final repository = MockClassResultsRepository();
  final year = _MockYear();
  final classrooms = _MockClassrooms();
  GoRouter? router;

  void setUp() {
    final getIt = GetIt.instance;
    getIt.registerSingleton<ClassResultsRepository>(repository);
    getIt.registerFactory(() => ClassResultsCubit(repository));
    getIt.registerFactory(ClassResultsViewCubit.new);
    getIt.registerFactory(() => ClassResultsSheetCubit(repository));
    getIt.registerFactory(() => ClassResultsDocumentsCubit(repository));
    getIt.registerFactory(() => StudentFinderCubit(_FakeFinder()));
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
                name: 'Secondaire',
                code: 'SEC',
              ),
              levels: [
                SchoolLevel(
                  id: _levelId,
                  name: '7ème (CTEB)',
                  code: '7E',
                  displayOrder: 7,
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
            id: classroomId,
            academicYearId: 'ay-1',
            schoolLevelId: _levelId,
            name: '7e A',
          ),
          OfflineClassroom(
            id: otherClassroomId,
            academicYearId: 'ay-1',
            schoolLevelId: _levelId,
            name: '7e B',
          ),
        ],
      ),
    );
    when(
      () => repository.classResults(
        academicYearId: any(named: 'academicYearId'),
        classroomId: any(named: 'classroomId'),
        cibleKey: any(named: 'cibleKey'),
      ),
    ).thenAnswer((_) async => Right(richClassResults()));
    when(
      () => repository.sheet(
        classroomId: any(named: 'classroomId'),
        studentId: any(named: 'studentId'),
        cibleKey: any(named: 'cibleKey'),
      ),
    ).thenAnswer((inv) async {
      final id = inv.namedArguments[#studentId] as String;
      final i = int.parse(id.substring(id.length - 2));
      // Un élève hors de la 7e A : la fiche du premier, sous son nom.
      return Right(
        richSheet(i > 11 ? 1 : i, nonClasse: i == 11, studentId: id),
      );
    });
  }

  Future<void> tearDown() async {
    router?.dispose();
    await GetIt.instance.reset();
  }

  Map<String, String> get address =>
      router!.routerDelegate.currentConfiguration.uri.queryParameters;

  Future<void> pump(
    WidgetTester tester, {
    String query = '',
    Size size = const Size(1440, 3200),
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
      initialLocation: query.isEmpty
          ? classResultsPath
          : '$classResultsPath?$query',
      routes: [
        GoRoute(
          path: classResultsPath,
          builder: (_, _) => const Scaffold(body: ClassResultsPage()),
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

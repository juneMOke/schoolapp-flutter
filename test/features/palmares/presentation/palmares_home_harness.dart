import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_documents.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_v1_wire.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_wire.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_print_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_proclamation_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_sheet_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_tab_cubits.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_view_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/pages/palmares_home_page.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'palmares_demo.dart';

/// Un dépôt qui répond les exemples du contrat et compte les appels.
class FakePalmaresRepository implements PalmaresRepository {
  final calls = <String>[];

  /// Les questions de la proclamation, dans l'ordre.
  final asked = <ResultsQuestion>[];
  Map<String, dynamic> proclamationAnswer = demoProclamation();
  Map<String, dynamic> leadersAnswer = demoLeaders();
  Failure? proclamationFailure;
  Failure? branchesFailure;

  @override
  Future<Either<Failure, PalmaresProclamation>> proclamation(
    String y,
    ResultsQuestion q,
  ) async {
    calls.add('proclamation');
    asked.add(q);
    if (proclamationFailure case final failure?) return Left(failure);
    return Right(PalmaresV1Wire.proclamation(proclamationAnswer));
  }

  @override
  Future<Either<Failure, Palmares>> grid(PalmaresQuery query) async {
    calls.add('grid');
    return Right(PalmaresWire.parse(demoGrid(classroomId: query.classroomId)));
  }

  @override
  Future<Either<Failure, PalmaresBranches>> branches(
    String y,
    ResultsQuestion q,
  ) async {
    calls.add('branches:${q.scope.wire}');
    if (branchesFailure case final failure?) return Left(failure);
    return Right(PalmaresV1Wire.branches(demoBranches()));
  }

  @override
  Future<Either<Failure, PalmaresLeaders>> leaders(
    String y,
    ResultsQuestion q,
  ) async {
    calls.add('leaders:${q.scope.wire}');
    return Right(PalmaresV1Wire.leaders(leadersAnswer));
  }

  @override
  Future<Either<Failure, PrintableDocument>> proclamationPdf(
    String y,
    ResultsQuestion q,
  ) async => const Left(NetworkFailure('hors ligne'));

  @override
  Future<Either<Failure, PrintableDocument>> gridPdf(
    PalmaresQuery query,
    PalmaresGridDisplay affichage,
  ) async {
    calls.add('gridPdf:${affichage.wire}');
    return const Left(NetworkFailure('hors ligne'));
  }

  @override
  Future<Either<Failure, PrintableDocument>> branchesPdf(
    String y,
    ResultsQuestion q,
  ) async {
    calls.add('branchesPdf:${q.scope.wire}');
    return const Left(NetworkFailure('hors ligne'));
  }

  @override
  Future<Either<Failure, PrintableDocument>> leadersPdf(
    String y,
    ResultsQuestion q,
  ) async => const Left(NetworkFailure('hors ligne'));

  @override
  Future<Either<Failure, ClassResultsSpreadsheet>> proclamationXlsx(
    String y,
    ResultsQuestion q,
  ) async => const Left(NetworkFailure('hors ligne'));
}

class _MockYear
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class _MockClassrooms
    extends MockBloc<ClassroomOfflineEvent, ClassroomOfflineState>
    implements ClassroomOfflineBloc {}

const palmaresPath = '/resultats/resultats-palmares';

/// La vraie page sur un dépôt simulé, sous un vrai routeur. Sans
/// `AuthBloc`, les gardes laissent passer (Meilleurs élèves visible).
class PalmaresHomeHarness {
  final repository = FakePalmaresRepository();
  final year = _MockYear();
  final classrooms = _MockClassrooms();
  GoRouter? router;

  void setUp() {
    final getIt = GetIt.instance;
    getIt.registerSingleton<PalmaresRepository>(repository);
    getIt.registerFactory(() => PalmaresProclamationCubit(repository));
    getIt.registerFactory(PalmaresViewCubit.new);
    getIt.registerFactory(PalmaresPrintCubit.new);
    getIt.registerFactory(() => PalmaresGridCubit(repository));
    getIt.registerFactory(() => PalmaresSheetCubit(repository));
    getIt.registerFactory(() => PalmaresBranchesCubit(repository));
    getIt.registerFactory(() => PalmaresLeadersCubit(repository));
    getIt.registerFactory<AcademicYearContextBloc>(() => year);
    getIt.registerFactory<ClassroomOfflineBloc>(() => classrooms);
    whenListen(
      year,
      const Stream<AcademicYearContextState>.empty(),
      initialState: AcademicYearContextState(
        status: AcademicYearContextLoadStatus.success,
        context: AcademicYearContext(
          academicYear: const AcademicYear(
            id: 'y1',
            name: '2026-2027',
            current: true,
          ),
          schoolLevelGroups: [
            SchoolLevelGroupBundle(
              group: SchoolLevelGroup(
                id: cycle2,
                name: 'Cycle secondaire',
                code: 'SEC',
              ),
              levels: [
                SchoolLevel(
                  id: level7,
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
      initialState: ClassroomOfflineState(
        classroomsStatus: ClassroomStatus.success,
        classrooms: [
          for (final (id, name) in [
            (roomA, '7e A'),
            (roomB, '7e B'),
            (roomC, '7e C'),
          ])
            OfflineClassroom(
              id: id,
              academicYearId: 'y1',
              schoolLevelId: level7,
              name: name,
            ),
        ],
      ),
    );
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
    bool reduceMotion = false,
    bool rail = false,
  }) async {
    tester.view.physicalSize = size;
    if (reduceMotion) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    if (textScale != 1.0) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    router = GoRouter(
      initialLocation: query.isEmpty ? palmaresPath : '$palmaresPath?$query',
      routes: [
        GoRoute(
          path: palmaresPath,
          builder: (_, _) => Scaffold(
            // La place du menu replié, à gauche de la page.
            body: Padding(
              padding: EdgeInsets.only(left: rail ? 84 : 0),
              child: const PalmaresHomePage(),
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
  }
}

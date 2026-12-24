import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/domain/repositories/offline/classroom_offline_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/result_documents/data/result_documents_wire.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_preview.dart';
import 'package:school_app_flutter/features/result_documents/domain/repositories/result_documents_repository.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_choice_cubits.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_generation_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_history_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_open_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_preview_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/pages/documents_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../palmares/presentation/palmares_home_harness.dart'
    show FakePalmaresRepository;
import 'documents_demo.dart';

/// Un serveur simulé : il garde ce qu'on lui demande et répond ce qu'on lui
/// dit de répondre.
class FakeDocumentsRepository implements ResultDocumentsRepository {
  final previews = <ResultDocumentChoice>[];
  final generated = <(ResultDocumentChoice, String)>[];
  final filters = <(ResultDocumentsFilter, int)>[];
  final followed = <String>[];
  final opened = <(String, int)>[];

  Map<String, dynamic> previewAnswer = demoPreview();
  Failure? previewFailure;
  Map<String, dynamic> historyAnswer = demoHistory();
  Failure? historyFailure;

  /// Les réponses successives d'un dépôt puis du suivi ; la dernière se
  /// répète.
  List<Either<Failure, Map<String, dynamic>>> generation = [];
  List<Either<Failure, Map<String, dynamic>>> tracking = [
    Right(demoDocument(50)),
  ];
  Failure? fileFailure;

  Either<Failure, ResultDocument> _next(
    List<Either<Failure, Map<String, dynamic>>> from,
  ) => (from.length > 1 ? from.removeAt(0) : from.single).map(
    ResultDocumentsWire.document,
  );

  @override
  Future<Either<Failure, ResultDocumentPreview>> preview(
    String academicYearId,
    ResultDocumentChoice choice,
  ) async {
    previews.add(choice);
    if (previewFailure case final failure?) return Left(failure);
    return Right(ResultDocumentsWire.preview(previewAnswer));
  }

  @override
  Future<Either<Failure, ResultDocument>> generate(
    String academicYearId,
    ResultDocumentChoice choice, {
    required String id,
  }) async {
    generated.add((choice, id));
    if (generation.isEmpty) {
      return Right(
        ResultDocumentsWire.document({
          ...demoDocument(0, status: 'EN_COURS', value: null, done: 0),
          'id': id,
          'document': choice.kind.wire,
          'parMoi': true,
        }),
      );
    }
    return _next(generation);
  }

  @override
  Future<Either<Failure, ResultDocument>> document(String id) async {
    followed.add(id);
    return _next(tracking);
  }

  @override
  Future<Either<Failure, PrintableDocument>> file(String id, int rank) async {
    opened.add((id, rank));
    if (fileFailure case final failure?) return Left(failure);
    return Right(PrintableDocument(bytes: Uint8List(0), fileName: 'x.pdf'));
  }

  @override
  Future<Either<Failure, ResultDocumentsPage>> history(
    String academicYearId,
    ResultDocumentsFilter filter, {
    required int page,
    required int size,
  }) async {
    filters.add((filter, page));
    if (historyFailure case final failure?) return Left(failure);
    return Right(ResultDocumentsWire.page(historyAnswer));
  }
}

class CountingIds implements IdGenerator {
  int count = 0;

  @override
  String newId() => 'id-${++count}';
}

class _MockYear
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class _MockClassrooms
    extends MockBloc<ClassroomOfflineEvent, ClassroomOfflineState>
    implements ClassroomOfflineBloc {}

class MockRoster extends Mock implements ClassroomOfflineRepository {}

const documentsPath = '/resultats/resultats-documents';

SchoolLevel _level(String id, String name, int order) => SchoolLevel(
  id: id,
  name: name,
  code: name,
  displayOrder: order,
  splitIntoClassrooms: true,
);

/// La vraie page sur un dépôt simulé, sous un vrai routeur. Sans `AuthBloc`,
/// les gardes laissent passer (Prix visible).
class DocumentsHarness {
  final repository = FakeDocumentsRepository();
  final frise = FakePalmaresRepository()..proclamationAnswer = demoFrise();
  final year = _MockYear();
  final classrooms = _MockClassrooms();
  final roster = MockRoster();
  GoRouter? router;

  void setUp() {
    final getIt = GetIt.instance;
    getIt.registerFactory(DocumentsViewCubit.new);
    getIt.registerFactory(() => DocumentsFriseCubit(frise));
    getIt.registerFactory(() => DocumentsRosterCubit(roster));
    getIt.registerFactory(() => DocumentPreviewCubit(repository));
    getIt.registerFactory(
      () => DocumentGenerationCubit(repository, CountingIds()),
    );
    getIt.registerFactory(() => DocumentHistoryCubit(repository));
    getIt.registerFactory(() => DocumentOpenCubit(repository));
    getIt.registerFactory<AcademicYearContextBloc>(() => year);
    getIt.registerFactory<ClassroomOfflineBloc>(() => classrooms);
    when(
      () => roster.getRoster(classroomId: any(named: 'classroomId')),
    ).thenAnswer(
      (i) async => Right([
        ClassroomMember(
          id: 'm1',
          studentId: emmanuel,
          classroomId: i.namedArguments[#classroomId] as String,
          academicYearId: 'y1',
          studentFirstName: 'Emmanuel',
          studentLastName: 'MBAYA',
          studentMiddleName: 'NUMBI',
          studentGender: ClassroomMemberGender.male,
        ),
      ]),
    );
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
                id: cyclePrimary,
                name: 'Cycle primaire',
                code: 'PRI',
              ),
              levels: [_level(uid(12), '1ère primaire', 1)],
            ),
            SchoolLevelGroupBundle(
              group: SchoolLevelGroup(
                id: cycleSecondary,
                name: 'Cycle secondaire',
                code: 'SEC',
              ),
              levels: [_level(level7, '7ème (CTEB)', 7)],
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
          for (var i = 0; i < 18; i++)
            OfflineClassroom(
              id: i < 3 ? uid(1 + i) : uid(300 + i),
              academicYearId: 'y1',
              schoolLevelId: i < 3 ? level7 : uid(12),
              name: i < 3 ? '7e ${'ABC'[i]}' : '1ère ${i - 2}',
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
    Size size = const Size(1440, 2400),
    double textScale = 1.0,
    bool reduceMotion = false,
    bool rail = false,
    bool settle = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    if (reduceMotion) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    if (textScale != 1.0) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    router = GoRouter(
      initialLocation: query.isEmpty ? documentsPath : '$documentsPath?$query',
      routes: [
        GoRoute(
          path: documentsPath,
          builder: (_, _) => Scaffold(
            // La place du menu replié, à gauche de la page.
            body: Padding(
              padding: EdgeInsets.only(left: rail ? 84 : 0),
              child: const ResultDocumentsHomePage(),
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
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
    }
  }
}

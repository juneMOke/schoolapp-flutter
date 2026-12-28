import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board_repository.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/cubit/class_lists_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/cubit/homeroom_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/pages/class_lists_page.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/features/school/domain/entities/school.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../hr_personnel/presentation/hr_personnel_harness.dart';
import '../../lists_builders.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Offline extends MockBloc<ClassroomOfflineEvent, ClassroomOfflineState>
    implements ClassroomOfflineBloc {}

class _Navigation extends MockBloc<NavigationEvent, NavigationState>
    implements NavigationBloc {}

class FakeBoards implements ClassesBoardRepository {
  Either<Failure, ClassesBoard> board = Right(schoolBoard());
  Set<String> own = {};
  final _changes = StreamController<void>.broadcast();

  void change(ClassesBoard next) {
    board = Right(next);
    _changes.add(null);
  }

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Either<Failure, ClassesBoard>> read(String yearId) async => board;

  @override
  Future<Either<Failure, Set<String>>> ownClassroomIds() async => Right(own);

  @override
  Future<Either<Failure, PastYearBoard>> rereadPast(String id) => readPast(id);

  @override
  Future<Either<Failure, PastYearBoard>> readPast(String yearId) async =>
      const Left(ServerFailure());
}

class FakeLists implements ClassListsRepository {
  final requests = <ClassListRequest>[];
  final cancels = <ClassListCancel?>[];
  final homerooms = <(String, String?)>[];

  /// Ce que l'envoi de la file change avant le document.
  void Function()? onSent;

  /// Retient la réponse, pour voir l'attente.
  Completer<void>? gate;
  Either<Failure, PrintableDocument> document = Right(
    PrintableDocument(bytes: Uint8List(4), fileName: 'liste.pdf'),
  );
  Either<Failure, List<HomeroomCandidate>> staff = const Right([
    HomeroomCandidate(
      id: 't1',
      lastName: 'KASONGO',
      surname: '',
      firstName: 'Mwamba',
    ),
    HomeroomCandidate(
      id: 't2',
      lastName: 'LÉMBA',
      surname: '',
      firstName: 'Alice',
    ),
  ]);
  Either<Failure, Unit> saved = const Right(unit);

  @override
  Future<Either<Failure, PrintableDocument>> download(
    ClassListRequest request, {
    ClassListCancel? cancel,
  }) async {
    requests.add(request);
    cancels.add(cancel);
    await gate?.future;
    onSent?.call();
    return document;
  }

  @override
  Future<Either<Failure, List<HomeroomCandidate>>> teachers() async => staff;

  @override
  Future<Either<Failure, Unit>> setHomeroomTeacher(
    String classroomId,
    String? teacherId,
  ) async {
    homerooms.add((classroomId, teacherId));
    return saved;
  }
}

const kDirection = [
  Perm.enrollmentRead,
  Perm.classroomRead,
  Perm.classroomWrite,
];
const kSecretary = [Perm.enrollmentRead, Perm.classroomRead];
const kTeacher = [Perm.classroomRead, Perm.academicsGradeWrite];

/// L'écran, sa lecture et son serveur, tous deux feints.
class ListsHarness {
  final boards = FakeBoards();
  final lists = FakeLists();
  final bus = ClassroomMovementChangeBus();
  final ClassroomOfflineBloc offline = _Offline();
  final NavigationBloc navigation = _Navigation();
  final boundary = GlobalKey();
  GoRouter? router;

  ListsHarness() {
    final getIt = GetIt.instance;
    getIt
      ..registerFactory(ClassListsCubit.new)
      ..registerFactory(() => HomeroomCubit(lists))
      ..registerFactory<ClassListsRepository>(() => lists)
      ..registerSingleton<ClassroomMovementChangeBus>(bus);
    addTearDown(getIt.reset);
    addTearDown(bus.dispose);
  }

  String get location =>
      router!.routerDelegate.currentConfiguration.uri.toString();

  Future<void> pump(
    WidgetTester tester, {
    Size? size = const Size(1280, 1600),
    List<Perm> rights = kDirection,
    SyncStatus network = SyncStatus.synced,
    ClassroomStatus sync = ClassroomStatus.success,
    String? at,
    Locale locale = const Locale('fr'),
  }) async {
    if (size != null) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
    }
    reduceMotion(tester);
    final auth = _Auth();
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: AuthState(
        status: AuthStatus.authenticated,
        permissions: [for (final p in rights) p.wire],
      ),
    );
    final year = MockAcademicYearContextBloc();
    whenListen(
      year,
      const Stream<AcademicYearContextState>.empty(),
      initialState: const AcademicYearContextState(
        status: AcademicYearContextLoadStatus.success,
        context: AcademicYearContext(
          academicYear: AcademicYear(
            id: 'year-1',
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
      initialState: const SchoolIdentityState(
        school: School(
          id: 's',
          name: 'Complexe scolaire Test',
          city: 'Kinshasa',
          municipality: 'Gombe',
        ),
      ),
    );
    whenListen(
      offline,
      const Stream<ClassroomOfflineState>.empty(),
      initialState: ClassroomOfflineState(syncStatus: sync),
    );
    whenListen(
      navigation,
      const Stream<NavigationState>.empty(),
      initialState: const NavigationState(
        currentTitle: '',
        isSidebarExpanded: false,
        menuItems: [],
      ),
    );
    final board = ClassesBoardCubit(boards);
    addTearDown(board.close);
    final page = Scaffold(
      body: ClassListsPage(
        now: () => DateTime(2026, 12, 27),
        pdfPreviewBuilder: (_) => const Text('page du document'),
      ),
    );
    final app = at == null
        ? MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: page,
          )
        : MaterialApp.router(
            theme: AppTheme.light,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router = GoRouter(
              initialLocation: at,
              routes: [
                GoRoute(path: '/listes', builder: (_, _) => page),
                GoRoute(
                  path: '/:rest(.*)',
                  builder: (_, state) => Text('ailleurs ${state.uri}'),
                ),
              ],
            ),
          );
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<AcademicYearContextBloc>.value(value: year),
            BlocProvider<SchoolIdentityCubit>.value(value: school),
            BlocProvider<SyncStatusCubit>.value(value: networkAt(network)),
            BlocProvider<ClassroomOfflineBloc>.value(value: offline),
            BlocProvider<NavigationBloc>.value(value: navigation),
            BlocProvider<ClassesBoardCubit>.value(value: board),
          ],
          child: app,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Primaire, puis la classe [name].
  Future<void> openClass(WidgetTester tester, String name) async {
    if (find.text('Primaire').evaluate().isNotEmpty) {
      await tap(tester, find.text('Primaire').first);
    } else {
      await tap(tester, find.text('PRIM').first);
    }
    await tap(tester, find.text(name));
  }

  static const _shots = String.fromEnvironment('SHOTS');

  Future<void> shoot(WidgetTester tester, String name) async {
    if (_shots.isEmpty) return;
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await render.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$_shots/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
    });
  }
}

/// Sans les polices du dépôt, une capture n'est que des blocs.
Future<void> loadListsFonts() async {
  Future<void> font(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      loader.addFont(
        File(path).readAsBytes().then((b) => ByteData.sublistView(b)),
      );
    }
    await loader.load();
  }

  await font('Inter', [
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/inter/Inter_18pt-$weight.ttf',
  ]);
  await font('Lora', ['assets/fonts/lora/Lora-SemiBold.ttf']);
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    await font('MaterialIcons', [
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  }
}

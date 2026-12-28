import 'dart:io';
import 'dart:ui' as ui;

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/cubit/classes_dash_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/pages/classes_dash_screen.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'class_dash_samples.dart';
import 'classes_dash_cubit_test.dart' show FakeYears;

class MockYearBloc
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class MockOfflineBloc
    extends MockBloc<ClassroomOfflineEvent, ClassroomOfflineState>
    implements ClassroomOfflineBloc {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class MockSyncCubit extends MockCubit<SyncStatusState>
    implements SyncStatusCubit {}

/// La lecture commune, en mémoire.
class FakeBoards implements ClassesBoardRepository {
  Either<Failure, ClassesBoard> current;
  Either<Failure, PastYearBoard> past;

  FakeBoards({
    Either<Failure, ClassesBoard>? current,
    Either<Failure, PastYearBoard>? past,
  }) : current = current ?? Right(sampleBoard()),
       past = past ?? const Left(NetworkFailure());

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<Either<Failure, ClassesBoard>> read(String academicYearId) async =>
      current;

  @override
  Future<Either<Failure, Set<String>>> ownClassroomIds() async =>
      const Right({});

  @override
  Future<Either<Failure, PastYearBoard>> rereadPast(String id) => readPast(id);

  @override
  Future<Either<Failure, PastYearBoard>> readPast(
    String academicYearId,
  ) async => past;
}

final kNow = DateTime.utc(2026, 12, 28, 9);

const kReady = AcademicYearContextLoadStatus.success;

AcademicYearContextState yearState() => AcademicYearContextState(
  status: kReady,
  context: AcademicYearContext(
    academicYear: AcademicYear(
      id: 'ay-1',
      name: '2026-2027',
      current: true,
      startDate: DateTime(2026, 9, 1),
    ),
    schoolLevelGroups: const [],
  ),
);

class ClassDashBench {
  final FakeBoards boards;
  final FakeYears years;
  final auth = MockAuthBloc();
  final offline = MockOfflineBloc();
  final year = MockYearBloc();
  final boundary = GlobalKey();
  GoRouter? router;

  ClassDashBench({FakeBoards? boards, FakeYears? years})
    : boards = boards ?? FakeBoards(),
      years = years ?? FakeYears();

  String get address =>
      router!.routerDelegate.currentConfiguration.uri.toString();

  Future<void> pump(
    WidgetTester tester, {
    Size? size = const Size(1280, 2600),
    List<String> permissions = const [
      'classroom.stats.read',
      'classroom.read',
      'enrollment.read',
    ],
    AcademicYearContextState? yearContext,
    SyncStatusState? sync,
    String location = '/home/classes-dashboard',
    bool settle = true,
  }) async {
    if (size != null) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
    }
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: AuthState(
        status: AuthStatus.authenticated,
        permissions: permissions,
      ),
    );
    whenListen(
      year,
      const Stream<AcademicYearContextState>.empty(),
      initialState: yearContext ?? yearState(),
    );
    whenListen(
      offline,
      const Stream<ClassroomOfflineState>.empty(),
      initialState: const ClassroomOfflineState(),
    );
    final status = MockSyncCubit();
    whenListen(
      status,
      const Stream<SyncStatusState>.empty(),
      initialState:
          sync ??
          SyncStatusState(
            status: SyncStatus.synced,
            lastSyncAtMs: kNow
                .subtract(const Duration(minutes: 3))
                .millisecondsSinceEpoch,
          ),
    );
    final page = MultiBlocProvider(
      providers: [
        BlocProvider<ClassesBoardCubit>(
          create: (_) => ClassesBoardCubit(boards),
        ),
        BlocProvider<ClassesDashCubit>(create: (_) => ClassesDashCubit(years)),
      ],
      child: TightTextTheme(child: ClassesDashScreen(now: () => kNow)),
    );
    final routes = router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/home/:sub',
          builder: (_, state) =>
              state.pathParameters['sub'] == 'classes-dashboard'
              ? page
              : const Scaffold(body: Text('autre onglet')),
        ),
      ],
    );
    addTearDown(routes.dispose);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<AcademicYearContextBloc>.value(value: year),
            BlocProvider<ClassroomOfflineBloc>.value(value: offline),
            BlocProvider<SyncStatusCubit>.value(value: status),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: routes,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
          ),
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  /// Une image dans le dossier donné par `--dart-define=CAPTURES=…`.
  Future<void> shoot(WidgetTester tester, String name) async {
    const folder = String.fromEnvironment('CAPTURES');
    if (folder.isEmpty) return;
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await render.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$folder/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
    });
  }
}

/// Les polices de l'application, pour une capture lisible.
Future<void> loadFonts() async {
  Future<void> font(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      loader.addFont(File(path).readAsBytes().then(ByteData.sublistView));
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

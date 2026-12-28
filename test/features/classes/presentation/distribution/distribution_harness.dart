import 'dart:io';
import 'dart:ui' as ui;

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/domain/entities/authenticated_user.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/class_distribution_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/level_movements_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/pages/classes_distribution_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'distribution_fixtures.dart';

const _shots = String.fromEnvironment('CAPTURES');

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class MockYearBloc
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class MockClassroomBloc
    extends MockBloc<ClassroomOfflineEvent, ClassroomOfflineState>
    implements ClassroomOfflineBloc {}

/// Le secrétariat : il répartit et désactive.
const kSecretary = [
  Perm.classroomRead,
  Perm.classroomAssign,
  Perm.enrollmentRead,
  Perm.enrollmentSuspend,
];

/// La page entière, sur une lecture et des gestes en mémoire.
class DistributionBench {
  final FakeBoardRepository board;
  final movements = FakeMovementRepository();
  final auth = MockAuthBloc();
  final year = MockYearBloc();
  final classrooms = MockClassroomBloc();
  final _boundary = GlobalKey();
  late GoRouter router;

  DistributionBench({
    ClassesBoard? board,
    List<Perm> permissions = kSecretary,
    AcademicYearContextState? yearState,
  }) : board = FakeBoardRepository(board ?? schoolBoard) {
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: AuthState(
        status: AuthStatus.authenticated,
        permissions: [for (final p in permissions) p.wire],
        user: const AuthenticatedUser(
          id: 'u1',
          email: 'secretariat@example.test',
          firstName: 'Agent',
          lastName: 'Témoin',
          role: 'SECRETARY',
          schoolId: 'go',
        ),
      ),
    );
    final state =
        yearState ??
        AcademicYearContextState(
          status: AcademicYearContextLoadStatus.success,
          context: AcademicYearContext(
            academicYear: AcademicYear(
              id: 'y',
              name: '2026-2027',
              startDate: DateTime(2026, 9),
              endDate: DateTime(2027, 7),
              current: true,
            ),
            schoolLevelGroups: const [],
          ),
        );
    whenListen(
      year,
      Stream.value(state),
      initialState: const AcademicYearContextState.initial(),
    );
    whenListen(
      classrooms,
      const Stream<ClassroomOfflineState>.empty(),
      initialState: const ClassroomOfflineState(),
    );
    // Un geste enregistré se lit aussitôt, comme sur la tablette.
    movements.onRecord = (r) =>
        this.board.change(moveLines(this.board.board, r.lines));
    GetIt.instance
      ..registerFactory(
        () => ClassDistributionCubit(
          board: this.board,
          movements: movements,
          verdicts: movements.verdicts.stream,
        ),
      )
      ..registerFactory(() => LevelMovementsCubit(movements));
    addTearDown(GetIt.instance.reset);
  }

  Future<void> pump(
    WidgetTester tester, {
    Size? size,
    String location = '/org',
    bool motion = false,
  }) async {
    if (size != null) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
    }
    router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/org',
          builder: (_, _) => const ClassesDistributionPage(),
        ),
        GoRoute(
          path: '/away',
          builder: (_, _) => const Scaffold(body: Text('ailleurs')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      RepaintBoundary(
        key: _boundary,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<AcademicYearContextBloc>.value(value: year),
            BlocProvider<ClassroomOfflineBloc>.value(value: classrooms),
            BlocProvider(create: (_) => ClassesBoardCubit(board)),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: !motion),
              child: child!,
            ),
            routerConfig: router,
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Uri get address => router.routerDelegate.currentConfiguration.uri;

  /// L'image de ce qui est à l'écran, dans `--dart-define=CAPTURES=dossier`.
  Future<void> shoot(WidgetTester tester, String name) async {
    if (_shots.isEmpty) return;
    final render =
        _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await render.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$_shots/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
    });
  }
}

/// Laisse finir les lectures et les entrées, sans attendre les boucles (un
/// squelette bat toujours).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Touche ce qui se voit ; sinon amène-le au milieu de la page, hors de la
/// barre collée — dont une copie invisible garde la place.
Future<void> tapShown(WidgetTester tester, Finder finder) async {
  if (finder.hitTestable().evaluate().isEmpty) {
    await Scrollable.ensureVisible(tester.element(finder.last), alignment: 0.5);
    await settle(tester);
  }
  await tester.tap(finder.hitTestable().first);
  await settle(tester);
}

Future<void> loadFonts() async {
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

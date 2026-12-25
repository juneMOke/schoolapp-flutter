import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_preview_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_document_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_print_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_remise_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_view_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_feature_scope.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_page.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/periode_scolaire.dart';
import 'package:school_app_flutter/features/resultats/domain/usecases/get_periodes_scolaires_usecase.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../class_results/fixtures/class_results_rich.dart';
import 'bulletins_fakes.dart';

class _MockYear
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class _MockClassrooms
    extends MockBloc<ClassroomOfflineEvent, ClassroomOfflineState>
    implements ClassroomOfflineBloc {}

class _MockAuth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const bulletinsPath = '/resultats/bulletins';
const _cycleId = '33333333-3333-4333-8333-333333333333';
const _levelId = '44444444-4444-4444-8444-444444444444';

const directionPerms = [
  'academics.result.read',
  'academics.grade.seal',
  'editique.write',
  'academics.bulletin.deliver',
  'academics.grade.enter',
];
const secretaryPerms = ['academics.result.read', 'academics.bulletin.deliver'];

/// Les 11 bulletins scellés de la 7e A sur une case : 10 classés, le 11e
/// non classé ; le 1er remis, les deux premiers visibles par
/// les parents.
List<BulletinScelle> sealedClass() => [
  for (var i = 1; i <= 11; i++)
    BulletinScelle(
      id: 'b$i',
      studentId: studentIdOf(i),
      nom: 'ELEVE$i',
      prenom: 'Prénom',
      rang: i == 11 ? null : i,
      pourcentage: i == 11 ? null : 80 - i * 3,
      numero: 'ETL-BU-2627-0082${(40 + i).toString().padLeft(2, '0')}',
      editiqueDocumentId: 'doc-$i',
      scelleLe: DateTime(2026, 12, 8),
      remisLe: i == 1 ? DateTime(2026, 12, 9) : null,
      visibleParents: i <= 2,
    ),
];

/// La vraie page des bulletins, sous un vrai routeur, sur des dépôts
/// simulés : l'année en trimestres ([trimestres]), la 7e A.
class BulletinsScreenHarness {
  final repo = FakeBulletinsRepository(list: Right(sealedClass()));
  final results = MockClassResultsRepository();
  final year = _MockYear();
  final classrooms = _MockClassrooms();
  late FakeResultatsRepository periodes = FakeResultatsRepository(
    Right(trimestres()),
  );
  GoRouter? router;

  void setUp({List<PeriodeScolaire>? annee}) {
    if (annee != null) periodes = FakeResultatsRepository(Right(annee));
    final getIt = GetIt.instance;
    getIt.registerFactory(
      () => BulletinsCubit(GetPeriodesScolairesUseCase(periodes), repo),
    );
    getIt.registerFactory(() => ClotureCubit(repo));
    getIt.registerFactory(() => BulletinPrintCubit(repo, results));
    getIt.registerFactory(() => BulletinsCibleCubit(repo, results));
    getIt.registerFactory(BulletinsViewCubit.new);
    getIt.registerFactory(() => BulletinsRemiseCubit(repo));
    getIt.registerFactory(() => BulletinDocumentCubit(repo, results));
    getIt.registerFactory(() => BulletinPreviewCubit(repo, results));
    getIt.registerLazySingleton(PullCompletionBus.new);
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
        ],
      ),
    );
    when(
      () => results.classResults(
        academicYearId: any(named: 'academicYearId'),
        classroomId: any(named: 'classroomId'),
        cibleKey: any(named: 'cibleKey'),
      ),
    ).thenAnswer((_) async => Right(richClassResults()));
    when(
      () => results.sheet(
        classroomId: any(named: 'classroomId'),
        studentId: any(named: 'studentId'),
        cibleKey: any(named: 'cibleKey'),
      ),
    ).thenAnswer((_) async => Right(richSheet(1)));
  }

  Future<void> tearDown() async {
    router?.dispose();
    await GetIt.instance.reset();
  }

  Map<String, String> get address =>
      router!.routerDelegate.currentConfiguration.uri.queryParameters;

  Widget _withAuth(Widget child, List<String>? permissions) {
    if (permissions == null) return child;
    final auth = _MockAuth();
    final state = AuthState(
      status: AuthStatus.authenticated,
      permissions: permissions,
    );
    whenListen(auth, const Stream<AuthState>.empty(), initialState: state);
    return BlocProviderScope(auth: auth, child: child);
  }

  Future<void> pump(
    WidgetTester tester, {
    String query = '',
    List<String>? permissions = directionPerms,
  }) async {
    router = GoRouter(
      initialLocation: query.isEmpty ? bulletinsPath : '$bulletinsPath?$query',
      routes: [
        GoRoute(
          path: bulletinsPath,
          builder: (_, _) => _withAuth(
            const Scaffold(body: BulletinsFeatureScope(child: BulletinsPage())),
            permissions,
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

/// Pose l'[AuthBloc] simulé au-dessus de la page.
class BlocProviderScope extends StatelessWidget {
  final AuthBloc auth;
  final Widget child;

  const BlocProviderScope({super.key, required this.auth, required this.child});

  @override
  Widget build(BuildContext context) =>
      BlocProvider<AuthBloc>.value(value: auth, child: child);
}

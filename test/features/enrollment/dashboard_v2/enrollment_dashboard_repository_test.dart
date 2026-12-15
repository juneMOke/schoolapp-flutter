import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_dashboard_api.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';
import 'enrollment_dashboard_v2_fixtures.dart';

class _MockApi extends Mock implements EnrollmentDashboardApi {}

class _MockConnectivity extends Mock implements ConnectivityService {}

DioException _dio(Failure failure) => DioException(
  requestOptions: RequestOptions(path: '/api/v1/enrollment-stats/overview'),
  error: failure,
);

EnrollmentOverview _right(dynamic result) =>
    result.getOrElse(() => throw StateError('échec')) as EnrollmentOverview;

Object? _left(dynamic result) => result.fold((f) => f, (_) => null);

/// Le serveur d'abord ; la dernière vue d'ensemble, datée, quand et
/// seulement quand le réseau manque.
void main() {
  late Database db;
  late _MockApi api;
  late _MockConnectivity connectivity;
  late EnrollmentDashboardRepositoryImpl repo;

  EnrollmentDashboardRepositoryImpl repoFor(String schoolId) =>
      EnrollmentDashboardRepositoryImpl(
        api: api,
        cache: EnrollmentDashboardCacheDao(db),
        currentUser: CurrentUserContext()..set('u-1', schoolId: schoolId),
        connectivity: connectivity,
      );

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  setUp(() async {
    db = await openFullOfflineDb();
    api = _MockApi();
    connectivity = _MockConnectivity();
    when(() => connectivity.isOnline()).thenAnswer((_) async => true);
    when(() => api.overview()).thenAnswer((_) async => overviewJson());
    repo = repoFor('E1');
  });
  tearDown(() async => db.close());

  group('vue d’ensemble', () {
    test('en ligne, puis hors ligne : la même vue, marquée photo', () async {
      final fresh = _right(await repo.overview('ay-26'));
      expect(fresh.fromCache, isFalse);

      when(() => connectivity.isOnline()).thenAnswer((_) async => false);
      final cached = _right(await repo.overview('ay-26'));
      expect(cached.fromCache, isTrue);
      expect(cached.situationAt, fresh.situationAt);
      expect(cached.classes, fresh.classes);
      verify(() => api.overview()).called(1);
    });

    test('une coupure en vol se replie sur la photo', () async {
      await repo.overview('ay-26');
      when(
        () => api.overview(),
      ).thenThrow(_dio(const NetworkFailure('coupure')));
      expect(_right(await repo.overview('ay-26')).fromCache, isTrue);
    });

    test('hors ligne sans photo : l’erreur réseau', () async {
      when(() => connectivity.isOnline()).thenAnswer((_) async => false);
      expect(_left(await repo.overview('ay-26')), isA<NetworkFailure>());
    });

    test('un 403 ne se replie jamais sur la photo', () async {
      await repo.overview('ay-26');
      when(
        () => api.overview(),
      ).thenThrow(_dio(const UnauthorizedFailure('403')));
      expect(_left(await repo.overview('ay-26')), isA<UnauthorizedFailure>());
    });

    test('la photo est scopée école et année', () async {
      await repo.overview('ay-26');
      when(() => connectivity.isOnline()).thenAnswer((_) async => false);
      expect((await repoFor('E2').overview('ay-26')).isLeft(), isTrue);
      expect((await repo.overview('ay-25')).isLeft(), isTrue);
    });

    test(
      'une réponse illisible est une erreur, pas un tableau à zéro',
      () async {
        when(() => api.overview()).thenAnswer((_) async => {'oops': 1});
        expect(_left(await repo.overview('ay-26')), isA<ServerFailure>());
      },
    );
  });

  group('brouillons du poste', () {
    Future<void> enrollment(String id, String year, String sync) =>
        db.insert('enrollments', {
          'id': id,
          'student_id': 's-$id',
          'enrollment_type': 'NEW',
          'status': 'IN_PROGRESS',
          'academic_year_id': year,
          'enrollment_date': '2026-09-05',
          'sync_status': sync,
        });

    test('seuls les brouillons de l’année se comptent', () async {
      await enrollment('a', 'ay-26', 'DRAFT');
      await enrollment('b', 'ay-26', 'DRAFT');
      await enrollment('c', 'ay-26', 'PENDING_SYNC');
      await enrollment('d', 'ay-25', 'DRAFT');
      expect(await repo.deviceDrafts('ay-26'), 2);
      expect(await repo.deviceDrafts('ay-24'), 0);
    });
  });

  group('rythme, réinscription', () {
    test('la période part telle quelle', () async {
      when(() => api.rhythm(any())).thenAnswer((_) async => rhythmWeekJson());
      final r = await repo.rhythm(const RhythmPeriod(RhythmPeriodKind.week));
      expect(r.isRight(), isTrue);
      verify(() => api.rhythm({'period': 'week'})).called(1);
    });

    test('404 : pas de réinscription à suivre, sans erreur', () async {
      when(
        () => api.reenrollment(),
      ).thenThrow(_dio(const NotFoundFailure('REENROLLMENT_MODULE_DISABLED')));
      final r = await repo.reenrollment();
      expect(r.getOrElse(() => throw StateError('')), isNull);
    });

    test('« À relancer » : en attente avant l’échéance, par 10', () async {
      when(
        () => api.pendingReenrollment(any()),
      ).thenAnswer((_) async => pendingJson());
      await repo.pendingReenrollment(
        const PendingReenrollmentQuery(
          deadlinePassed: false,
          previousClassroomId: 'k-1a-25',
        ),
      );
      verify(
        () => api.pendingReenrollment({
          'status': 'PENDING',
          'previousClassroomId': 'k-1a-25',
          'page': 0,
          'size': 10,
        }),
      ).called(1);
    });
  });
}

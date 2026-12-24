import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/class_results/data/class_results_api.dart';
import 'package:school_app_flutter/features/class_results/data/class_results_cache_dao.dart';
import 'package:school_app_flutter/features/class_results/data/class_results_repository_impl.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';
import '../fixtures/class_results_fixtures.dart';

class _MockApi extends Mock implements ClassResultsApi {}

class _MockConnectivity extends Mock implements ConnectivityService {}

Response<Object?> _ok(Object? data, {int status = 200, String? etag}) =>
    Response<Object?>(
      requestOptions: RequestOptions(
        path: '/api/v1/academics/resultats-classe',
      ),
      statusCode: status,
      data: data,
      headers: Headers.fromMap({
        if (etag != null) 'etag': [etag],
      }),
    );

DioException _dioStatus(int status) => DioException(
  requestOptions: RequestOptions(path: '/api/v1/academics/resultats-classe'),
  response: Response<Object?>(
    requestOptions: RequestOptions(path: '/x'),
    statusCode: status,
    data: {'code': 'FORBIDDEN'},
  ),
  type: DioExceptionType.badResponse,
);

/// Le serveur d'abord ; la copie datée quand — et seulement quand — le
/// réseau manque, pour la même classe et la même cible demandée.
void main() {
  late Database db;
  late _MockApi api;
  late _MockConnectivity connectivity;
  late ClassResultsRepositoryImpl repo;
  final fetchedAt = DateTime(2027, 4, 15, 10);

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  setUp(() async {
    db = await openFullOfflineDb();
    api = _MockApi();
    connectivity = _MockConnectivity();
    when(() => connectivity.isOnline()).thenAnswer((_) async => true);
    repo = ClassResultsRepositoryImpl(
      api: api,
      cache: ClassResultsCacheDao(db),
      connectivity: connectivity,
      now: () => fetchedAt,
    );
  });
  tearDown(() async => db.close());

  Future<void> primeCopy() async {
    when(
      () => api.classResults(any(), etag: any(named: 'etag')),
    ).thenAnswer((_) async => _ok(classResultsJson(), etag: 'W/"1"'));
    await repo.classResults(academicYearId: 'y1', classroomId: 'k7a');
  }

  test('sans cible, on demande la dernière étape scellée', () async {
    await primeCopy();
    verify(
      () => api.classResults({
        'classroomId': 'k7a',
        'defaut': 'DERNIERE_SCELLEE',
      }, etag: null),
    ).called(1);
  });

  test('la même question renvoie l’ETag ; 304 reprend la copie', () async {
    await primeCopy();
    when(
      () => api.classResults(any(), etag: 'W/"1"'),
    ).thenAnswer((_) async => _ok(null, status: 304));
    final result = await repo.classResults(
      academicYearId: 'y1',
      classroomId: 'k7a',
    );
    expect(result.isRight(), isTrue);
    result.fold((_) {}, (v) {
      expect(v.entete.classe, '7e A');
      expect(v.cachedAt, isNull, reason: 'confirmée par le serveur');
    });
  });

  test('hors ligne : la copie, datée', () async {
    await primeCopy();
    when(() => connectivity.isOnline()).thenAnswer((_) async => false);
    final result = await repo.classResults(
      academicYearId: 'y1',
      classroomId: 'k7a',
    );
    result.fold((_) => fail('copie attendue'), (v) {
      expect(v.cachedAt, fetchedAt);
    });
  });

  test(
    'hors ligne sur une autre cible : pas de copie, NetworkFailure',
    () async {
      await primeCopy();
      when(() => connectivity.isOnline()).thenAnswer((_) async => false);
      final result = await repo.classResults(
        academicYearId: 'y1',
        classroomId: 'k7a',
        cibleKey: 'ANNEE',
      );
      expect(result.fold((f) => f, (_) => null), isA<NetworkFailure>());
    },
  );

  test('403 ne se replie jamais sur la copie', () async {
    await primeCopy();
    when(
      () => api.classResults(any(), etag: any(named: 'etag')),
    ).thenThrow(_dioStatus(403));
    final result = await repo.classResults(
      academicYearId: 'y1',
      classroomId: 'k7a',
    );
    expect(result.isLeft(), isTrue);
    expect(result.fold((f) => f, (_) => null), isNot(isA<NetworkFailure>()));
  });

  test('réponse illisible : ServerFailure, pas une page vide', () async {
    when(
      () => api.classResults(any(), etag: any(named: 'etag')),
    ).thenAnswer((_) async => _ok({'entete': {}}));
    final result = await repo.classResults(
      academicYearId: 'y1',
      classroomId: 'k7a',
    );
    expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
  });

  test(
    'fiche : classe, élève et cible partent ; hors ligne rien ne part',
    () async {
      when(
        () => api.sheet(any(), any()),
      ).thenAnswer((_) async => classResultsSheetJson());
      final result = await repo.sheet(
        classroomId: 'k7a',
        studentId: 's1',
        cibleKey: 'TRIMESTER:PERIODE:2',
      );
      expect(result.isRight(), isTrue);
      verify(
        () => api.sheet('s1', {
          'classroomId': 'k7a',
          'cibleKey': 'TRIMESTER:PERIODE:2',
        }),
      ).called(1);

      when(() => connectivity.isOnline()).thenAnswer((_) async => false);
      final offline = await repo.sheet(classroomId: 'k7a', studentId: 's1');
      expect(offline.fold((f) => f, (_) => null), isA<NetworkFailure>());
      verifyNever(
        () => api.sheet('s1', {
          'classroomId': 'k7a',
          'defaut': 'DERNIERE_SCELLEE',
        }),
      );
    },
  );

  test('hors ligne : la cible servie retrouve la copie du défaut', () async {
    // Ouverte sans cible, la page a reçu le 2ème trimestre ; l'adresse
    // porte désormais cette cible (F5, Précédent, lien partagé).
    await primeCopy();
    when(() => connectivity.isOnline()).thenAnswer((_) async => false);
    final result = await repo.classResults(
      academicYearId: 'y1',
      classroomId: 'k7a',
      cibleKey: 'TRIMESTER:PERIODE:2',
    );
    result.fold((_) => fail('copie attendue'), (v) {
      expect(v.entete.cibleKey, 'TRIMESTER:PERIODE:2');
      expect(v.cachedAt, fetchedAt);
    });
  });

  test('copie illisible : son ETag ne part pas', () async {
    await ClassResultsCacheDao(db).write(
      academicYearId: 'y1',
      classroomId: 'k7a',
      cibleKey: null,
      payload: const {'entete': 'cassé'},
      etag: 'W/"0"',
      fetchedAt: fetchedAt,
    );
    when(
      () => api.classResults(any(), etag: any(named: 'etag')),
    ).thenAnswer((_) async => _ok(classResultsJson(), etag: 'W/"1"'));
    final result = await repo.classResults(
      academicYearId: 'y1',
      classroomId: 'k7a',
    );
    expect(result.isRight(), isTrue);
    verify(
      () => api.classResults({
        'classroomId': 'k7a',
        'defaut': 'DERNIERE_SCELLEE',
      }, etag: null),
    ).called(1);
  });
}

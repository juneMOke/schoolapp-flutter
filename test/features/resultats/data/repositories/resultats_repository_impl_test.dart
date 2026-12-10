import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/resultats/data/datasources/resultats_remote_data_source.dart';
import 'package:school_app_flutter/features/resultats/data/models/periode_scolaire_model.dart';
import 'package:school_app_flutter/features/resultats/data/repositories/resultats_repository_impl.dart';

class MockResultatsRemoteDataSource extends Mock
    implements ResultatsRemoteDataSource {}

class MockConnectivityService extends Mock implements ConnectivityService {}

const _auth = <String, dynamic>{'requiresAuth': true};

void main() {
  late MockResultatsRemoteDataSource mockDataSource;
  late MockConnectivityService mockConnectivity;
  late ResultatsRepositoryImpl repository;

  setUp(() {
    mockDataSource = MockResultatsRemoteDataSource();
    mockConnectivity = MockConnectivityService();
    when(() => mockConnectivity.isOnline()).thenAnswer((_) async => true);
    repository = ResultatsRepositoryImpl(
      remoteDataSource: mockDataSource,
      requiredAuth: _auth,
      connectivity: mockConnectivity,
    );
  });

  group('getPeriodesScolaires', () {
    test(
      'succès : mappe les périodes et transmet l’authentification',
      () async {
        when(() => mockDataSource.getPeriodesScolaires(_auth, 'c')).thenAnswer(
          (_) async => [
            PeriodeScolaireModel.fromJson(const {
              'id': 'per-1',
              'ordre': 1,
              'courant': true,
            }),
          ],
        );

        final result = await repository.getPeriodesScolaires('c');

        result.fold((_) => fail('Right attendu'), (periodes) {
          expect(periodes.single.id, 'per-1');
          expect(periodes.single.courant, isTrue);
        });
      },
    );

    test('DioException portant une Failure -> Left(cette Failure)', () async {
      when(() => mockDataSource.getPeriodesScolaires(any(), any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          error: const UnauthorizedFailure(),
        ),
      );

      final result = await repository.getPeriodesScolaires('c');

      result.fold(
        (f) => expect(f, isA<UnauthorizedFailure>()),
        (_) => fail('Left attendu'),
      );
    });

    test('Exception générique -> ServerFailure', () async {
      when(
        () => mockDataSource.getPeriodesScolaires(any(), any()),
      ).thenThrow(Exception('boom'));

      final result = await repository.getPeriodesScolaires('c');

      result.fold(
        (f) => expect(f, isA<ServerFailure>()),
        (_) => fail('Left attendu'),
      );
    });

    test('hors-ligne : ne tape pas le réseau, NetworkFailure', () async {
      when(() => mockConnectivity.isOnline()).thenAnswer((_) async => false);

      final result = await repository.getPeriodesScolaires('c');

      result.fold(
        (f) => expect(f, isA<NetworkFailure>()),
        (_) => fail('Left attendu'),
      );
      verifyNever(() => mockDataSource.getPeriodesScolaires(any(), any()));
    });
  });
}

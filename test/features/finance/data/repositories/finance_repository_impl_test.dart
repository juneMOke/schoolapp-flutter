import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/finance/data/datasources/finance_remote_data_source.dart';
import 'package:school_app_flutter/features/finance/data/models/fee_tariff_model.dart';
import 'package:school_app_flutter/features/finance/data/repositories/finance_repository_impl.dart';

class MockFinanceRemoteDataSource extends Mock
    implements FinanceRemoteDataSource {}

const tRequiredAuth = <String, dynamic>{'requiresAuth': true};

const tTariffModel = FeeTariffModel(
  id: 'tariff-1',
  label: 'Tuition',
  amount: 150000,
  currency: 'XOF',
  levelId: 'level-1',
);

void main() {
  late MockFinanceRemoteDataSource mockRemoteDataSource;
  late FinanceRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockFinanceRemoteDataSource();
    repository = FinanceRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      requiredAuth: tRequiredAuth,
    );
  });

  group('getFeeTariffsByLevel', () {
    test('returns Right(List<FeeTariff>) when datasource succeeds', () async {
      when(
        () => mockRemoteDataSource.listTariffsByLevel(tRequiredAuth, 'level-1'),
      ).thenAnswer((_) async => const [tTariffModel]);

      final result = await repository.getFeeTariffsByLevel(levelId: 'level-1');

      result.fold(
        (_) => fail('Expected Right but got Left'),
        (tariffs) => expect(tariffs.first.id, 'tariff-1'),
      );
    });
  });
}

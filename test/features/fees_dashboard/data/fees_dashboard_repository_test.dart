import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/fees_dashboard/data/fees_dashboard_api.dart';
import 'package:school_app_flutter/features/fees_dashboard/data/fees_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_filter.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

import '../fixtures/fees_fixtures.dart';

class _MockApi extends Mock implements FeesDashboardApi {}

DioException _dio(Failure failure) => DioException(
  requestOptions: RequestOptions(path: '/api/v1/finance-stats/fees'),
  error: failure,
);

void main() {
  late _MockApi api;
  late FeesDashboardRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(CashReportFormat.pdf);
  });

  setUp(() {
    api = _MockApi();
    repo = FeesDashboardRepositoryImpl(api);
  });

  test('la période part comme sur /till ; un jour n’envoie pas de bornes', () {
    expect(
      FeesDashboardRepositoryImpl.windowParameters(const TillWindow.day()),
      {'period': 'day'},
    );
    expect(
      FeesDashboardRepositoryImpl.windowParameters(
        TillWindow.custom(from: DateTime(2026, 9, 1), to: DateTime(2026, 9, 5)),
      ),
      {'period': 'custom', 'from': '2026-09-01', 'to': '2026-09-05'},
    );
  });

  test('le tableau de bord est lu en entités dans le dépôt', () async {
    when(
      () => api.dashboard(any()),
    ).thenAnswer((_) async => feesDashboardJson());

    final result = await repo.dashboard(const TillWindow.month());

    verify(() => api.dashboard({'period': 'month'})).called(1);
    expect(result.isRight(), isTrue);
    expect(result.getOrElse(() => throw StateError('')).receiptCount, 63);
  });

  test('une réponse illisible devient un échec serveur, pas un zéro', () async {
    when(() => api.dashboard(any())).thenAnswer((_) async => {'context': 1});

    final result = await repo.dashboard(const TillWindow.day());

    result.fold(
      (failure) => expect(failure, isA<ServerFailure>()),
      (_) => fail('un tableau illisible ne doit pas réussir'),
    );
  });

  test('la liste envoie filtres, page et taille ; feeCode répétable', () async {
    when(() => api.payments(any())).thenAnswer((_) async => feesPaymentsJson());

    await repo.payments(
      const TillWindow.week(),
      const FeesPaymentsFilter(
        query: '  kasenda ',
        currency: 'USD',
        classroomId: FeesPaymentsFilter.unassignedClassroom,
        feeCodes: ['TUITION', 'EXAM'],
      ),
      page: 2,
      size: 8,
    );

    verify(
      () => api.payments({
        'period': 'week',
        'q': 'kasenda',
        'currency': 'USD',
        'classroomId': 'UNASSIGNED',
        'feeCode': ['TUITION', 'EXAM'],
        'page': 2,
        'size': 8,
      }),
    ).called(1);
  });

  test('un 403 de la liste remonte tel quel', () async {
    when(
      () => api.payments(any()),
    ).thenThrow(_dio(const UnauthorizedFailure('403')));

    final result = await repo.payments(
      const TillWindow.day(),
      FeesPaymentsFilter.none,
      page: 0,
      size: 8,
    );

    result.fold(
      (failure) => expect(failure, isA<UnauthorizedFailure>()),
      (_) => fail('le 403 doit remonter'),
    );
  });

  test('l’export porte exactement les filtres de la liste', () async {
    final file = CashReportFile(
      bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
      fileName: 'frais-percus.pdf',
      format: CashReportFormat.pdf,
    );
    when(() => api.export(any(), any())).thenAnswer((_) async => file);

    final result = await repo.export(
      const TillWindow.day(),
      const FeesPaymentsFilter(currency: 'CDF', feeCodes: ['TUITION']),
      CashReportFormat.pdf,
    );

    verify(
      () => api.export({
        'period': 'day',
        'currency': 'CDF',
        'feeCode': ['TUITION'],
      }, CashReportFormat.pdf),
    ).called(1);
    expect(result, Right<Failure, CashReportFile>(file));
  });
}

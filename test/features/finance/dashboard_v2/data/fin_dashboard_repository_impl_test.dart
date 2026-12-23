import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/fin_dashboard_api.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/fin_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/fin_dashboard_export_api.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/fin_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';

class _MockApi extends Mock implements FinDashboardApi {}

class _MockExport extends Mock implements FinDashboardExportApi {}

class _MockConnectivity extends Mock implements ConnectivityService {}

/// Une mémoire de photo en clair, sans SQLCipher.
class _MemoryCache implements FinDashboardCacheDao {
  final rows = <String, FinDashCachedPayload>{};

  @override
  Future<FinDashCachedPayload?> read({
    required String schoolId,
    required String academicYearId,
    required FinDashCacheKind kind,
  }) async => rows['$schoolId|$academicYearId|${kind.column}'];

  @override
  Future<void> write({
    required String schoolId,
    required String academicYearId,
    required FinDashCacheKind kind,
    required Map<String, dynamic> query,
    required Map<String, dynamic> payload,
    required DateTime fetchedAt,
  }) async {
    rows['$schoolId|$academicYearId|${kind.column}'] = (
      query: query,
      payload: payload,
      fetchedAt: fetchedAt,
    );
  }
}

Map<String, dynamic> _fixture(String name) =>
    jsonDecode(
          File('test/fixtures/finance/dashboard_v2/$name').readAsStringSync(),
        )
        as Map<String, dynamic>;

void main() {
  late _MockApi api;
  late _MockConnectivity connectivity;
  late _MemoryCache cache;
  late FinDashboardRepositoryImpl repository;
  final now = DateTime(2026, 9, 5, 12);

  setUp(() {
    api = _MockApi();
    connectivity = _MockConnectivity();
    cache = _MemoryCache();
    final user = CurrentUserContext()..set('u1', schoolId: 'school-1');
    repository = FinDashboardRepositoryImpl(
      api: api,
      exportApi: _MockExport(),
      cache: cache,
      currentUser: user,
      connectivity: connectivity,
      extras: const {},
      now: () => now,
    );
    when(() => connectivity.isOnline()).thenAnswer((_) async => true);
  });

  group('dashboard', () {
    test('lit la réponse du contrat et range la photo', () async {
      when(
        () => api.dashboard(any(), any()),
      ).thenAnswer((_) async => _fixture('fin_dashboard_response.json'));

      final result = await repository.dashboard('y1', FinDashWindow.schoolYear);

      final d = result.fold((f) => fail('$f'), (d) => d);
      expect(d.till('USD').amount.amountInCents, 3158800);
      expect(d.fromCache, isFalse);
      expect(d.journalCount, isNotNull);
      expect(cache.rows.keys, ['school-1|y1|dashboard']);
      final sent =
          verify(() => api.dashboard(any(), captureAny())).captured.single
              as Map<String, dynamic>;
      expect(sent['period'], 'schoolYear');
    });

    test('hors ligne, sert la photo de la même question, datée', () async {
      when(
        () => api.dashboard(any(), any()),
      ).thenAnswer((_) async => _fixture('fin_dashboard_response.json'));
      await repository.dashboard('y1', FinDashWindow.schoolYear);
      when(() => connectivity.isOnline()).thenAnswer((_) async => false);

      final result = await repository.dashboard('y1', FinDashWindow.schoolYear);

      final d = result.fold((f) => fail('$f'), (d) => d);
      expect(d.fromCache, isTrue);
    });

    test('hors ligne, une autre période ne sert pas la photo', () async {
      when(
        () => api.dashboard(any(), any()),
      ).thenAnswer((_) async => _fixture('fin_dashboard_response.json'));
      await repository.dashboard('y1', FinDashWindow.schoolYear);
      when(() => connectivity.isOnline()).thenAnswer((_) async => false);

      final result = await repository.dashboard(
        'y1',
        const FinDashWindow.of(FinDashPeriod.today),
      );

      expect(result.fold((f) => f, (_) => null), isA<NetworkFailure>());
    });

    test('une erreur de transport sans réponse devient hors ligne', () async {
      when(() => api.dashboard(any(), any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionError,
        ),
      );

      final result = await repository.dashboard('y1', FinDashWindow.schoolYear);

      expect(result.fold((f) => f, (_) => null), isA<NetworkFailure>());
    });

    test('un 403 reste un refus, jamais la photo', () async {
      when(() => api.dashboard(any(), any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          response: Response(requestOptions: RequestOptions(), statusCode: 403),
          type: DioExceptionType.badResponse,
          // L'intercepteur range le refus dans l'erreur Dio.
          error: const UnauthorizedFailure(),
        ),
      );

      final result = await repository.dashboard('y1', FinDashWindow.schoolYear);

      expect(result.fold((f) => f, (_) => null), isA<UnauthorizedFailure>());
    });

    test('un corps illisible est une panne du serveur', () async {
      when(
        () => api.dashboard(any(), any()),
      ).thenAnswer((_) async => <String, dynamic>{'tills': 'oops'});

      final result = await repository.dashboard('y1', FinDashWindow.schoolYear);

      expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
      expect(cache.rows, isEmpty);
    });
  });

  group('journal', () {
    test('envoie filtres, page et taille, lit les compteurs', () async {
      when(
        () => api.payments(any(), any()),
      ).thenAnswer((_) async => _fixture('fin_journal_page_response.json'));

      final result = await repository.journal(
        'y1',
        FinDashWindow.schoolYear,
        const FinJournalFilter(
          status: FinJournalStatus.valid,
          currency: 'CDF',
          query: 'kabila',
        ),
        page: 2,
        size: 10,
      );

      final page = result.fold((f) => fail('$f'), (p) => p);
      expect(page.countOf(FinJournalStatus.noReason), 2);
      expect(page.lines, isNotEmpty);
      final sent =
          verify(() => api.payments(any(), captureAny())).captured.single
              as Map<String, dynamic>;
      expect(sent['status'], 'VALID');
      expect(sent['currency'], 'CDF');
      expect(sent['q'], 'kabila');
      expect(sent['page'], 2);
      expect(sent['size'], 10);
    });
  });
}

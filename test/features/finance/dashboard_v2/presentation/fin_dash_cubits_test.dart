import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/models/fin_dashboard_model.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/models/fin_journal_models.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dashboard.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/repositories/fin_dashboard_repository.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_dashboard_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_journal_cubit.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

Map<String, dynamic> _fixture(String name) =>
    jsonDecode(
          File('test/fixtures/finance/dashboard_v2/$name').readAsStringSync(),
        )
        as Map<String, dynamic>;

final FinDashboard _dashboard = FinDashboardModel.fromJson(
  _fixture('fin_dashboard_response.json'),
).toEntity();
final FinJournalPage _page = FinJournalPageModel.fromJson(
  _fixture('fin_journal_page_response.json'),
).toEntity();

class _FakeRepository implements FinDashboardRepository {
  final dashboards = <Completer<Either<Failure, FinDashboard>>>[];
  final journals = <(int, Completer<Either<Failure, FinJournalPage>>)>[];

  @override
  Future<Either<Failure, FinDashboard>> dashboard(
    String academicYearId,
    FinDashWindow window,
  ) {
    final c = Completer<Either<Failure, FinDashboard>>();
    dashboards.add(c);
    return c.future;
  }

  @override
  Future<Either<Failure, FinJournalPage>> journal(
    String academicYearId,
    FinDashWindow window,
    FinJournalFilter filter, {
    required int page,
    required int size,
  }) {
    final c = Completer<Either<Failure, FinJournalPage>>();
    journals.add((page, c));
    return c.future;
  }

  @override
  Future<Either<Failure, CashReportFile>> export(
    FinDashWindow window,
    FinJournalFilter filter,
    CashReportFormat format,
  ) => throw UnimplementedError();
}

void main() {
  late _FakeRepository repo;

  setUp(() => repo = _FakeRepository());

  group('FinDashboardCubit', () {
    test('une réponse périmée ne remplace pas la plus récente', () async {
      final cubit = FinDashboardCubit(repo);
      final first = cubit.load('y1', FinDashWindow.schoolYear);
      final second = cubit.load(
        'y1',
        const FinDashWindow.of(FinDashPeriod.today),
      );
      repo.dashboards[1].complete(Right(_dashboard));
      await second;
      repo.dashboards[0].complete(const Left(ServerFailure('vieux')));
      await first;
      expect(cubit.state.dashboard, _dashboard);
      expect(cubit.state.failure, isNull);
      expect(cubit.state.window?.period, FinDashPeriod.today);
      await cubit.close();
    });

    test('un échec garde les chiffres de la même période', () async {
      final cubit = FinDashboardCubit(repo);
      final a = cubit.load('y1', FinDashWindow.schoolYear);
      repo.dashboards.last.complete(Right(_dashboard));
      await a;
      final b = cubit.load('y1', FinDashWindow.schoolYear);
      expect(cubit.state.loading, isTrue);
      expect(cubit.state.dashboard, _dashboard);
      repo.dashboards.last.complete(const Left(NetworkFailure('x')));
      await b;
      expect(cubit.state.dashboard, _dashboard);
      expect(cubit.state.failure, isA<NetworkFailure>());
      await cubit.close();
    });

    test(
      'une autre année ne garde jamais les chiffres de la première',
      () async {
        final cubit = FinDashboardCubit(repo);
        final a = cubit.load('y1', FinDashWindow.schoolYear);
        repo.dashboards.last.complete(Right(_dashboard));
        await a;
        final b = cubit.load('y2', FinDashWindow.schoolYear);
        expect(cubit.state.dashboard, isNull);
        repo.dashboards.last.complete(const Left(NetworkFailure('x')));
        await b;
        expect(cubit.state.dashboard, isNull);
        await cubit.close();
      },
    );

    test('une autre période ne montre pas les chiffres précédents', () async {
      final cubit = FinDashboardCubit(repo);
      final a = cubit.load('y1', FinDashWindow.schoolYear);
      repo.dashboards.last.complete(Right(_dashboard));
      await a;
      unawaited(cubit.load('y1', const FinDashWindow.of(FinDashPeriod.week)));
      expect(cubit.state.dashboard, isNull);
      expect(cubit.state.loading, isTrue);
      await cubit.close();
    });
  });

  group('FinJournalCubit', () {
    const query = FinJournalQuery(
      academicYearId: 'y1',
      window: FinDashWindow.schoolYear,
      filter: FinJournalFilter.none,
      pageIndex: 0,
    );

    test('une question déjà servie n est pas relue sans force', () async {
      final cubit = FinJournalCubit(repo);
      final a = cubit.load(query);
      repo.journals.last.$2.complete(Right(_page));
      await a;
      await cubit.load(query);
      expect(repo.journals, hasLength(1));
      final b = cubit.load(query, force: true);
      expect(repo.journals, hasLength(2));
      repo.journals.last.$2.complete(Right(_page));
      await b;
      await cubit.close();
    });

    test('un échec remplace la liste', () async {
      final cubit = FinJournalCubit(repo);
      final a = cubit.load(query);
      repo.journals.last.$2.complete(Right(_page));
      await a;
      final b = cubit.load(query, force: true);
      repo.journals.last.$2.complete(const Left(UnauthorizedFailure('403')));
      await b;
      expect(cubit.state.page, isNull);
      expect(cubit.state.failure, isA<UnauthorizedFailure>());
      await cubit.close();
    });

    test('une page au-delà de la dernière relit la dernière', () async {
      final cubit = FinJournalCubit(repo);
      final far = FinJournalQuery(
        academicYearId: 'y1',
        window: FinDashWindow.schoolYear,
        filter: FinJournalFilter.none,
        pageIndex: _page.totalPages + 5,
      );
      final a = cubit.load(far);
      repo.journals.last.$2.complete(Right(_page));
      await pumpEventQueue();
      expect(repo.journals.last.$1, _page.totalPages - 1);
      repo.journals.last.$2.complete(Right(_page));
      await a;
      expect(cubit.state.query?.pageIndex, _page.totalPages - 1);
      await cubit.close();
    });
  });
}

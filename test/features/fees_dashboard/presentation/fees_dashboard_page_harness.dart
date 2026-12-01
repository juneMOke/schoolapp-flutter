import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/domain/usecases/offline/get_offline_classrooms_usecase.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_filter.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/repositories/fees_dashboard_repository.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_dashboard_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_payments_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/pages/fees_dashboard_page.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_fee_natures_for_year_use_case.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/exchange_rates_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/fee_section_titles_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_catalog_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../test_helpers/tickets_to_print_stub.dart';
import '../fixtures/fees_fixtures.dart';

class MockFeesRepository extends Mock implements FeesDashboardRepository {}

class _MockNatures extends Mock implements GetFeeNaturesForYearUseCase {}

class _MockClassrooms extends Mock implements GetOfflineClassroomsUseCase {}

class _MockRates extends MockCubit<ExchangeRatesState>
    implements ExchangeRatesCubit {}

class _MockSync extends MockCubit<SyncStatusState> implements SyncStatusCubit {}

class _MockYear
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class _StubTitles extends Cubit<FeeSectionTitlesState>
    implements FeeSectionTitlesCubit {
  _StubTitles()
    : super(
        const FeeSectionTitlesState(
          titles: {'TUITION': 'Frais de scolarité', 'SUPPLIES': 'Fournitures'},
        ),
      );

  @override
  Future<void> load() async {}
}

const feesPath = '/finances/tableau-de-bord';

/// La vraie page, sur un dépôt simulé, sous un vrai routeur : l'adresse est
/// lue et écrite comme dans l'app.
class FeesDashboardHarness {
  final repository = MockFeesRepository();
  final natures = _MockNatures();
  final classrooms = _MockClassrooms();
  final rates = _MockRates();
  final sync = _MockSync();
  final year = _MockYear();
  GoRouter? router;

  static void registerFallbacks() {
    registerFallbackValue(const TillWindow.day());
    registerFallbackValue(FeesPaymentsFilter.none);
  }

  void setUp() {
    stubEmptyTicketsToPrint();
    final getIt = GetIt.instance;
    getIt.registerFactory<FeesDashboardCubit>(
      () => FeesDashboardCubit(repository),
    );
    getIt.registerFactory<FeesPaymentsCubit>(
      () => FeesPaymentsCubit(repository, pageSize: 8),
    );
    getIt.registerFactory<ExchangeRatesCubit>(() => rates);
    getIt.registerFactory<RecoveryCatalogCubit>(
      () =>
          RecoveryCatalogCubit(getNatures: natures, getClassrooms: classrooms),
    );
    getIt.registerFactory<FeeSectionTitlesCubit>(_StubTitles.new);

    const ratesState = ExchangeRatesState(loaded: true);
    when(() => rates.load()).thenAnswer((_) async {});
    whenListen(
      rates,
      const Stream<ExchangeRatesState>.empty(),
      initialState: ratesState,
    );
    whenListen(
      sync,
      const Stream<SyncStatusState>.empty(),
      initialState: const SyncStatusState(status: SyncStatus.synced),
    );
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
          schoolLevelGroups: [],
        ),
      ),
    );
    when(
      () => natures(academicYearId: any(named: 'academicYearId')),
    ).thenAnswer(
      (_) async => const Right([
        (feeCode: 'TUITION', currencies: ['USD', 'CDF']),
        (feeCode: 'SUPPLIES', currencies: ['USD']),
      ]),
    );
    when(
      () => classrooms(academicYearId: any(named: 'academicYearId')),
    ).thenAnswer(
      (_) async => const Right([
        OfflineClassroom(id: 'c-8', academicYearId: 'ay-1', name: '8ème EB'),
      ]),
    );
    when(
      () => repository.dashboard(any()),
    ).thenAnswer((_) async => Right(feesDashboardFixture()));
    when(
      () => repository.payments(
        any(),
        any(),
        page: any(named: 'page'),
        size: any(named: 'size'),
      ),
    ).thenAnswer((_) async => Right(feesPaymentsFixture()));
  }

  Future<void> tearDown() async {
    unstubTicketsToPrint();
    router?.dispose();
    await GetIt.instance.reset();
  }

  Map<String, String> get address =>
      router!.routerDelegate.currentConfiguration.uri.queryParameters;

  Future<void> pump(
    WidgetTester tester, {
    String query = '',
    Size size = const Size(1280, 2400),
    double textScale = 1.0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    if (textScale != 1.0) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    router = GoRouter(
      initialLocation: query.isEmpty ? feesPath : '$feesPath?$query',
      routes: [
        GoRoute(
          path: feesPath,
          builder: (_, _) => MultiBlocProvider(
            providers: [
              BlocProvider<AcademicYearContextBloc>.value(value: year),
              BlocProvider<SyncStatusCubit>.value(value: sync),
            ],
            child: const Scaffold(body: FeesDashboardPage()),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
  }
}

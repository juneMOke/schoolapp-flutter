import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/domain/repositories/academic_year_context_repository.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/domain/entities/authenticated_user.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/boutique/data/dash/shop_dash_wire.dart';
import 'package:school_app_flutter/features/boutique/data/dash/shop_journal_wire.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_anomaly.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/dashboard/provisional_sales.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_history_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_stock_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/boutique_stock_use_cases.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/get_boutique_provisional_sales_use_case.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_dashboard_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_journal_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/pages/shop_dash_scope.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../stock_page/stock_demo.dart' show demoYear;
import 'shop_dash_demo.dart';

/// Le serveur, en mémoire : ses réponses passent par la vraie lecture.
class FakeShopRepository implements ShopDashboardRepository {
  bool empty = false;
  bool fromCache = false;
  Failure? failure;
  Failure? cancelFailure;
  Wire sheetWire = saleWire();

  final periods = <ShopPeriod>[];
  final questions = <(ShopDashWindow, ShopJournalFilter, int)>[];
  final cancels = <(String, SaleCancelReason, String?)>[];
  final exports = <bool>[];

  static Wire _json(Wire w) => jsonDecode(jsonEncode(w)) as Wire;

  @override
  Future<Either<Failure, ShopDashboard>> dashboard(
    String academicYearId,
    ShopPeriod period,
  ) async {
    periods.add(period);
    if (failure != null) return Left(failure!);
    final d = ShopDashboardWire.parse(
      _json(dashboardWire(empty: empty, period: period.wire)),
    );
    return Right(fromCache ? d.cached() : d);
  }

  @override
  Future<Either<Failure, ShopJournalPage>> journal(
    String academicYearId,
    ShopDashWindow window,
    ShopJournalFilter filter, {
    required int page,
    required int size,
  }) async {
    questions.add((window, filter, page));
    if (failure != null) return Left(failure!);
    final byStudent = filter.view == ShopJournalView.student;
    final p = ShopJournalWire.page(
      _json(journalWire(empty: empty, byStudent: byStudent)),
      filter.view,
    );
    return Right(fromCache ? p.cached() : p);
  }

  @override
  Future<Either<Failure, List<ShopAnomaly>>> anomalies(
    String academicYearId,
    ShopPeriod period,
  ) async => Right([
    ShopAnomaly(
      id: 'a1',
      source: 'SALE',
      type: 'PRICE_DIVERGENCE',
      detectedAt: DateTime.utc(2026, 9, 5, 9, 12),
      saleId: saleId,
      appliedInCents: 1400,
      expectedInCents: 1500,
      currency: 'USD',
      detail: 'Polo Lacoste',
    ),
    ShopAnomaly(
      id: 'a2',
      source: 'COUNT',
      type: 'COUNT_DIFFERS_FROM_SERVER',
      detectedAt: DateTime.utc(2026, 9, 4, 9, 12),
      saleId: null,
      appliedInCents: null,
      expectedInCents: null,
      currency: 'USD',
      detail: null,
    ),
  ]);

  @override
  Future<Either<Failure, ShopExportFile>> export(
    String academicYearId,
    ShopDashWindow window,
    ShopJournalFilter filter, {
    required bool excel,
  }) async {
    exports.add(excel);
    return Right((bytes: Uint8List(0), fileName: 'ventes.pdf'));
  }

  @override
  Future<Either<Failure, ShopSaleSheet>> sale(String saleId) async =>
      Right(ShopJournalWire.sheet(_json(sheetWire)));

  @override
  Future<Either<Failure, SaleCancellation>> cancel(
    String saleId,
    SaleCancelReason reason,
    String? note,
  ) async {
    cancels.add((saleId, reason, note));
    if (cancelFailure != null) return Left(cancelFailure!);
    return Right(ShopJournalWire.cancellation(_json(cancellationWire())));
  }
}

class _Years implements AcademicYearContextRepository {
  @override
  Future<Either<Failure, AcademicYearContext>> loadCurrentContext() async =>
      Right(demoYear);

  @override
  Future<Either<Failure, AcademicYearContext?>> loadPreviousContext() async =>
      const Right(null);

  @override
  Future<void> markSchoolLevelSplit(String schoolLevelId) async {}
}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Network extends MockCubit<bool> implements NetworkStatusCubit {
  @override
  Future<void> start() async {}
}

class MockHistory extends Mock implements BoutiqueHistoryRepository {}

class MockStock extends Mock implements BoutiqueStockRepository {}

const cashierPerms = [
  Perm.boutiqueCatalogRead,
  Perm.boutiqueSaleRead,
  Perm.boutiqueSaleWrite,
  Perm.boutiqueStockWrite,
  Perm.editiqueWrite,
];
const directionPerms = [...cashierPerms, Perm.boutiqueSaleCancel];

/// La page entière. L'année n'est pas préchargée : c'est la page qui la
/// demande.
class ShopDashHarness {
  final repo = FakeShopRepository();
  final history = MockHistory();
  final stock = MockStock();
  final _years = _Years();

  // Paresseux : né dans `setUp`, il vivrait hors de l'horloge du test.
  late final year = AcademicYearContextBloc(repository: _years);

  ShopDashHarness() {
    registerFallbackValue(
      DashboardWindow(from: DateTime(2026), to: DateTime(2026)),
    );
    unsent(ProvisionalSales.none);
    when(
      () => stock.deliver(
        saleId: any(named: 'saleId'),
        quantities: any(named: 'quantities'),
        authorName: any(named: 'authorName'),
        served: any(named: 'served'),
      ),
    ).thenAnswer((_) async {
      repo.sheetWire = saleWire(remaining: 0);
      return const Right({'L1': 1});
    });
    final g = GetIt.instance;
    g.registerSingleton<ShopDashboardRepository>(repo);
    g.registerFactory(() => DeliverSaleItemsUseCase(stock));
    g.registerFactory(
      () =>
          ShopDashboardCubit(repo, GetBoutiqueProvisionalSalesUseCase(history)),
    );
    g.registerFactory(() => ShopJournalCubit(repo));
  }

  void unsent(ProvisionalSales sales) => when(
    () => history.provisionalSales(
      academicYearId: any(named: 'academicYearId'),
      window: any(named: 'window'),
    ),
  ).thenAnswer((_) async => Right(sales));

  Future<void> pump(
    WidgetTester tester, {
    Size window = const Size(1280, 800),
    double textScale = 1,
    bool motion = false,
    double keyboard = 0,
    List<Perm> perms = directionPerms,
    bool online = true,
  }) async {
    await tester.binding.setSurfaceSize(window);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final auth = _Auth();
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: AuthState(
        status: AuthStatus.authenticated,
        user: const AuthenticatedUser(
          email: 'a@b.cd',
          firstName: 'Junior',
          lastName: 'MOKE',
          role: 'DIRECTOR',
          schoolId: 'E1',
        ),
        permissions: [for (final p in perms) p.wire],
      ),
    );
    final g = GetIt.instance;
    if (g.isRegistered<NetworkStatusCubit>()) {
      await g.unregister<NetworkStatusCubit>();
    }
    g.registerFactory<NetworkStatusCubit>(() {
      final network = _Network();
      whenListen(network, const Stream<bool>.empty(), initialState: online);
      return network;
    });
    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: auth,
        child: BlocProvider<AcademicYearContextBloc>.value(
          value: year,
          child: MaterialApp(
            key: UniqueKey(),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fr'),
            builder: (context, child) => MediaQuery(
              data: MediaQueryData(
                size: window,
                disableAnimations: !motion,
                textScaler: TextScaler.linear(textScale),
                viewInsets: EdgeInsets.only(bottom: keyboard),
              ),
              child: child!,
            ),
            home: const Scaffold(body: ShopDashScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> dispose() async {
    await GetIt.instance.reset();
    await year.close();
  }
}

/// Amène [finder] à l'écran, puis appuie.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

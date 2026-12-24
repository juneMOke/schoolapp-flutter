import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/domain/repositories/academic_year_context_repository.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/domain/entities/authenticated_user.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_stock_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_write.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/boutique_stock_page_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/catalog_carry_over.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/price_change.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_movement.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/boutique_stock_use_cases.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_editor_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_editor_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_sheet_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/carry_over_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_movements_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/pages/boutique_stock_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'stock_demo.dart';

/// Le serveur et la base, en mémoire.
class FakeStockRepository
    implements BoutiqueStockPageRepository, BoutiqueStockRepository {
  StockShelf shelfValue = demoShelf;
  Failure? shelfFailure;
  Failure? movementsFailure;
  Failure? saveFailure;
  Failure? pricesFailure;
  List<StockMovement> moves = demoMovements;
  CatalogCarryOver carried = const CatalogCarryOver(copied: 8);

  final gestures = <StockGestureDraft>[];
  final authors = <String?>[];
  final writes = <(ArticleWrite, bool)>[];
  final priced = <List<PriceChange>>[];
  final retired = <String>[];
  final carries = <(String, String)>[];

  @override
  Future<Either<Failure, StockShelf>> shelf(String academicYearId) async =>
      shelfFailure == null ? Right(shelfValue) : Left(shelfFailure!);

  @override
  Future<Either<Failure, String>> saveArticle(
    ArticleWrite article, {
    bool verifyFirst = false,
  }) async {
    writes.add((article, verifyFirst));
    final failure = saveFailure;
    return failure == null ? Right(article.id ?? 'new') : Left(failure);
  }

  @override
  Future<Either<Failure, Unit>> retire({
    required String academicYearId,
    required String articleId,
  }) async {
    retired.add(articleId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> savePrices({
    required String academicYearId,
    required List<PriceChange> changes,
  }) async {
    priced.add(changes);
    final failure = pricesFailure;
    return failure == null ? const Right(unit) : Left(failure);
  }

  @override
  Future<Either<Failure, CatalogCarryOver>> carryOver({
    required String fromAcademicYearId,
    required String toAcademicYearId,
  }) async {
    carries.add((fromAcademicYearId, toAcademicYearId));
    shelfValue = demoShelf;
    return Right(carried);
  }

  @override
  Future<Either<Failure, ArticleSheet>> sheet(String articleId) async => Right(
    ArticleSheet(
      received: {
        for (final l in demoStock.levels.entries)
          if (l.key.$1 == 'prod-$articleId') l.key.$2: l.value.onHand + 8,
      },
      soldUnits: 60,
      saleCount: 27,
    ),
  );

  @override
  Future<Either<Failure, StockMovementPage>> movements({
    required String academicYearId,
    required int page,
  }) async => movementsFailure != null
      ? Left(movementsFailure!)
      : Right(StockMovementPage(total: moves.length, page: page, items: moves));

  @override
  Future<List<String>> suppliers() async => const [
    'Atelier Couture Gombe',
    'Librairie Papyrus',
    'Sport Plus Kinshasa',
  ];

  @override
  Future<Either<Failure, PrintableDocument>> catalogPdf(
    String academicYearId,
  ) async => const Left(ServerFailure('indisponible'));

  @override
  Future<Either<Failure, BoutiqueStock>> levels() async =>
      Right(shelfValue.stock);

  @override
  Future<Either<Failure, Unit>> recordGesture(
    StockGestureDraft draft, {
    String? authorName,
  }) async {
    gestures.add(draft);
    authors.add(authorName);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Map<String, int>>> deliver({
    required String saleId,
    required Map<String, int> quantities,
    String? authorName,
    bool served = false,
  }) => throw UnimplementedError();
}

class _Years implements AcademicYearContextRepository {
  @override
  Future<Either<Failure, AcademicYearContext>> loadCurrentContext() async =>
      Right(demoYear);

  @override
  Future<Either<Failure, AcademicYearContext?>> loadPreviousContext() async =>
      Right(
        AcademicYearContext(
          academicYear: demoPreviousYear,
          schoolLevelGroups: const [],
        ),
      );

  @override
  Future<void> markSchoolLevelSplit(String schoolLevelId) async {}
}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Network extends MockCubit<bool> implements NetworkStatusCubit {
  @override
  Future<void> start() async {}
}

const cashierPerms = [
  Perm.boutiqueCatalogRead,
  Perm.boutiqueSaleRead,
  Perm.boutiqueSaleWrite,
  Perm.boutiqueStockWrite,
];
const directionPerms = [
  ...cashierPerms,
  Perm.boutiqueCatalogWrite,
  Perm.boutiqueStockAdjust,
];

/// La page entière sur un dépôt en mémoire. L'année n'est pas préchargée :
/// c'est la page qui la demande.
class StockPageHarness {
  final repo = FakeStockRepository();
  final _years = _Years();
  late final year = AcademicYearContextBloc(repository: _years);

  StockPageHarness() {
    final g = GetIt.instance;
    g.registerSingleton<BoutiqueStockPageRepository>(repo);
    g.registerFactory(() => BoutiqueStockCubit(repo));
    g.registerFactory(() => PriceGridCubit(repo));
    g.registerFactory(() => StockMovementsCubit(repo));
    g.registerFactory(() => ArticleSheetCubit(repo));
    g.registerFactory(() => CarryOverCubit(repo, _years));
    g.registerFactoryParam<StockGestureCubit, StockGestureRequest, void>(
      (r, _) => StockGestureCubit(r, repo, RecordStockGestureUseCase(repo)),
    );
    g.registerFactoryParam<ArticleEditorCubit, ArticleEditorRequest, void>(
      (r, _) => ArticleEditorCubit(r, repo),
    );
  }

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
            home: const Scaffold(
              body: TightTextTheme(child: BoutiqueStockPage()),
            ),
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

/// Ouvre un onglet du bandeau.
Future<void> openTab(WidgetTester tester, String label) async {
  final tab = find.text(label).last;
  await tester.ensureVisible(tab);
  await tester.tap(tab);
  await tester.pumpAndSettle();
}

Future<void> tapText(
  WidgetTester tester,
  String label, {
  bool last = false,
}) async {
  final target = last ? find.text(label).last : find.text(label).first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Appuie sur Entrée dans la case qui a le focus.
Future<void> pressEnter(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
}

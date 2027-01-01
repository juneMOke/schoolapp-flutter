import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/auth/permission_policy.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_catalog_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_local_models.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_stock_dao.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/boutique_stock_page_api.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/boutique_stock_page_wire.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/local_stock_gesture_dao.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/stock_supplier_store.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_write.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/boutique_stock_page_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/catalog_carry_over.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/price_change.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_movement.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';

class BoutiqueStockPageRepositoryImpl implements BoutiqueStockPageRepository {
  static const _priceChanged = 'PRICE_CHANGED';

  final BoutiqueCatalogDao _catalog;
  final BoutiqueStockDao _stock;
  final LocalStockGestureDao _gestures;
  final BoutiqueStockPageApi _api;
  final StockSupplierStore _supplierStore;
  final CurrentUserContext _currentUser;
  final List<String>? Function() _permissions;

  const BoutiqueStockPageRepositoryImpl({
    required BoutiqueCatalogDao catalog,
    required BoutiqueStockDao stock,
    required LocalStockGestureDao gestures,
    required BoutiqueStockPageApi api,
    required StockSupplierStore supplierStore,
    required CurrentUserContext currentUser,
    required List<String>? Function() permissions,
  }) : _catalog = catalog,
       _stock = stock,
       _gestures = gestures,
       _api = api,
       _supplierStore = supplierStore,
       _currentUser = currentUser,
       _permissions = permissions;

  String get _school => _currentUser.schoolId ?? '';

  @override
  Future<Either<Failure, StockShelf>> shelf(String academicYearId) async {
    // Sans le droit, le serveur ne sert pas le catalogue : un « catalogue
    // vide » mentirait.
    if (!canAccess(
      requires: const [Perm.boutiqueCatalogRead],
      permissions: _permissions(),
    )) {
      return const Left(UnauthorizedFailure());
    }
    try {
      final rows = await _catalog.articlesOfYear(
        schoolId: _school,
        academicYearId: academicYearId,
      );
      return Right(
        StockShelf(
          articles: [for (final row in rows) row.toEntity()],
          stock: BoutiqueStock(await _stock.levels(_school)),
          gestures: await _gestures.unsettled(_school),
        ),
      );
    } catch (e) {
      return Left(StorageFailure('Catalogue boutique illisible : $e'));
    }
  }

  @override
  Future<Either<Failure, String>> saveArticle(
    ArticleWrite article, {
    bool verifyFirst = false,
  }) => guardOnline(() async {
    // Retrouvé, il reçoit la saisie d'aujourd'hui : elle a pu changer depuis
    // l'envoi resté sans réponse.
    final existing = verifyFirst && article.id == null
        ? await _createdMeanwhile(article)
        : null;
    final saved = await _api.save(
      existing == null ? article : article.withId(existing),
    );
    await _keep([saved]);
    return saved.id;
  });

  /// L'article que notre envoi sans réponse aurait créé : inconnu de ce poste,
  /// même libellé, même famille.
  Future<String?> _createdMeanwhile(ArticleWrite article) async {
    final known = {
      for (final row in await _catalog.articlesOfYear(
        schoolId: _school,
        academicYearId: article.academicYearId,
      ))
        row.id,
    };
    final served = await _api.articles(article.academicYearId);
    final label = article.label.trim().toLowerCase();
    for (final row in served) {
      if (!known.contains(row.id) &&
          row.family == article.family.wire &&
          row.label.trim().toLowerCase() == label) {
        await _keep([row]);
        return row.id;
      }
    }
    return null;
  }

  @override
  Future<Either<Failure, Unit>> retire({
    required String academicYearId,
    required String articleId,
  }) => guardOnline(() async {
    await _api.retire(articleId);
    // La route ne rend rien. Relire l'année pourrait échouer et faire passer un
    // retrait réussi pour un échec : la ligne locale suit, le tirage confirme.
    await _keepRetired(academicYearId, articleId);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> savePrices({
    required String academicYearId,
    required List<PriceChange> changes,
  }) => guardOnline(() async {
    try {
      await _keep(await _api.changePrices(academicYearId, changes));
      return unit;
    } on DioException catch (e) {
      // L'intercepteur réduit tout 409 à un conflit muet ; les cases dépassées
      // sont dans le corps.
      if (ApiErrorParser.detailCodeOf(e.response) != _priceChanged) rethrow;
      // L'écran montrera les prix du serveur, même si l'on quitte ici.
      final fresh = await guardOnline(() => _api.articles(academicYearId));
      await fresh.fold((_) async {}, _keep);
      throw e.copyWith(
        error: PricesChangedFailure(
          BoutiqueStockPageWire.staleCells(
            ApiErrorParser.detailsOf(e.response),
          ),
        ),
      );
    }
  });

  @override
  Future<Either<Failure, CatalogCarryOver>> carryOver({
    required String fromAcademicYearId,
    required String toAcademicYearId,
  }) => guardOnline(() async {
    final json = await _api.carryOver(fromAcademicYearId, toAcademicYearId);
    await _keep(BoutiqueStockPageWire.articles(json['copied']));
    return BoutiqueStockPageWire.carryOver(json);
  });

  @override
  Future<Either<Failure, ArticleSheet>> sheet(String articleId) =>
      guardOnline(() => _api.sheet(articleId));

  @override
  Future<Either<Failure, StockMovementPage>> movements({
    required String academicYearId,
    required int page,
  }) => guardOnline(() => _api.movements(academicYearId, page));

  @override
  Future<List<String>> suppliers() async {
    var known = await _supplierStore.read();
    final served = await guardOnline(_api.suppliers);
    await served.fold((_) async {}, (names) async {
      known = names;
      await _supplierStore.write(names);
    });
    // Un fournisseur saisi hors ligne se propose avant que le serveur ne le
    // connaisse.
    List<String> typed;
    try {
      typed = await _gestures.suppliers(_school);
    } catch (_) {
      typed = const [];
    }
    final seen = <String>{};
    return [
      for (final name in [...typed, ...known])
        if (seen.add(name.trim().toLowerCase())) name.trim(),
    ];
  }

  @override
  Future<Either<Failure, PrintableDocument>> catalogPdf(
    String academicYearId,
  ) => guardOnline(() => _api.catalogPdf(academicYearId));

  Future<void> _keepRetired(String academicYearId, String articleId) async {
    try {
      final rows = await _catalog.articlesOfYear(
        schoolId: _school,
        academicYearId: academicYearId,
      );
      await _keep([
        for (final row in rows)
          if (row.id == articleId) row.retired(),
      ]);
    } catch (_) {
      // Même raison que [_keep].
    }
  }

  /// Le catalogue local suit aussitôt. Sans année à purger : on ne remplace
  /// que les articles rendus.
  Future<void> _keep(List<BoutiqueArticleLocalModel> articles) async {
    if (articles.isEmpty) return;
    try {
      await _catalog.replaceArticlesForYears(
        articles,
        schoolId: _school,
        academicYearIds: const [],
      );
    } catch (_) {
      // Le serveur a enregistré : le prochain tirage rattrapera la base.
    }
  }
}

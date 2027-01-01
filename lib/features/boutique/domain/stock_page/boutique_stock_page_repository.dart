import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_write.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/catalog_carry_over.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/price_change.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_movement.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';

/// La page Articles et stock : lue sur la tablette, gérée en ligne. Chaque
/// écriture réussie met à jour le catalogue local avant de rendre la main.
abstract class BoutiqueStockPageRepository {
  /// Le catalogue de l'année, articles retirés compris, avec son stock et les
  /// gestes de ce poste que le serveur n'a pas pris.
  Future<Either<Failure, StockShelf>> shelf(String academicYearId);

  /// [verifyFirst] : l'envoi précédent est resté sans réponse. L'article a pu
  /// être créé : on le cherche au serveur avant d'en créer un second.
  Future<Either<Failure, String>> saveArticle(
    ArticleWrite article, {
    bool verifyFirst = false,
  });

  Future<Either<Failure, Unit>> retire({
    required String academicYearId,
    required String articleId,
  });

  /// Tous les changements, ou aucun.
  Future<Either<Failure, Unit>> savePrices({
    required String academicYearId,
    required List<PriceChange> changes,
  });

  Future<Either<Failure, CatalogCarryOver>> carryOver({
    required String fromAcademicYearId,
    required String toAcademicYearId,
  });

  Future<Either<Failure, ArticleSheet>> sheet(String articleId);

  Future<Either<Failure, StockMovementPage>> movements({
    required String academicYearId,
    required int page,
  });

  /// Les fournisseurs déjà utilisés : ceux du serveur, à défaut les derniers
  /// connus de ce poste.
  Future<List<String>> suppliers();

  Future<Either<Failure, PrintableDocument>> catalogPdf(String academicYearId);
}

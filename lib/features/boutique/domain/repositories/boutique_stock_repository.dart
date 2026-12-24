import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';

/// Le stock de la boutique, lu et écrit sur la tablette.
abstract class BoutiqueStockRepository {
  /// Les niveaux à montrer, ce qui attend dans la file compris.
  Future<Either<Failure, BoutiqueStock>> levels();

  /// Enregistre une réception ou un comptage, puis l'envoie dès que possible.
  Future<Either<Failure, Unit>> recordGesture(
    StockGestureDraft draft, {
    String? authorName,
  });

  /// Remet des articles déjà payés : `quantities` par ligne de vente. Rend ce
  /// qui a vraiment été remis.
  Future<Either<Failure, Map<String, int>>> deliver({
    required String saleId,
    required Map<String, int> quantities,
    String? authorName,
    bool served = false,
  });
}

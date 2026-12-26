import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_stock_repository.dart';

class GetBoutiqueStockUseCase {
  final BoutiqueStockRepository _repository;

  const GetBoutiqueStockUseCase(this._repository);

  Future<Either<Failure, BoutiqueStock>> call() => _repository.levels();
}

class RecordStockGestureUseCase {
  final BoutiqueStockRepository _repository;

  const RecordStockGestureUseCase(this._repository);

  Future<Either<Failure, Unit>> call(
    StockGestureDraft draft, {
    String? authorName,
  }) => _repository.recordGesture(draft, authorName: authorName);
}

class DeliverSaleItemsUseCase {
  final BoutiqueStockRepository _repository;

  const DeliverSaleItemsUseCase(this._repository);

  Future<Either<Failure, Map<String, int>>> call({
    required String saleId,
    required Map<String, int> quantities,
    String? authorName,
    bool served = false,
  }) => _repository.deliver(
    saleId: saleId,
    quantities: quantities,
    authorName: authorName,
    served: served,
  );
}

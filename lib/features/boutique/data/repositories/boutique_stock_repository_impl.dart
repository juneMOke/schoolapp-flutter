import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/features/boutique/data/local/boutique_delivery_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_stock_dao.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_stock_repository.dart';

class BoutiqueStockRepositoryImpl implements BoutiqueStockRepository {
  final BoutiqueStockDao _stock;
  final BoutiqueDeliveryDao _deliveries;
  final CurrentUserContext _currentUser;
  final IdGenerator _ids;
  final Future<Object?> Function()? _flush;
  final Clock _now;

  const BoutiqueStockRepositoryImpl({
    required BoutiqueStockDao stock,
    required BoutiqueDeliveryDao deliveries,
    required CurrentUserContext currentUser,
    required IdGenerator ids,
    Future<Object?> Function()? flush,
    Clock now = systemClock,
  }) : _stock = stock,
       _deliveries = deliveries,
       _currentUser = currentUser,
       _ids = ids,
       _flush = flush,
       _now = now;

  @override
  Future<Either<Failure, BoutiqueStock>> levels() async {
    try {
      return Right(
        BoutiqueStock(await _stock.levels(_currentUser.schoolId ?? '')),
      );
    } catch (e) {
      return Left(StorageFailure('Stock illisible : $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> recordGesture(
    StockGestureDraft draft, {
    String? authorName,
  }) async {
    if (draft.sizes.isEmpty || draft.sizes.any((size) => size.quantity < 0)) {
      return const Left(ValidationFailure('Quantités manquantes.'));
    }
    if (draft.kind == StockGestureKind.reception &&
        draft.sizes.every((size) => size.quantity == 0)) {
      return const Left(ValidationFailure('Rien à réceptionner.'));
    }
    if (draft.missesReason) {
      return const Left(ValidationFailure('Un écart demande un motif.'));
    }
    return _write((schoolId, authorId) async {
      await _stock.recordGesture(
        id: _ids.newId(),
        outboxEntryId: _ids.newId(),
        draft: draft,
        schoolId: schoolId,
        authorId: authorId,
        authorName: authorName,
        nowMs: _now(),
      );
      return unit;
    });
  }

  @override
  Future<Either<Failure, Map<String, int>>> deliver({
    required String saleId,
    required Map<String, int> quantities,
    String? authorName,
    bool served = false,
  }) => _write(
    (schoolId, authorId) => _deliveries.record(
      saleId: saleId,
      quantities: quantities,
      newId: _ids.newId,
      schoolId: schoolId,
      authorId: authorId,
      authorName: authorName,
      nowMs: _now(),
      served: served,
    ),
  );

  /// Sans école ou sans auteur, l'entrée ne partirait jamais : on refuse avant
  /// d'écrire.
  Future<Either<Failure, T>> _write<T>(
    Future<T> Function(String schoolId, String authorId) write,
  ) async {
    final schoolId = _currentUser.schoolId ?? '';
    final authorId = _currentUser.uid ?? '';
    if (schoolId.isEmpty || authorId.isEmpty) {
      return const Left(ValidationFailure('Aucune session courante.'));
    }
    try {
      final written = await write(schoolId, authorId);
      final flush = _flush;
      if (flush != null) unawaited(flush().catchError((Object _) => null));
      return Right(written);
    } catch (e) {
      return Left(StorageFailure('Écriture refusée par la base : $e'));
    }
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/boutique_stock_page_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/boutique_stock_use_cases.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_state.dart';

/// La saisie d'une réception (R5) ou d'un comptage (R6). L'enregistrement est
/// local et suit la file : il marche sans réseau.
class StockGestureCubit extends Cubit<StockGestureState> {
  final StockGestureRequest request;
  final BoutiqueStockPageRepository _repository;
  final RecordStockGestureUseCase _record;

  StockGestureCubit(this.request, this._repository, this._record)
    : super(_opened(request, request.articleId));

  static StockGestureState _opened(StockGestureRequest r, String? articleId) {
    final article = articleId == null ? null : r.shelf.find(articleId);
    return StockGestureState(
      article: article,
      kind: r.reception
          ? StockGestureKind.reception
          : article != null && r.shelf.needsOpening(article)
          ? StockGestureKind.opening
          : StockGestureKind.inventory,
    );
  }

  /// Des quantités sont tapées : fermer les perdrait.
  bool get unsaved => state.typed.isNotEmpty;

  Future<void> loadSuppliers() async {
    if (!request.reception) return;
    final names = await _repository.suppliers();
    if (!isClosed) emit(state.copyWith(suppliers: names));
  }

  /// Changer d'article oublie les quantités : elles parlaient d'un autre.
  void choose(String articleId) {
    if (articleId == state.article?.id) return;
    final next = _opened(request, articleId);
    emit(
      StockGestureState(
        article: next.article,
        kind: next.kind,
        supplier: state.supplier,
        suppliers: state.suppliers,
      ),
    );
  }

  void setQuantity(String? size, int? quantity) {
    final typed = {...state.typed};
    if (quantity == null) {
      typed.remove(size);
    } else {
      typed[size] = quantity;
    }
    emit(state.copyWith(typed: typed));
  }

  void setSupplier(String supplier) => emit(state.copyWith(supplier: supplier));
  void setReason(InventoryGapReason reason) =>
      emit(state.copyWith(reason: reason));

  /// Le stock théorique d'une taille : ce que l'écran montre en rayon.
  int expectedOf(String? size) {
    final article = state.article;
    return article == null
        ? 0
        : request.shelf.stock.levelOf(article, size).onHand;
  }

  StockGestureDraft? get draft {
    final article = state.article;
    if (article == null) return null;
    final reception = state.kind == StockGestureKind.reception;
    return StockGestureDraft(
      kind: state.kind,
      articleId: article.id,
      productId: article.stockProductId,
      articleLabel: article.label,
      supplier: reception ? state.supplier.trim() : null,
      reason: hasGap ? state.reason : null,
      sizes: [
        for (final size in article.sizeScheme.stockKeys)
          if (state.typed[size] case final quantity?
              when !reception || quantity > 0)
            StockGestureSize(
              size: size,
              quantity: quantity,
              expected: state.kind == StockGestureKind.inventory
                  ? expectedOf(size)
                  : null,
            ),
      ],
    );
  }

  bool get hasGap =>
      state.kind == StockGestureKind.inventory &&
      state.typed.entries.any((e) => e.value != expectedOf(e.key));

  /// Le geste demande la direction, et ce compte ne l'a pas.
  bool get needsDirection =>
      !request.canAdjust && (state.kind == StockGestureKind.opening || hasGap);

  bool get canSave {
    final article = state.article;
    if (article == null || needsDirection) return false;
    if (state.status != StockGestureStatus.editing) return false;
    return switch (state.kind) {
      StockGestureKind.reception =>
        state.units > 0 && state.supplier.trim().isNotEmpty,
      // Le stock de départ couvre toutes les tailles (contrat §3.3).
      StockGestureKind.opening => article.sizeScheme.stockKeys.every(
        state.typed.containsKey,
      ),
      StockGestureKind.inventory =>
        state.typed.isNotEmpty && (!hasGap || state.reason != null),
    };
  }

  Future<void> save() async {
    final draft = this.draft;
    if (draft == null || !canSave) return;
    emit(state.copyWith(status: StockGestureStatus.saving));
    final result = await _record(draft, authorName: request.authorName);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: StockGestureStatus.editing,
          failure: failure,
        ),
        (_) => state.copyWith(status: StockGestureStatus.saved),
      ),
    );
  }
}

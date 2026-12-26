import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_write.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/boutique_stock_page_repository.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_editor_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/price_input.dart';

/// Créer, modifier, retirer un article ou le remettre en vente (R9, R10).
/// En ligne seulement.
class ArticleEditorCubit extends Cubit<ArticleEditorState> {
  final ArticleEditorRequest request;
  final BoutiqueStockPageRepository _repository;

  /// La famille règle le suivi tant que personne n'y a touché.
  bool _trackingChosen;

  /// Un envoi est resté sans réponse : le suivant vérifie d'abord.
  bool _uncertain = false;
  String? _savedId;

  ArticleEditorCubit(this.request, this._repository)
    : _trackingChosen = request.article != null,
      super(
        request.article == null
            ? const ArticleEditorState()
            : ArticleEditorState.of(request.article!),
      );

  /// La fiche diffère de ce qui est enregistré.
  bool get unsaved => !listEquals(
    state.typed,
    (request.article == null
            ? const ArticleEditorState()
            : ArticleEditorState.of(request.article!))
        .typed,
  );

  bool get isNew => request.article == null;

  /// L'article enregistré, pour l'éclairer dans la liste.
  String? get savedId => _savedId ?? request.article?.id;

  Future<void> loadSales() async {
    final article = request.article;
    if (article == null) return;
    final result = await _repository.sheet(article.id);
    if (isClosed) return;
    result.fold(
      (_) {},
      (sheet) => emit(
        state.copyWith(saleCount: sheet.saleCount, failure: state.failure),
      ),
    );
  }

  void setLabel(String v) => emit(state.copyWith(label: v));
  void setCode(String v) => emit(state.copyWith(code: v));

  /// Activités et actes : hors stock par défaut (R1).
  void setFamily(ArticleFamily family) {
    final tracked = _trackingChosen
        ? state.stockTracked
        : family == ArticleFamily.uniforme ||
              family == ArticleFamily.fournitures;
    emit(
      state.copyWith(
        family: family,
        stockTracked: tracked,
        sizeScheme: tracked ? null : SizeScheme.none,
      ),
    );
  }

  void setPricingMode(PricingMode mode) =>
      emit(state.copyWith(pricingMode: mode));
  void setUnitPrice(String v) => emit(state.copyWith(unitPrice: v));
  void setLevelPrice(String levelId, String v) =>
      emit(state.copyWith(levelPrices: {...state.levelPrices, levelId: v}));

  /// « Même prix pour tous ».
  void fillLevels(String v) => emit(
    state.copyWith(levelPrices: {for (final id in request.levelIds) id: v}),
  );

  void setTracked(bool tracked) {
    if (request.settingsLocked) return;
    _trackingChosen = true;
    emit(
      state.copyWith(
        stockTracked: tracked,
        sizeScheme: tracked ? null : SizeScheme.none,
      ),
    );
  }

  void setSizeScheme(SizeScheme scheme) {
    if (request.settingsLocked) return;
    emit(state.copyWith(sizeScheme: scheme));
  }

  void setThreshold(int value) =>
      emit(state.copyWith(alertThreshold: value.clamp(0, 999)));

  Set<ArticleMissing> get missing => {
    if (state.label.trim().isEmpty) ArticleMissing.label,
    if (!_priced) ArticleMissing.price,
  };

  bool get _priced => state.pricingMode == PricingMode.prixUnique
      ? PriceInput.parse(state.unitPrice) != null
      : request.levelIds.isNotEmpty &&
            request.levelIds.every(
              (id) => PriceInput.parse(state.levelPrices[id] ?? '') != null,
            );

  /// Le prix change-t-il ? L'écran rappelle alors que les ventes déjà faites
  /// gardent le leur.
  bool get priceChanged {
    final a = request.article;
    if (a == null) return false;
    if (state.pricingMode != a.pricingMode) return true;
    if (state.pricingMode == PricingMode.prixUnique) {
      return PriceInput.parse(state.unitPrice) != a.unitPriceInCents;
    }
    return request.levelIds.any(
      (id) =>
          PriceInput.parse(state.levelPrices[id] ?? '') != a.levelPrices[id],
    );
  }

  bool get canSave =>
      missing.isEmpty &&
      state.family != null &&
      state.status == ArticleEditorStatus.editing;

  Future<void> save() async {
    final family = state.family;
    if (!canSave || family == null) return;
    final unique = state.pricingMode == PricingMode.prixUnique;
    await _send(
      ArticleWrite(
        id: request.article?.id,
        academicYearId: request.academicYearId,
        code: state.code,
        label: state.label.trim(),
        family: family,
        pricingMode: state.pricingMode,
        unitPriceInCents: unique ? PriceInput.parse(state.unitPrice) : null,
        levelPrices: unique
            ? const {}
            : {
                for (final id in request.levelIds)
                  id: PriceInput.parse(state.levelPrices[id]!)!,
              },
        currency: request.currency,
        active: request.article?.active ?? true,
        stockTracked: state.stockTracked,
        sizeScheme: state.sizeScheme,
        alertThreshold: state.alertThreshold,
      ),
      isNew ? ArticleEditorStatus.created : ArticleEditorStatus.updated,
    );
  }

  Future<void> restore() async {
    final article = request.article;
    final write = article == null ? null : ArticleWrite.restoring(article);
    if (write == null || state.status != ArticleEditorStatus.editing) return;
    await _send(write, ArticleEditorStatus.restored);
  }

  Future<void> retire() async {
    final article = request.article;
    if (article == null || state.status != ArticleEditorStatus.editing) return;
    emit(state.copyWith(status: ArticleEditorStatus.saving));
    final result = await _repository.retire(
      academicYearId: request.academicYearId,
      articleId: article.id,
    );
    if (isClosed) return;
    emit(
      result.fold(
        _failed,
        (_) => state.copyWith(status: ArticleEditorStatus.retired),
      ),
    );
  }

  Future<void> _send(ArticleWrite write, ArticleEditorStatus done) async {
    emit(state.copyWith(status: ArticleEditorStatus.saving));
    final result = await _repository.saveArticle(
      write,
      verifyFirst: _uncertain,
    );
    if (isClosed) return;
    emit(
      result.fold(
        (failure) {
          _uncertain =
              _uncertain ||
              failure is NetworkFailure ||
              failure is ServerFailure;
          return _failed(failure);
        },
        (id) {
          _savedId = id;
          return state.copyWith(status: done);
        },
      ),
    );
  }

  ArticleEditorState _failed(Failure failure) =>
      state.copyWith(status: ArticleEditorStatus.editing, failure: failure);
}

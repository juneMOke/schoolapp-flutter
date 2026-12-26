import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/boutique_stock_page_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/price_change.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_state.dart';

/// La modification de la grille en une passe (R8) : rien ne part avant la
/// vérification, tout part ensemble.
class PriceGridCubit extends Cubit<PriceGridState> {
  final BoutiqueStockPageRepository _repository;

  PriceGridCubit(this._repository) : super(const PriceGridState());

  /// La case d'un article à un niveau. Un prix unique n'a qu'une case,
  /// montrée à chaque niveau.
  static PriceCell cellOf(BoutiqueArticle article, String levelId) => (
    article.id,
    article.pricingMode == PricingMode.prixUnique ? null : levelId,
  );

  static int? priceOf(BoutiqueArticle article, String levelId) =>
      article.pricingMode == PricingMode.prixUnique
      ? article.unitPriceInCents
      : article.levelPrices[levelId];

  void start(Iterable<BoutiqueArticle> articles, Iterable<String> levelIds) =>
      emit(
        PriceGridState(
          editing: true,
          baseline: {
            for (final a in articles)
              for (final level in levelIds) cellOf(a, level): priceOf(a, level),
          },
          flashSeq: state.flashSeq,
        ),
      );

  void type(PriceCell cell, String text) => fill([cell], text);

  /// « {prix} partout » : le même prix sur ces cases.
  void fill(Iterable<PriceCell> cells, String text) {
    if (state.saving) return;
    emit(
      state.copyWith(
        typed: {...state.typed, for (final cell in cells) cell: text},
        stale: {...state.stale}..removeAll(cells),
      ),
    );
  }

  void quit() => emit(PriceGridState(flashSeq: state.flashSeq));

  /// Vrai si tout est enregistré : l'appelant referme alors la saisie par
  /// [finish], après la confirmation.
  Future<bool> save(String academicYearId) async {
    final changes = state.changes;
    if (state.saving || changes.isEmpty || state.hasInvalid) return false;
    emit(state.copyWith(saving: true));
    final result = await _repository.savePrices(
      academicYearId: academicYearId,
      changes: changes,
    );
    if (isClosed) return false;
    return result.fold(
      (failure) {
        final current = failure is PricesChangedFailure
            ? failure.current
            : const <PriceCell, int?>{};
        emit(
          state.copyWith(
            saving: false,
            failure: failure,
            baseline: {...state.baseline, ...current},
            stale: {...state.stale, ...current.keys},
          ),
        );
        return false;
      },
      (_) {
        emit(state.copyWith(saving: false));
        return true;
      },
    );
  }

  void finish() => emit(
    PriceGridState(
      flashed: {for (final c in state.changes) c.cell},
      flashSeq: state.flashSeq + 1,
    ),
  );
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/boutique_stock_page_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';

/// La page Articles et stock : le catalogue et le stock lus sur la tablette,
/// l'onglet, l'affichage et les filtres (dans l'adresse, Q2).
class BoutiqueStockCubit extends Cubit<BoutiqueStockState> {
  final BoutiqueStockPageRepository _repository;
  int _seq = 0;
  int _reads = 0;

  BoutiqueStockCubit(this._repository) : super(const BoutiqueStockState());

  Future<void> load(AcademicYearContext year) async {
    final read = ++_reads;
    final sameYear = state.year?.academicYear.id == year.academicYear.id;
    if (!sameYear || state.shelf == null) {
      emit(
        state.copyWith(
          status: BoutiqueStockStatus.loading,
          year: year,
          shelf: () => null,
        ),
      );
    }
    final result = await _repository.shelf(year.academicYear.id);
    // Une lecture plus récente est partie : la sienne fait foi.
    if (isClosed || read != _reads) return;
    result.fold(
      (failure) => emit(
        state.copyWith(status: BoutiqueStockStatus.failure, failure: failure),
      ),
      (shelf) => emit(
        state.copyWith(
          status: BoutiqueStockStatus.ready,
          year: year,
          shelf: () => shelf,
        ),
      ),
    );
  }

  /// Relit (F5, fin de synchronisation, après un geste).
  Future<void> refresh() async {
    final year = state.year;
    if (year != null) await load(year);
  }

  /// L'adresse : une valeur absente est la valeur par défaut.
  void applyAddress({
    required BoutiqueStockTab tab,
    required bool asList,
    required ArticleFamily? family,
    required StockTile? tile,
    required String query,
  }) => emit(
    state.copyWith(
      tab: tab,
      asList: asList,
      family: () => family,
      tile: () => tile,
      query: query,
    ),
  );

  void setTab(BoutiqueStockTab tab) => emit(state.copyWith(tab: tab));
  void setAsList(bool asList) => emit(state.copyWith(asList: asList));
  void setQuery(String query) => emit(state.copyWith(query: query));

  void setFamily(ArticleFamily? family) =>
      emit(state.copyWith(family: () => family));

  /// Un second clic retire le filtre (I1) ; `null` le retire aussi.
  void toggleTile(StockTile? tile) =>
      emit(state.copyWith(tile: () => tile == state.tile ? null : tile));

  void showAll() =>
      emit(state.copyWith(tile: () => null, family: () => null, query: ''));

  /// Éclaire la carte de l'article touché. L'appelant relit d'abord, et laisse
  /// la carte d'un article neuf se dessiner : l'éclat naît d'un changement.
  void flash(String articleId, EtTone tone) =>
      emit(state.copyWith(flash: StockFlash(articleId, tone, ++_seq)));
}

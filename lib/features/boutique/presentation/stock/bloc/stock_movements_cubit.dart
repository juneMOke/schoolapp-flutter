import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/boutique_stock_page_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_movement.dart';

class StockMovementsState extends Equatable {
  final bool loading;
  final bool loadingMore;

  /// La première lecture a échoué, ou la suite ([items] non vide).
  final Failure? failure;

  /// `null` tant qu'aucune page n'est arrivée : l'onglet ne porte pas de
  /// nombre plutôt qu'un zéro faux.
  final int? total;
  final List<StockMovement> items;

  const StockMovementsState({
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.total,
    this.items = const [],
  });

  bool get hasMore => items.length < (total ?? 0);

  @override
  List<Object?> get props => [loading, loadingMore, failure, total, items];
}

/// Les mouvements de l'année, lus au serveur page par page.
class StockMovementsCubit extends Cubit<StockMovementsState> {
  final BoutiqueStockPageRepository _repository;
  String? _yearId;
  int _reads = 0;
  int _page = 0;

  StockMovementsCubit(this._repository) : super(const StockMovementsState());

  Future<void> load(String academicYearId) async {
    final sameYear = _yearId == academicYearId;
    _yearId = academicYearId;
    final read = ++_reads;
    final kept = sameYear ? state : const StockMovementsState();
    emit(
      StockMovementsState(loading: true, total: kept.total, items: kept.items),
    );
    final result = await _repository.movements(
      academicYearId: academicYearId,
      page: 0,
    );
    if (isClosed || read != _reads) return;
    result.fold(
      (failure) => emit(
        StockMovementsState(
          failure: failure,
          total: kept.total,
          items: kept.items,
        ),
      ),
      (page) {
        _page = 0;
        emit(StockMovementsState(total: page.total, items: page.items));
      },
    );
  }

  Future<void> refresh() async {
    final year = _yearId;
    if (year != null) await load(year);
  }

  Future<void> more() async {
    final year = _yearId;
    final before = state;
    if (year == null || before.loading || before.loadingMore) return;
    if (!before.hasMore) return;
    final read = ++_reads;
    emit(
      StockMovementsState(
        loadingMore: true,
        total: before.total,
        items: before.items,
      ),
    );
    final result = await _repository.movements(
      academicYearId: year,
      page: _page + 1,
    );
    if (isClosed || read != _reads) return;
    result.fold(
      (failure) => emit(
        StockMovementsState(
          failure: failure,
          total: before.total,
          items: before.items,
        ),
      ),
      (page) {
        _page++;
        // Un geste arrivé entre deux pages décale la suite : jamais deux fois
        // la même ligne.
        final known = {for (final m in before.items) m.id};
        final fresh = [
          for (final m in page.items)
            if (!known.contains(m.id)) m,
        ];
        final items = [...before.items, ...fresh];
        emit(
          StockMovementsState(
            // Une page vide clôt la liste, quoi que dise le total.
            total: page.items.isEmpty ? items.length : page.total,
            items: items,
          ),
        );
      },
    );
  }
}

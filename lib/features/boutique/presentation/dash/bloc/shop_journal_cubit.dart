import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';

/// La question du journal : fenêtre, critères et page.
class ShopJournalQuery extends Equatable {
  final String academicYearId;
  final ShopDashWindow window;
  final ShopJournalFilter filter;
  final int page;

  const ShopJournalQuery({
    required this.academicYearId,
    required this.window,
    required this.filter,
    this.page = 0,
  });

  @override
  List<Object?> get props => [academicYearId, window, filter, page];
}

class ShopJournalState extends Equatable {
  final ShopJournalQuery? query;
  final ShopJournalPage? page;
  final bool loading;
  final Failure? failure;

  /// La page affichée répond à une autre fenêtre ou à d'autres critères : ses
  /// totaux se liraient sous un libellé qui n'est pas le leur.
  final bool stale;

  const ShopJournalState({
    this.query,
    this.page,
    this.loading = false,
    this.failure,
    this.stale = false,
  });

  /// La page affichée répond à la question en cours : l'export la reprend.
  bool get fresh => !loading && failure == null && page != null;

  @override
  List<Object?> get props => [query, page, loading, failure, stale];
}

/// Le journal des ventes : recherche, filtres et pages calculés par le
/// serveur. Seule la dernière question compte ; une page au-delà de la
/// dernière retombe sur la dernière.
class ShopJournalCubit extends Cubit<ShopJournalState> {
  final ShopDashboardRepository _repository;
  int _ticket = 0;

  ShopJournalCubit(this._repository) : super(const ShopJournalState());

  /// La page gardée ne vaut plus : la prochaine ouverture la relira.
  void invalidate() {
    _ticket++;
    emit(ShopJournalState(page: state.page));
  }

  /// Sans [force], une question déjà servie ou en cours n'est pas relue.
  Future<void> load(ShopJournalQuery query, {bool force = false}) async {
    if (!force && query == state.query && (state.loading || state.fresh)) {
      return;
    }
    final ticket = ++_ticket;
    // D'une vue à l'autre les colonnes changent : l'ancienne page ne peut pas
    // rester affichée en attendant.
    final sameView = query.filter.view == state.query?.filter.view;
    emit(
      ShopJournalState(
        query: query,
        page: sameView ? state.page : null,
        loading: true,
        stale:
            state.stale ||
            query.window != state.query?.window ||
            query.filter != state.query?.filter ||
            query.academicYearId != state.query?.academicYearId,
      ),
    );
    final result = await _repository.journal(
      query.academicYearId,
      query.window,
      query.filter,
      page: query.page,
      size: AppConstants.shopJournalPageSize,
    );
    if (isClosed || ticket != _ticket) return;
    final page = result.fold((_) => null, (value) => value);
    if (page != null && page.totalPages > 0 && query.page >= page.totalPages) {
      return load(
        ShopJournalQuery(
          academicYearId: query.academicYearId,
          window: query.window,
          filter: query.filter,
          page: page.totalPages - 1,
        ),
      );
    }
    emit(
      ShopJournalState(
        query: query,
        // Un échec remplace la liste : les lignes d'une autre question, sous
        // ces filtres, tromperaient.
        page: page,
        failure: result.fold((f) => f, (_) => null),
      ),
    );
  }
}

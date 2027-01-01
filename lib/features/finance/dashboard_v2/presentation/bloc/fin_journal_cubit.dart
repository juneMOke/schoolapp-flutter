import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/repositories/fin_dashboard_repository.dart';

/// La question du journal : période, filtres et page.
class FinJournalQuery extends Equatable {
  final String academicYearId;
  final FinDashWindow window;
  final FinJournalFilter filter;
  final int pageIndex;

  const FinJournalQuery({
    required this.academicYearId,
    required this.window,
    required this.filter,
    this.pageIndex = 0,
  });

  @override
  List<Object?> get props => [academicYearId, window, filter, pageIndex];
}

class FinJournalState extends Equatable {
  final FinJournalQuery? query;
  final FinJournalPage? page;
  final bool loading;
  final Failure? failure;

  const FinJournalState({
    this.query,
    this.page,
    this.loading = false,
    this.failure,
  });

  /// Les lignes fantômes : seulement au premier chargement. Ensuite, la page
  /// précédente reste affichée pendant la relecture (règle v1).
  bool get firstLoad => page == null && loading;

  /// La page affichée répond à la question en cours : l'export la reprend.
  bool get fresh => !loading && failure == null && page != null;

  @override
  List<Object?> get props => [query, page, loading, failure];
}

/// Le journal de caisse : 10 reçus par page, recherche et filtres 100 %
/// serveur. Seule la dernière demande compte ; une page au-delà de la
/// dernière retombe sur la dernière.
class FinJournalCubit extends Cubit<FinJournalState> {
  final FinDashboardRepository _repository;
  final int pageSize;
  int _ticket = 0;

  FinJournalCubit(
    this._repository, {
    this.pageSize = AppConstants.finDashJournalPageSize,
  }) : super(const FinJournalState());

  /// La page gardée ne vaut plus (reçu annulé, tableau de bord relu) : la
  /// prochaine ouverture du journal la relira.
  void invalidate() => emit(FinJournalState(page: state.page));

  /// Lit [query] ; sans [force], une question déjà servie n'est pas relue.
  Future<void> load(FinJournalQuery query, {bool force = false}) async {
    if (!force && query == state.query && state.page != null) return;
    final ticket = ++_ticket;
    emit(FinJournalState(query: query, page: state.page, loading: true));
    final result = await _repository.journal(
      query.academicYearId,
      query.window,
      query.filter,
      page: query.pageIndex,
      size: pageSize,
    );
    if (isClosed || ticket != _ticket) return;
    final failureOrPage = result.fold<(Failure?, FinJournalPage?)>(
      (f) => (f, null),
      (p) => (null, p),
    );
    final page = failureOrPage.$2;
    if (page != null &&
        page.totalPages > 0 &&
        query.pageIndex >= page.totalPages) {
      return load(
        FinJournalQuery(
          academicYearId: query.academicYearId,
          window: query.window,
          filter: query.filter,
          pageIndex: page.totalPages - 1,
        ),
      );
    }
    emit(
      FinJournalState(
        query: query,
        // Un échec remplace la liste : des lignes d'une autre question,
        // sous des filtres qui ne sont plus les leurs, tromperaient.
        page: page,
        failure: failureOrPage.$1,
      ),
    );
  }
}

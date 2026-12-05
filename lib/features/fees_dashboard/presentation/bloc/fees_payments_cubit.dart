import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_filter.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_page.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/repositories/fees_dashboard_repository.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';

enum FeesPaymentsStatus { initial, loading, success, failure }

class FeesPaymentsState extends Equatable {
  final FeesPaymentsStatus status;
  final TillWindow window;
  final FeesPaymentsFilter filter;

  /// Index de page demandé (0 = première).
  final int pageIndex;

  final FeesPaymentsPage? page;
  final Failure? failure;

  const FeesPaymentsState({
    this.status = FeesPaymentsStatus.initial,
    this.window = const TillWindow.day(),
    this.filter = FeesPaymentsFilter.none,
    this.pageIndex = 0,
    this.page,
    this.failure,
  });

  FeesPaymentsState _with({
    required FeesPaymentsStatus status,
    FeesPaymentsPage? page,
    Failure? failure,
  }) => FeesPaymentsState(
    status: status,
    window: window,
    filter: filter,
    pageIndex: pageIndex,
    page: page,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, window, filter, pageIndex, page, failure];
}

/// La liste nominative, **son propre état** : un 403 ici (pilotage sans droit
/// nominatif) laisse les chiffres du tableau de bord à l'écran.
///
/// Tout changement de fenêtre ou de filtre ramène à la première page ; seule
/// la réponse de la dernière question posée est gardée.
class FeesPaymentsCubit extends Cubit<FeesPaymentsState> {
  final FeesDashboardRepository _repository;
  final int pageSize;
  int _ticket = 0;

  FeesPaymentsCubit(
    this._repository, {
    this.pageSize = AppConstants.feesPaymentsPageSize,
  }) : super(const FeesPaymentsState());

  /// Pose toute la question d'un coup (ouverture, adresse, nouvelle fenêtre).
  ///
  /// La même question déjà chargée (ou en cours) n'est pas reposée, sauf
  /// [force] : une adresse relue après coup ne recharge pas la liste.
  Future<void> apply({
    required TillWindow window,
    FeesPaymentsFilter? filter,
    int pageIndex = 0,
    bool force = false,
  }) {
    final wanted = filter ?? state.filter;
    final page = pageIndex < 0 ? 0 : pageIndex;
    final settled =
        state.status == FeesPaymentsStatus.loading ||
        state.status == FeesPaymentsStatus.success;
    if (!force &&
        settled &&
        window == state.window &&
        wanted == state.filter &&
        page == state.pageIndex) {
      return Future.value();
    }
    return _load(window: window, filter: wanted, pageIndex: page);
  }

  Future<void> setWindow(TillWindow window) {
    if (window == state.window && state.status != FeesPaymentsStatus.initial) {
      return Future.value();
    }
    return _load(window: window, filter: state.filter, pageIndex: 0);
  }

  Future<void> setFilter(FeesPaymentsFilter filter) {
    if (filter == state.filter) return Future.value();
    return _load(window: state.window, filter: filter, pageIndex: 0);
  }

  Future<void> goToPage(int pageIndex) {
    final last = (state.page?.totalPages ?? 1) - 1;
    final target = pageIndex.clamp(0, last < 0 ? 0 : last);
    if (target == state.pageIndex && state.page != null) return Future.value();
    return _load(window: state.window, filter: state.filter, pageIndex: target);
  }

  Future<void> retry() => _load(
    window: state.window,
    filter: state.filter,
    pageIndex: state.pageIndex,
  );

  Future<void> _load({
    required TillWindow window,
    required FeesPaymentsFilter filter,
    required int pageIndex,
  }) async {
    final ticket = ++_ticket;
    emit(
      FeesPaymentsState(
        status: FeesPaymentsStatus.loading,
        window: window,
        filter: filter,
        pageIndex: pageIndex,
        page: state.page,
      ),
    );
    final result = await _repository.payments(
      window,
      filter,
      page: pageIndex,
      size: pageSize,
    );
    if (isClosed || ticket != _ticket) return;
    result.fold(
      (failure) => emit(
        state._with(status: FeesPaymentsStatus.failure, failure: failure),
      ),
      (page) {
        // Une page au-delà de la dernière (adresse retouchée, sélection qui a
        // rétréci) : on retombe sur la dernière plutôt que d'afficher du vide.
        if (page.items.isEmpty && pageIndex > 0 && page.totalPages > 0) {
          _load(window: window, filter: filter, pageIndex: page.totalPages - 1);
          return;
        }
        emit(state._with(status: FeesPaymentsStatus.success, page: page));
      },
    );
  }
}

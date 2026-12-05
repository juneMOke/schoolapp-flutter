import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/repositories/fees_dashboard_repository.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';

enum FeesDashboardStatus { initial, loading, success, failure }

class FeesDashboardState extends Equatable {
  final FeesDashboardStatus status;

  /// La fenêtre **demandée** — elle bouge avant les chiffres. Ce que les
  /// chiffres décrivent se lit sur `dashboard.context`, jamais ici.
  final TillWindow window;

  final FeesDashboard? dashboard;
  final Failure? failure;

  const FeesDashboardState({
    this.status = FeesDashboardStatus.initial,
    this.window = const TillWindow.day(),
    this.dashboard,
    this.failure,
  });

  @override
  List<Object?> get props => [status, window, dashboard, failure];
}

/// Les chiffres de la fenêtre. Un seul appel en vol compte : une réponse
/// arrivée après un changement de période est jetée, sinon l'écran
/// afficherait le mois sous l'onglet « Aujourd'hui ».
class FeesDashboardCubit extends Cubit<FeesDashboardState> {
  final FeesDashboardRepository _repository;
  int _ticket = 0;

  FeesDashboardCubit(this._repository) : super(const FeesDashboardState());

  Future<void> load(TillWindow window) async {
    final ticket = ++_ticket;
    emit(
      FeesDashboardState(
        status: FeesDashboardStatus.loading,
        window: window,
        // Les chiffres précédents restent le temps du chargement : l'en-tête
        // garde son année, et rien ne clignote à vide.
        dashboard: state.dashboard,
      ),
    );
    final result = await _repository.dashboard(window);
    if (isClosed || ticket != _ticket) return;
    result.fold(
      (failure) => emit(
        FeesDashboardState(
          status: FeesDashboardStatus.failure,
          window: window,
          failure: failure,
        ),
      ),
      (dashboard) => emit(
        FeesDashboardState(
          status: FeesDashboardStatus.success,
          window: window,
          dashboard: dashboard,
        ),
      ),
    );
  }

  Future<void> retry() => load(state.window);

  /// [load], sauf si cette fenêtre est déjà chargée ou en cours : un retour
  /// arrière qui ne change que la liste ne recharge pas les chiffres.
  Future<void> ensure(TillWindow window) {
    final settled =
        state.status == FeesDashboardStatus.loading ||
        state.status == FeesDashboardStatus.success;
    if (window == state.window && settled) return Future.value();
    return load(window);
  }
}

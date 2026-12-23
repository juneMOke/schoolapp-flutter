import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dashboard.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/repositories/fin_dashboard_repository.dart';

class FinDashboardState extends Equatable {
  final String? academicYearId;
  final FinDashWindow? window;
  final FinDashboard? dashboard;
  final bool loading;
  final Failure? failure;

  const FinDashboardState({
    this.academicYearId,
    this.window,
    this.dashboard,
    this.loading = false,
    this.failure,
  });

  /// Rien à montrer encore : les panneaux fantômes (M1).
  bool get firstLoad => dashboard == null && loading;

  @override
  List<Object?> get props => [
    academicYearId,
    window,
    dashboard,
    loading,
    failure,
  ];
}

/// Les chiffres d'une période. Une **autre** période repart des fantômes :
/// garder ceux de la précédente les ferait lire sous un libellé qui n'est pas
/// le leur. Une relecture de la même période garde les chiffres à l'écran, et
/// un échec de relecture les laisse en place avec son erreur à côté.
class FinDashboardCubit extends Cubit<FinDashboardState> {
  final FinDashboardRepository _repository;
  int _ticket = 0;

  FinDashboardCubit(this._repository) : super(const FinDashboardState());

  Future<void> load(String academicYearId, FinDashWindow window) async {
    final ticket = ++_ticket;
    final kept =
        state.window == window && state.academicYearId == academicYearId
        ? state.dashboard
        : null;
    emit(
      FinDashboardState(
        academicYearId: academicYearId,
        window: window,
        dashboard: kept,
        loading: true,
      ),
    );
    final result = await _repository.dashboard(academicYearId, window);
    if (isClosed || ticket != _ticket) return;
    emit(
      result.fold(
        (failure) => FinDashboardState(
          academicYearId: academicYearId,
          window: window,
          dashboard: kept,
          failure: failure,
        ),
        (value) => FinDashboardState(
          academicYearId: academicYearId,
          window: window,
          dashboard: value,
        ),
      ),
    );
  }
}

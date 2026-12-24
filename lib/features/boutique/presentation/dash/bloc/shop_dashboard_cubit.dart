import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard_repository.dart';

class ShopDashboardState extends Equatable {
  final String? academicYearId;
  final ShopPeriod? period;
  final ShopDashboard? dashboard;
  final bool loading;
  final Failure? failure;

  const ShopDashboardState({
    this.academicYearId,
    this.period,
    this.dashboard,
    this.loading = false,
    this.failure,
  });

  @override
  List<Object?> get props => [
    academicYearId,
    period,
    dashboard,
    loading,
    failure,
  ];
}

/// Les chiffres d'une période. Une relecture de la même période garde les
/// chiffres à l'écran, même si elle échoue ; une autre période repart des
/// fantômes : les anciens se liraient sous un libellé qui n'est pas le leur.
class ShopDashboardCubit extends Cubit<ShopDashboardState> {
  final ShopDashboardRepository _repository;
  int _ticket = 0;

  ShopDashboardCubit(this._repository) : super(const ShopDashboardState());

  Future<void> load(String academicYearId, ShopPeriod period) async {
    final ticket = ++_ticket;
    final kept =
        state.period == period && state.academicYearId == academicYearId
        ? state.dashboard
        : null;
    ShopDashboardState next({
      ShopDashboard? dashboard,
      bool loading = false,
      Failure? failure,
    }) => ShopDashboardState(
      academicYearId: academicYearId,
      period: period,
      dashboard: dashboard,
      loading: loading,
      failure: failure,
    );
    emit(next(dashboard: kept, loading: true));
    final result = await _repository.dashboard(academicYearId, period);
    if (isClosed || ticket != _ticket) return;
    emit(
      result.fold(
        (failure) => next(dashboard: kept, failure: failure),
        (value) => next(dashboard: value),
      ),
    );
  }
}

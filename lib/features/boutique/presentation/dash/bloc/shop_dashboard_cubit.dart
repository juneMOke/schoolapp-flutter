import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/dashboard/provisional_sales.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/get_boutique_provisional_sales_use_case.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard_repository.dart';

class ShopDashboardState extends Equatable {
  final String? academicYearId;
  final ShopPeriod? period;
  final ShopDashboard? dashboard;
  final bool loading;
  final Failure? failure;

  /// Les ventes de cet appareil que ces chiffres ne comptent pas encore.
  final ProvisionalSales unsent;

  const ShopDashboardState({
    this.academicYearId,
    this.period,
    this.dashboard,
    this.loading = false,
    this.failure,
    this.unsent = ProvisionalSales.none,
  });

  @override
  List<Object?> get props => [
    academicYearId,
    period,
    dashboard,
    loading,
    failure,
    unsent,
  ];
}

/// Les chiffres d'une période. Une relecture de la même période garde les
/// chiffres à l'écran, même si elle échoue ; une autre période repart des
/// fantômes : les anciens se liraient sous un libellé qui n'est pas le leur.
class ShopDashboardCubit extends Cubit<ShopDashboardState> {
  final ShopDashboardRepository _repository;
  final GetBoutiqueProvisionalSalesUseCase _provisional;
  int _ticket = 0;

  ShopDashboardCubit(this._repository, this._provisional)
    : super(const ShopDashboardState());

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
      ProvisionalSales? unsent,
    }) => ShopDashboardState(
      academicYearId: academicYearId,
      period: period,
      dashboard: dashboard,
      loading: loading,
      failure: failure,
      unsent: unsent ?? (kept == null ? ProvisionalSales.none : state.unsent),
    );
    emit(next(dashboard: kept, loading: true));
    final result = await _repository.dashboard(academicYearId, period);
    if (isClosed || ticket != _ticket) return;
    final value = result.fold((_) => null, (value) => value);
    if (value == null) {
      emit(next(dashboard: kept, failure: result.fold((f) => f, (_) => null)));
      return;
    }
    final unsent = await _provisional(
      academicYearId: academicYearId,
      window: DashboardWindow(from: value.from, to: value.to),
    );
    if (isClosed || ticket != _ticket) return;
    emit(
      next(
        dashboard: value,
        // Illisibles, elles ne coûtent pas le tableau de bord.
        unsent: unsent.fold((_) => ProvisionalSales.none, (sales) => sales),
      ),
    );
  }
}

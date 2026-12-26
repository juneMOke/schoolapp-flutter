import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_anomaly.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard_repository.dart';

class ShopAnomaliesState extends Equatable {
  /// `null` tant que rien n'est arrivé.
  final List<ShopAnomaly>? anomalies;
  final Failure? failure;

  const ShopAnomaliesState({this.anomalies, this.failure});

  @override
  List<Object?> get props => [anomalies, failure];
}

/// Les écarts que « anomalies à vérifier » compte.
class ShopAnomaliesCubit extends Cubit<ShopAnomaliesState> {
  final ShopDashboardRepository _repository;

  ShopAnomaliesCubit(this._repository) : super(const ShopAnomaliesState());

  Future<void> load(String academicYearId, ShopPeriod period) async {
    emit(const ShopAnomaliesState());
    final result = await _repository.anomalies(academicYearId, period);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => ShopAnomaliesState(failure: failure),
        (list) => ShopAnomaliesState(anomalies: list),
      ),
    );
  }
}

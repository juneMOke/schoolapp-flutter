import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/fees_dashboard/data/fees_dashboard_api.dart';
import 'package:school_app_flutter/features/fees_dashboard/data/fees_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/repositories/fees_dashboard_repository.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_dashboard_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_payments_cubit.dart';

/// Frais scolaires ▸ Tableau de bord — 100 % en ligne. Ordre : source →
/// dépôt → cubits (en factory, jamais en singleton).
void registerFeesDashboard(GetIt getIt) {
  getIt.registerLazySingleton<FeesDashboardApi>(
    () => FeesDashboardApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
  );
  getIt.registerLazySingleton<FeesDashboardRepository>(
    () => FeesDashboardRepositoryImpl(getIt<FeesDashboardApi>()),
  );
  getIt.registerFactory<FeesDashboardCubit>(
    () => FeesDashboardCubit(getIt<FeesDashboardRepository>()),
  );
  getIt.registerFactory<FeesPaymentsCubit>(
    () => FeesPaymentsCubit(getIt<FeesDashboardRepository>()),
  );
}

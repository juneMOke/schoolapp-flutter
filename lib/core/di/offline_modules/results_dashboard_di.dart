import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/results_dashboard/data/results_dashboard_api.dart';
import 'package:school_app_flutter/features/results_dashboard/data/results_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/results_dashboard/data/results_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_class_filling_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_closure_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_filling_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_tab_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_closing_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_leaders_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Résultats ▸ Tableau de bord : calculé par le serveur, la dernière réponse
/// gardée par question. Ordre : source → dépôt → cubits (en factory, règle 2).
/// La liste d'élèves d'une modale est construite par la modale (paramètres
/// de la question), sur ce même dépôt.
void registerResultsDashboard(GetIt getIt) {
  getIt.registerLazySingleton<ResultsDashboardApi>(
    () => ResultsDashboardApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
  );
  getIt.registerLazySingleton<ResultsDashboardCacheDao>(
    () => ResultsDashboardCacheDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<ResultsDashboardRepository>(
    () => ResultsDashboardRepositoryImpl(
      api: getIt<ResultsDashboardApi>(),
      cache: getIt<ResultsDashboardCacheDao>(),
      connectivity: getIt<ConnectivityService>(),
    ),
  );
  getIt.registerFactory<ResultsDashboardCubit>(
    () => ResultsDashboardCubit(getIt<ResultsDashboardRepository>()),
  );
  getIt.registerFactory<ResultsTabCubit>(ResultsTabCubit.new);
  getIt.registerFactory<ResultsFillingCubit>(
    () => ResultsFillingCubit(getIt<ResultsDashboardRepository>()),
  );
  getIt.registerFactory<ResultsClassFillingCubit>(
    () => ResultsClassFillingCubit(getIt<ResultsDashboardRepository>()),
  );
  getIt.registerFactory<ResultsClosureCubit>(
    () => ResultsClosureCubit(getIt<ResultsDashboardRepository>()),
  );
  getIt.registerFactory<SchoolClosingCubit>(
    () => SchoolClosingCubit(getIt<ResultsDashboardRepository>()),
  );
  getIt.registerFactory<SchoolLeadersCubit>(
    () => SchoolLeadersCubit(getIt<ResultsDashboardRepository>()),
  );
}

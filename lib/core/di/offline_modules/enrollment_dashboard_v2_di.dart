import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_repository.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_dashboard_api.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_dashboard_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_overview_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_reenrollment_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_rhythm_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Inscriptions v2 ▸ Tableau de bord : calculé par le serveur, la dernière
/// vue d'ensemble datée hors ligne. Ordre : source → dépôt → cubits (en
/// factory, fermés par `InsTdbScope`).
void registerEnrollmentDashboardV2(GetIt getIt) {
  getIt.registerLazySingleton<EnrollmentDashboardRepository>(
    () => EnrollmentDashboardRepositoryImpl(
      api: EnrollmentDashboardApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
      cache: EnrollmentDashboardCacheDao(getIt<Database>()),
      currentUser: getIt<CurrentUserContext>(),
      connectivity: getIt<ConnectivityService>(),
      firstEnrollment: getIt<FirstEnrollmentRepository>(),
    ),
  );
  getIt.registerFactory<EnrollmentOverviewCubit>(
    () => EnrollmentOverviewCubit(getIt<EnrollmentDashboardRepository>()),
  );
  getIt.registerFactory<EnrollmentRhythmCubit>(
    () => EnrollmentRhythmCubit(getIt<EnrollmentDashboardRepository>()),
  );
  getIt.registerFactory<EnrollmentReenrollmentCubit>(
    () => EnrollmentReenrollmentCubit(getIt<EnrollmentDashboardRepository>()),
  );
}

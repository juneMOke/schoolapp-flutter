import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/class_results/data/class_results_api.dart';
import 'package:school_app_flutter/features/class_results/data/class_results_cache_dao.dart';
import 'package:school_app_flutter/features/class_results/data/class_results_repository_impl.dart';
import 'package:school_app_flutter/features/class_results/data/student_finder_dao.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/student_finder_repository.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_documents_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_sheet_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_view_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/student_finder_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Résultats ▸ Résultats par classe : calculé par le serveur, la dernière
/// réponse gardée par (classe, cible) ; la recherche dans l'école lit le
/// roster sur l'appareil. Ordre : source → dépôt → cubits (en factory,
/// règle 2).
void registerClassResults(GetIt getIt) {
  getIt.registerLazySingleton<ClassResultsApi>(
    () => ClassResultsApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
  );
  getIt.registerLazySingleton<ClassResultsCacheDao>(
    () => ClassResultsCacheDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<ClassResultsRepository>(
    () => ClassResultsRepositoryImpl(
      api: getIt<ClassResultsApi>(),
      cache: getIt<ClassResultsCacheDao>(),
      connectivity: getIt<ConnectivityService>(),
    ),
  );
  getIt.registerLazySingleton<StudentFinderRepository>(
    () => StudentFinderDao(getIt<Database>()),
  );
  getIt.registerFactory<ClassResultsCubit>(
    () => ClassResultsCubit(getIt<ClassResultsRepository>()),
  );
  getIt.registerFactory<ClassResultsViewCubit>(ClassResultsViewCubit.new);
  getIt.registerFactory<ClassResultsSheetCubit>(
    () => ClassResultsSheetCubit(getIt<ClassResultsRepository>()),
  );
  getIt.registerFactory<ClassResultsDocumentsCubit>(
    () => ClassResultsDocumentsCubit(getIt<ClassResultsRepository>()),
  );
  getIt.registerFactory<StudentFinderCubit>(
    () => StudentFinderCubit(getIt<StudentFinderRepository>()),
  );
}

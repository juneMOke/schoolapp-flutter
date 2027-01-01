import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/class_evaluations/data/class_evaluations_repository_impl.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/repositories/class_evaluations_repository.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_resources.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Évaluations d'une classe : les classes viennent de la tablette, le reste du
/// serveur, sans rien garder.
void registerClassEvaluations(GetIt getIt) {
  getIt
    ..registerLazySingleton<ClassEvaluationsRepository>(
      () => ClassEvaluationsRepositoryImpl(
        dio: getIt<Dio>(),
        extras: getIt<Map<String, dynamic>>(),
      ),
    )
    ..registerFactory(
      () => ClassEvaluationsCubit(
        repository: getIt<ClassEvaluationsRepository>(),
        newId: getIt<IdGenerator>().newId,
        classes: ClassTimetableReader(
          getIt<Database>(),
          getIt<SyncMetaDao>(),
          schoolId: () => getIt<CurrentUserContext>().schoolId,
        ).classOptions,
        source: ResourceSyncSignals(
          bus: getIt<PullCompletionBus>(),
          engine: getIt<SyncEngine>(),
          watched: kClassTimetableClassResources,
          pull: () async {
            await getIt<PullCoordinator>().pullSubset(
              kClassTimetableClassResources,
            );
          },
        ),
      ),
    );
}

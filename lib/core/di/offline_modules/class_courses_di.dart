import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/class_courses/data/class_courses_repository_impl.dart';
import 'package:school_app_flutter/features/class_courses/domain/repositories/class_courses_repository.dart';
import 'package:school_app_flutter/features/class_courses/presentation/cubit/class_courses_cubit.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_timetable_reader.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Cours d'une classe : les classes viennent de la tablette, leurs cours du
/// serveur, sans rien garder.
void registerClassCourses(GetIt getIt) {
  getIt
    ..registerLazySingleton<ClassCoursesRepository>(
      () => ClassCoursesRepositoryImpl(
        dio: getIt<Dio>(),
        extras: getIt<Map<String, dynamic>>(),
      ),
    )
    ..registerFactory(
      () => ClassCoursesCubit(
        repository: getIt<ClassCoursesRepository>(),
        classes: ClassTimetableReader(
          getIt<Database>(),
          getIt<SyncMetaDao>(),
          schoolId: () => getIt<CurrentUserContext>().schoolId,
        ).classOptions,
      ),
    );
}

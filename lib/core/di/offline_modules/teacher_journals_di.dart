import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/teacher_journals/data/teacher_journals_repository_impl.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/repositories/teacher_journals_repository.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_sheet_cubit.dart';

/// Journal des enseignants : en ligne, sans rien garder sur la tablette.
void registerTeacherJournals(GetIt getIt) {
  getIt
    ..registerLazySingleton<TeacherJournalsRepository>(
      () => TeacherJournalsRepositoryImpl(
        dio: getIt<Dio>(),
        extras: getIt<Map<String, dynamic>>(),
      ),
    )
    ..registerFactory(
      () => TeacherJournalsCubit(
        repository: getIt<TeacherJournalsRepository>(),
        schoolToday: () => SchoolTime.today(DateTime.now()),
      ),
    )
    ..registerFactory(
      () => TeacherSheetCubit(getIt<TeacherJournalsRepository>()),
    );
}

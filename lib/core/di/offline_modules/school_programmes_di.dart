import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_referential_dao.dart';
import 'package:school_app_flutter/features/school_programmes/data/school_programmes_repository_impl.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/cubit/school_programmes_cubit.dart';

/// Orga pédagogique ▸ Programmes : en ligne, sans rien garder sur la tablette.
void registerSchoolProgrammes(GetIt getIt) {
  getIt
    ..registerLazySingleton<SchoolProgrammesRepository>(
      () => SchoolProgrammesRepositoryImpl(
        dio: getIt<Dio>(),
        extras: getIt<Map<String, dynamic>>(),
      ),
    )
    ..registerFactory(
      () => SchoolProgrammesCubit(
        repository: getIt<SchoolProgrammesRepository>(),
        academicYearId: () =>
            getIt<EnrollmentReferentialDao>().findCurrentAcademicYearId(
              getIt<CurrentUserContext>().schoolId ?? '',
            ),
        schoolToday: () => SchoolTime.today(DateTime.now()),
      ),
    );
}

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/former_student_source_reader.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/data/first_enrollment_documents_api.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/data/first_enrollment_documents_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/data/first_enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/data/first_enrollment_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_documents_repository.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_repository.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/usecases/load_first_enrollment_use_case.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Première inscription v2 : la liste lue sur la tablette (contrat §1), ses
/// exports et ses fiches composés par le serveur (§3-§4).
void registerFirstEnrollment(GetIt getIt) {
  getIt.registerLazySingleton<FirstEnrollmentDocumentsRepository>(
    () => FirstEnrollmentDocumentsRepositoryImpl(
      FirstEnrollmentDocumentsApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
    ),
  );
  getIt.registerLazySingleton<FirstEnrollmentRepository>(
    () => FirstEnrollmentRepositoryImpl(
      FirstEnrollmentReadDao(getIt<Database>()),
      getIt<FormerStudentSourceReader>(),
    ),
  );
  getIt.registerLazySingleton<LoadFirstEnrollmentUseCase>(
    () => LoadFirstEnrollmentUseCase(getIt<FirstEnrollmentRepository>()),
  );
  getIt.registerFactory<FirstEnrollmentListCubit>(
    () => FirstEnrollmentListCubit(
      getIt<LoadFirstEnrollmentUseCase>(),
      schoolToday: () => SchoolTime.today(DateTime.now()),
      pulls: getIt<PullCompletionBus>().stream,
    ),
  );
}

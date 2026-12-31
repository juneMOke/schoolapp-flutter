import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/academics/data/suivi/course_days_reader.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/create_evaluation_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/create_evaluations_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/save_evaluation_sujet_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/sujet/get_evaluation_sujet_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/update_evaluation_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/evaluation_gesture_repository.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/evaluation_tools.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/schedule/domain/usecases/get_my_timetable_usecase.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_ref_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/academics_cours_pull_repository_impl.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/academics_metier_pull_repository_impl.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/grades_referential_pull_repository_impl.dart';
import 'package:school_app_flutter/features/academics/data/suivi/course_tracking_reader.dart';
import 'package:school_app_flutter/features/academics/data/suivi/tracked_evaluation_reader.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/course_repository.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/offline/sync_academics_pulls_usecase.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_cubit.dart';
import 'package:school_app_flutter/features/classes/data/datasources/offline/classroom_local_data_source.dart';
import 'package:school_app_flutter/features/classes/data/repositories/offline/classroom_member_pull_repository_impl.dart';
import 'package:school_app_flutter/features/cotes/data/repositories/cotes_pull_repository_impl.dart';
import 'package:school_app_flutter/features/schedule/data/teacher/teacher_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Cours ▸ Mes évaluations : la lecture de tous les cours et son cubit.
void registerEvaluationsSuivi(GetIt getIt) {
  TeacherTimetableReader timetable() => TeacherTimetableReader(
    getIt<Database>(),
    calendar: ClassCalendarReader(
      getIt<Database>(),
      schoolId: () => getIt<CurrentUserContext>().schoolId,
    ),
    uid: () => getIt<CurrentUserContext>().uid,
  );
  getIt.registerFactory<CourseDaysReader>(
    () => CourseDaysReader(
      mine: getIt<GetMyTimetableUseCase>().call,
      timetable: timetable(),
      currentYearId: () async {
        final rows = await getIt<Database>().query(
          'ref_academic_years',
          columns: ['id'],
          where: 'is_current = 1 AND school_id = ?',
          whereArgs: [getIt<CurrentUserContext>().schoolId ?? ''],
          limit: 1,
        );
        return rows.firstOrNull?['id'] as String?;
      },
    ),
  );
  getIt.registerFactory<CreateEvaluationsUseCase>(
    () => CreateEvaluationsUseCase(
      create: getIt<CreateEvaluationUseCase>().call,
      saveSujet: getIt<SaveEvaluationSujetUseCase>().call,
      newId: getIt<IdGenerator>().newId,
    ),
  );
  getIt.registerFactory<UpdateEvaluationUseCase>(
    () => UpdateEvaluationUseCase(
      gestures: getIt<EvaluationGestureRepository>(),
      saveSujet: getIt<SaveEvaluationSujetUseCase>().call,
    ),
  );
  getIt.registerFactory<EvaluationTools>(
    () => EvaluationTools(
      readSujet: getIt<GetEvaluationSujetUseCase>().call,
      create: getIt<CreateEvaluationsUseCase>(),
      update: getIt<UpdateEvaluationUseCase>(),
      days: getIt<CourseDaysReader>().next,
      newId: getIt<IdGenerator>().newId,
      watchSends: getIt<SyncEngine>().addFlushCompleteListener,
    ),
  );
  getIt.registerLazySingleton<CourseTrackingReader>(
    () => CourseTrackingReader(
      courses: getIt<CourseRepository>(),
      evaluations: TrackedEvaluationReader(
        getIt<Database>(),
        academics: getIt<AcademicsLocalDataSource>(),
        classrooms: getIt<ClassroomLocalDataSource>(),
      ),
      academics: getIt<AcademicsLocalDataSource>(),
      ref: getIt<AcademicsRefLocalDataSource>(),
      // Les mêmes classes, dans le même ordre, que l'emploi du temps : une
      // classe garde sa couleur d'un écran à l'autre.
      classes: () => timetable().classes(const {}, mine: true),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );
  getIt.registerFactory<EvaluationsCubit>(
    () => EvaluationsCubit(
      read: getIt<CourseTrackingReader>().read,
      pull: () => getIt<PullCoordinator>().pullSubset(
        SyncAcademicsPullsUseCase.resources,
      ),
      schoolToday: () => SchoolTime.today(DateTime.now()),
      mainResource: kAcademicsCoursResourcePrefix,
      pulls: getIt<PullCompletionBus>().stream,
      watched: const {
        kGradesReferentialResource,
        kAcademicsCoursResourcePrefix,
        kAcademicsEvaluationsResourcePrefix,
        kAcademicsNotesResourcePrefix,
        kAcademicsCotesResourcePrefix,
        kClassroomMembersResource,
      },
    ),
  );
}

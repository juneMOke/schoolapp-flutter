import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/school_closed_day_reader.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:school_app_flutter/features/schedule/data/teacher/teacher_view_memory.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/course_repository.dart';
import 'package:school_app_flutter/features/class_journal/data/online/journal_direction_repository_impl.dart';
import 'package:school_app_flutter/features/class_journal/data/online/journal_read_api.dart';
import 'package:school_app_flutter/features/class_journal/domain/repositories/journal_direction_repository.dart';
import 'package:school_app_flutter/features/class_journal/domain/repositories/journal_repository.dart';
import 'package:school_app_flutter/features/class_journal/domain/usecases/journal_entry_use_cases.dart';
import 'package:school_app_flutter/features/class_journal/domain/usecases/load_journal_sources_use_case.dart';
import 'package:school_app_flutter/features/class_journal/domain/usecases/prefill_journal_use_case.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_ref_local_data_source.dart';
import 'package:school_app_flutter/features/schedule/data/teacher/teacher_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/class_journal/domain/usecases/load_teacher_journal_day_use_case.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_change_source.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_week_cubit.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_teacher_day_cubit.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_teachers_cubit.dart';
import 'package:school_app_flutter/features/course_programme/domain/repositories/programme_repository.dart';
import 'package:school_app_flutter/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_courses_reader.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/services/journal_programmes.dart';
import 'package:school_app_flutter/features/class_journal/data/local/journal_review_dao.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_review_cubit.dart';

/// Le journal de classe, côté écrans : cas d'usage, source de signaux, cubits
/// (en fabrique — jamais singleton). Appelé par [registerClassJournal].
void registerClassJournalPresentation(GetIt getIt) {
  getIt
    ..registerLazySingleton<JournalChangeSource>(
      () => JournalChangeSource(
        bus: getIt<PullCompletionBus>(),
        engine: getIt<SyncEngine>(),
        pull: () async {
          await getIt<PullCoordinator>().pullSubset(
            JournalChangeSource.watchedResources,
          );
        },
      ),
    )
    ..registerFactory(
      () => LoadJournalFormSeedUseCase(
        programme: getIt<ProgrammeRepository>(),
        journal: getIt<JournalRepository>(),
      ),
    )
    ..registerFactory(
      () => LoadJournalChapterUseCase(getIt<ProgrammeRepository>()),
    )
    ..registerFactory(() => SaveJournalEntryUseCase(getIt<JournalRepository>()))
    ..registerFactory(
      () => PrefillJournalUseCase(
        seed: getIt<LoadJournalFormSeedUseCase>(),
        chapter: getIt<LoadJournalChapterUseCase>(),
      ),
    )
    ..registerFactory(
      () => LoadJournalSourcesUseCase(
        schedule: getIt<ScheduleRepository>(),
        courses: getIt<CourseRepository>(),
        journal: getIt<JournalRepository>(),
        programme: getIt<ProgrammeRepository>(),
        // Les mêmes couleurs de classe que l'emploi du temps.
        classOrder: () async => [
          for (final c in await TeacherTimetableReader(
            getIt<Database>(),
            calendar: ClassCalendarReader(
              getIt<Database>(),
              schoolId: () => getIt<CurrentUserContext>().schoolId,
            ),
            uid: () => getIt<CurrentUserContext>().uid,
          ).classes(const {}, mine: true))
            c.id,
        ],
        lessons: () async => JournalProgrammes.of(
          await getIt<TeacherCoursesReader>().read(
            today: SchoolTime.today(DateTime.now()),
          ),
        ),
        evaluationRequiredFrom: () async => DateTime.tryParse(
          await getIt<AcademicsRefLocalDataSource>()
                  .getJournalEvaluationRequiredFrom(
                    ownerUid: getIt<CurrentUserContext>().uid,
                  ) ??
              '',
        ),
      ),
    )
    ..registerFactory(
      () => JournalReviewCubit(
        dao: getIt<JournalReviewDao>(),
        currentUser: getIt<CurrentUserContext>(),
        push: () => getIt<SyncEngine>().flush(),
        source: getIt<JournalChangeSource>(),
      ),
    )
    ..registerFactory(
      () => JournalWeekCubit(
        load: getIt<LoadJournalSourcesUseCase>().call,
        prefill: getIt<PrefillJournalUseCase>(),
        save: getIt<SaveJournalEntryUseCase>(),
        source: getIt<JournalChangeSource>(),
        closedDayOf: SchoolClosedDayReader(
          getIt<Database>(),
          schoolId: () => getIt<CurrentUserContext>().schoolId,
        ).closingOf,
      ),
    );

  // ── La direction : lecture en ligne ──
  getIt
    ..registerLazySingleton<JournalDirectionRepository>(
      () => JournalDirectionRepositoryImpl(
        api: JournalReadApi(getIt<Dio>()),
        extras: getIt<Map<String, dynamic>>(),
      ),
    )
    ..registerFactory(
      () => JournalTeachersCubit(
        getIt<JournalDirectionRepository>(),
        memory: TeacherViewMemory(
          getIt<FlutterSecureStorage>(),
          schoolId: () => getIt<CurrentUserContext>().schoolId,
        ),
      ),
    )
    ..registerFactoryParam<JournalTeacherDayCubit, String, DateTime?>(
      (teacherId, date) => JournalTeacherDayCubit(
        initialDate: date,
        load: LoadTeacherJournalDayUseCase(
          teacherId: teacherId,
          direction: getIt<JournalDirectionRepository>(),
          programme: getIt<ProgrammeRepository>(),
        ),
      ),
    );
}

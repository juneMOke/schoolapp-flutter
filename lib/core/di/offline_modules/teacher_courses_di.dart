import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_metier_pull_handlers.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/cours_eviction.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/per_cours_keyset_puller.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_programme_pull_writer.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_dto.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_pull_handlers.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_sync_api.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/course_programme/data/local/programme_blobs.dart';
import 'package:school_app_flutter/features/course_programme/domain/repositories/chapitre_children_repository.dart';
import 'package:school_app_flutter/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/school_closed_day_reader.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/chapter_sheet_reader.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/lesson_gesture_outbox.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_chapter_dao.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_lesson_dao.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_courses_reader.dart';
import 'package:school_app_flutter/features/teacher_courses/data/repositories/teacher_courses_repository_impl.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_chapter_outbox_handlers.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/repositories/teacher_courses_repository.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/teacher_courses_change_source.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/chapter_cubit.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/teacher_courses_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Cours ▸ Mes cours v2 : les programmes de l'enseignant, lus sur la tablette.
/// Appelé APRÈS les modules du programme et du journal, dont il lit les
/// lignes.
void registerTeacherCourses(GetIt getIt) {
  getIt
    ..registerLazySingleton<TeacherProgrammePullWriter>(
      () => TeacherProgrammePullWriter(getIt<Database>()),
    )
    ..registerLazySingleton<TeacherProgrammeSyncApi>(
      () => TeacherProgrammeSyncApi(
        getIt<Dio>(),
        extras: getIt<Map<String, dynamic>>(),
      ),
    );
  getIt
    ..registerLazySingleton<TeacherChapterDao>(
      () => TeacherChapterDao(
        db: getIt<Database>(),
        blobs: getIt<ProgrammeBlobs>(),
      ),
    )
    ..registerLazySingleton<TeacherLessonDao>(
      () => TeacherLessonDao(getIt<Database>()),
    )
    ..registerLazySingleton<TeacherCoursesReader>(
      () => TeacherCoursesReader(
        getIt<Database>(),
        uid: () => getIt<CurrentUserContext>().uid,
      ),
    )
    ..registerLazySingleton<TeacherCoursesRepository>(
      () => TeacherCoursesRepositoryImpl(
        reader: getIt<TeacherCoursesReader>(),
        dao: getIt<TeacherChapterDao>(),
        lessons: getIt<TeacherLessonDao>(),
        sheets: ChapterSheetReader(
          getIt<Database>(),
          uid: () => getIt<CurrentUserContext>().uid,
        ),
        resources: getIt<ChapitreChildrenRepository>(),
        timetable: (yearId) =>
            getIt<ScheduleRepository>().getMyTimetable(yearId),
        closedDays: SchoolClosedDayReader(
          getIt<Database>(),
          schoolId: () => getIt<CurrentUserContext>().schoolId,
        ).closedDays,
        currentUser: getIt<CurrentUserContext>(),
        newId: () => getIt<IdGenerator>().newId(),
        syncEngine: getIt<SyncEngine>(),
      ),
    )
    ..registerLazySingleton<TeacherCoursesChangeSource>(
      () => TeacherCoursesChangeSource(
        bus: getIt<PullCompletionBus>(),
        engine: getIt<SyncEngine>(),
        pull: () async {
          await getIt<PullCoordinator>().pullSubset(
            TeacherCoursesChangeSource.watchedResources,
          );
        },
      ),
    )
    ..registerFactory(
      () => TeacherCoursesCubit(
        repository: getIt<TeacherCoursesRepository>(),
        source: getIt<TeacherCoursesChangeSource>(),
        newId: () => getIt<IdGenerator>().newId(),
      ),
    );
  getIt.registerFactoryParam<ChapterCubit, String, String>(
    (courseId, chapterId) => ChapterCubit(
      repository: getIt<TeacherCoursesRepository>(),
      children: getIt<ChapitreChildrenRepository>(),
      source: getIt<TeacherCoursesChangeSource>(),
      courseId: courseId,
      chapterId: chapterId,
      newId: () => getIt<IdGenerator>().newId(),
    ),
  );
  final api = getIt<TeacherProgrammeSyncApi>();
  final writer = getIt<TeacherProgrammePullWriter>();
  final currentUser = getIt<CurrentUserContext>();
  getIt<SyncEngine>()
    ..registerHandler(
      TeacherChapterOutboxHandler(
        api: api,
        dao: getIt<TeacherChapterDao>(),
        currentUser: currentUser,
      ),
    )
    ..registerHandler(
      PreparationOutboxHandler(
        api: api,
        dao: getIt<TeacherChapterDao>(),
        currentUser: currentUser,
      ),
    );
  for (final gesture in LessonGesture.values) {
    getIt<SyncEngine>().registerHandler(
      LessonGestureOutboxHandler(
        gesture,
        lessons: getIt<TeacherLessonDao>(),
        api: api,
        dao: getIt<TeacherChapterDao>(),
        currentUser: currentUser,
      ),
    );
  }
  final runner = KeysetPullRunner(getIt<SyncMetaDao>());

  // Un cours réaffecté emporte le suivi de ses leçons. Le programme, lui, est
  // relu en entier à la descente suivante.
  for (final (prefix, table) in [
    (kLeconSuivisResourcePrefix, TeacherProgrammeTables.suivi),
    (kObjectifsAtteintsResourcePrefix, TeacherProgrammeTables.atteint),
  ]) {
    getIt<CoursEviction>().register(
      cursorPrefix: prefix,
      evict: (coursId) => getIt<Database>().delete(
        table,
        where: 'cours_id = ?',
        whereArgs: [coursId],
      ),
    );
  }

  getIt<PullCoordinator>()
    ..registerHandler(
      TeacherProgrammesPullHandler(
        api: api,
        writer: writer,
        meta: getIt<SyncMetaDao>(),
        currentUser: currentUser,
      ),
    )
    ..registerHandler(
      TeacherOwnedPullHandler<PreparationDto>(
        resource: kPreparationsResource,
        runner: runner,
        currentUser: currentUser,
        fetch: (cursor) =>
            api.pullPreparations(cursor, TeacherOwnedPullHandler.pageLimit),
        apply: (items, owner, nowMs) =>
            writer.applyPreparations(items, ownerUid: owner, nowMs: nowMs),
      ),
    )
    ..registerHandler(
      TeacherOwnedPullHandler<LeconVersionDto>(
        resource: kLeconVersionsResource,
        runner: runner,
        currentUser: currentUser,
        fetch: (cursor) =>
            api.pullVersions(cursor, TeacherOwnedPullHandler.pageLimit),
        apply: (items, owner, nowMs) =>
            writer.applyVersions(items, ownerUid: owner, nowMs: nowMs),
      ),
    )
    ..registerHandler(
      CoursScopedPullHandler(
        resource: kLeconSuivisResourcePrefix,
        requiredPermissions: const [Perm.academicsCourseRead],
        pull: () => getIt<PerCoursKeysetPuller>().pull<LeconSuiviDto>(
          resourcePrefix: kLeconSuivisResourcePrefix,
          fetchPage: (coursId, cursor) => api.pullSuivis(
            coursId,
            cursor,
            TeacherOwnedPullHandler.pageLimit,
          ),
          apply: (page, syncedAt) =>
              writer.applySuivis(page.items, nowMs: syncedAt),
        ),
      ),
    )
    ..registerHandler(
      CoursScopedPullHandler(
        resource: kObjectifsAtteintsResourcePrefix,
        requiredPermissions: const [Perm.academicsCourseRead],
        pull: () => getIt<PerCoursKeysetPuller>().pull<ObjectifAtteintDto>(
          resourcePrefix: kObjectifsAtteintsResourcePrefix,
          fetchPage: (coursId, cursor) => api.pullAtteints(
            coursId,
            cursor,
            TeacherOwnedPullHandler.pageLimit,
          ),
          apply: (page, syncedAt) =>
              writer.applyAtteints(page.items, nowMs: syncedAt),
        ),
      ),
    );
}

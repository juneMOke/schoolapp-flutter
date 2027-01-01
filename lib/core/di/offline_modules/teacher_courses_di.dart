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
  final api = getIt<TeacherProgrammeSyncApi>();
  final writer = getIt<TeacherProgrammePullWriter>();
  final currentUser = getIt<CurrentUserContext>();
  final runner = KeysetPullRunner(getIt<SyncMetaDao>());

  // Un cours réaffecté emporte le suivi de ses leçons. Le programme, lui, est
  // relu en entier à la descente suivante.
  getIt<CoursEviction>().register(
    cursorPrefix: kLeconSuivisResourcePrefix,
    evict: (coursId) => getIt<Database>().delete(
      TeacherProgrammeTables.suivi,
      where: 'cours_id = ?',
      whereArgs: [coursId],
    ),
  );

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
    );
}

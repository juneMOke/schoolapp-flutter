import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_change_bus.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/data/level_correction_change_bus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/core/offline/tombstone/tombstone_removal_hooks.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_board_dao.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_board_repository_impl.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_past_year_source.dart';
import 'package:school_app_flutter/features/classes/data/dashboard/class_dash_years_impl.dart';
import 'package:school_app_flutter/features/classes/data/datasources/offline/classroom_member_pull_api.dart';
import 'package:school_app_flutter/features/classes/data/datasources/offline/classroom_pull_api.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_homeroom_dao.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_lists_api.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_lists_pending_dao.dart';
import 'package:school_app_flutter/features/classes/data/lists/class_lists_repository_impl.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_api.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_enrollments.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_outbox_handler.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_puller.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_read_dao.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_repository_impl.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_sync_dao.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_write_dao.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board_repository.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_years.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/class_distribution_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/level_movements_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/cubit/classes_dash_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/cubit/class_lists_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/cubit/homeroom_cubit.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_referential_dao.dart';
import 'package:school_app_flutter/features/enrollment_suspension/data/enrollment_suspension_change_bus.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_past_years_reader.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Classes v2 : les mouvements (écriture, envoi, historique) et la lecture
/// commune des trois onglets.
///
/// Enregistré après l'inscription, les classes et la désactivation, dont il
/// lit les tables et écoute les annonces.
void registerClassesV2(GetIt getIt) {
  final requiredAuth = getIt<Map<String, dynamic>>();
  getIt
    ..registerLazySingleton(
      () => ClassroomMovementChangeBus(
        schoolId: () => getIt<CurrentUserContext>().schoolId,
      ),
    )
    ..registerLazySingleton(() => ClassroomMovementApi(getIt<Dio>()))
    ..registerLazySingleton(() => ClassroomMovementReadDao(getIt<Database>()))
    ..registerLazySingleton(() => ClassroomMovementWriteDao(getIt<Database>()))
    ..registerLazySingleton(() => ClassroomMovementSyncDao(getIt<Database>()))
    ..registerLazySingleton(() => ClassesBoardDao(getIt<Database>()))
    ..registerLazySingleton(
      () => ClassesPastYearSource(
        db: getIt<Database>(),
        classrooms: getIt<ClassroomPullApi>(),
        members: getIt<ClassroomMemberPullApi>(),
        requiredAuth: requiredAuth,
      ),
    )
    ..registerLazySingleton<ClassroomMovementRepository>(
      () => ClassroomMovementRepositoryImpl(
        read: getIt<ClassroomMovementReadDao>(),
        write: getIt<ClassroomMovementWriteDao>(),
        bus: getIt<ClassroomMovementChangeBus>(),
        currentUser: getIt<CurrentUserContext>(),
        ids: getIt<IdGenerator>(),
        syncEngine: getIt<SyncEngine>(),
      ),
    )
    ..registerLazySingleton<ClassesBoardRepository>(
      () => ClassesBoardRepositoryImpl(
        dao: getIt<ClassesBoardDao>(),
        past: getIt<ClassesPastYearSource>(),
        movements: getIt<ClassroomMovementChangeBus>(),
        suspensions: getIt<EnrollmentSuspensionChangeBus>(),
        dossiers: getIt<DossierChangeBus>(),
        levels: getIt<LevelCorrectionChangeBus>(),
        pulls: getIt<PullCompletionBus>(),
        currentUser: getIt<CurrentUserContext>(),
      ),
    )
    ..registerFactory(() => ClassesBoardCubit(getIt<ClassesBoardRepository>()))
    ..registerFactory(
      () => ClassDistributionCubit(
        board: getIt<ClassesBoardRepository>(),
        movements: getIt<ClassroomMovementRepository>(),
        verdicts: getIt<ClassroomMovementChangeBus>().verdicts,
      ),
    )
    ..registerFactory(
      () => LevelMovementsCubit(getIt<ClassroomMovementRepository>()),
    )
    ..registerLazySingleton<ClassListsRepository>(
      () => ClassListsRepositoryImpl(
        api: ClassListsApi(getIt<Dio>(), requiredAuth),
        pending: ClassListsPendingDao(getIt<Database>()),
        homeroom: ClassHomeroomDao(getIt<Database>()),
        engine: getIt<SyncEngine>(),
        currentUser: getIt<CurrentUserContext>(),
      ),
    )
    ..registerFactory(ClassListsCubit.new)
    ..registerFactory(() => HomeroomCubit(getIt<ClassListsRepository>()))
    ..registerLazySingleton<ClassDashYears>(
      () => ClassDashYearsImpl(
        years: getIt<RecoveryPastYearsReader>(),
        kept: getIt<ClassesPastYearSource>(),
        boards: getIt<ClassesBoardRepository>(),
      ),
    )
    ..registerFactory(() => ClassesDashCubit(getIt<ClassDashYears>()));

  // Une annulation en attente garde une copie de la ligne qu'elle a retirée ; un
  // autre poste a pu retirer la même entre-temps.
  getIt<TombstoneRemovalHooks>().addMissing(
    'classroom_members',
    (memberId) =>
        getIt<ClassroomMovementSyncDao>().forgetRemovedMember(memberId),
  );
  getIt<PullCoordinator>().registerHandler(
    ClassroomMovementPullHandler(
      api: getIt<ClassroomMovementApi>(),
      runner: KeysetPullRunner(getIt<SyncMetaDao>()),
      sync: getIt<ClassroomMovementSyncDao>(),
      bus: getIt<ClassroomMovementChangeBus>(),
      currentUser: getIt<CurrentUserContext>(),
      currentYear: (schoolId) =>
          getIt<EnrollmentReferentialDao>().findCurrentAcademicYearId(schoolId),
      requiredAuth: requiredAuth,
    ),
  );
  getIt<SyncEngine>().registerHandler(
    ClassroomMovementOutboxHandler(
      api: getIt<ClassroomMovementApi>(),
      read: getIt<ClassroomMovementReadDao>(),
      sync: getIt<ClassroomMovementSyncDao>(),
      enrollments: ClassroomMovementEnrollments(getIt<Database>()).call,
      ids: getIt<IdGenerator>(),
      bus: getIt<ClassroomMovementChangeBus>(),
      currentUser: getIt<CurrentUserContext>(),
      extras: requiredAuth,
    ),
  );
}

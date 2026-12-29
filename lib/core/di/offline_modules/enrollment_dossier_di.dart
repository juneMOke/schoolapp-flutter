import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/report_card_levels_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_change_bus.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_change_signals.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_event_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_save_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/repositories/dossier_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/repositories/dossier_view_loader.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/sync/dossier_event_api.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/sync/dossier_event_pull_handler.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/get_previous_arrears_use_case.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/data/level_correction_change_bus.dart';
import 'package:school_app_flutter/features/enrollment_suspension/data/enrollment_suspension_change_bus.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';
import 'package:school_app_flutter/features/student_photo/data/student_photo_change_bus.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Le dossier d'un élève v2 : lecture locale, enregistrement sur place,
/// descente du journal. Enregistré après les pièces jointes, la photo, la
/// désactivation et la correction de niveau, dont il écoute les bus.
void registerEnrollmentDossier(GetIt getIt) {
  getIt.registerLazySingleton<DossierChangeBus>(DossierChangeBus.new);
  getIt.registerLazySingleton<DossierEventDao>(
    () => DossierEventDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<DossierRepository>(
    () => DossierRepositoryImpl(
      loader: DossierViewLoader(
        detailDao: getIt<EnrollmentReadDao>(),
        readDao: DossierReadDao(getIt<Database>()),
        eventDao: getIt<DossierEventDao>(),
        documentDao: getIt<StudentDocumentDao>(),
        levelsDao: ReportCardLevelsDao(getIt<Database>()),
        finance: getIt<FinanceOfflineRepository>(),
        arrears: getIt.isRegistered<GetPreviousArrearsUseCase>()
            ? getIt<GetPreviousArrearsUseCase>()
            : null,
      ),
      saveDao: DossierSaveDao(getIt<Database>()),
      readDao: getIt<EnrollmentReadDao>(),
      bus: getIt<DossierChangeBus>(),
      signals: DossierChangeSignals(
        enrollmentBuses: [
          getIt<DossierChangeBus>(),
          getIt<EnrollmentSuspensionChangeBus>(),
          // Ids d'inscriptions : la classe demandée change (Changer de classe).
          getIt<LevelCorrectionChangeBus>(),
        ],
        studentBuses: [getIt<StudentPhotoChangeBus>()],
        pullBus: getIt<PullCompletionBus>(),
        engine: getIt<SyncEngine>(),
      ),
      currentUser: getIt<CurrentUserContext>(),
      idGenerator: getIt<IdGenerator>(),
      now: () => DateTime.now().millisecondsSinceEpoch,
      flush: () => getIt<SyncEngine>().flush(),
      pullJournal: () => getIt<PullCoordinator>().pullSubset(const {
        kEnrollmentDossierEventsResource,
      }),
    ),
  );

  // L'écran : lecture et modification, un cubit neuf par ouverture.
  getIt.registerFactory<DossierCubit>(
    () => DossierCubit(getIt<DossierRepository>()),
  );
  getIt.registerFactory<DossierEditCubit>(
    () => DossierEditCubit(getIt<DossierRepository>()),
  );

  getIt<PullCoordinator>().registerHandler(
    DossierEventPullHandler(
      api: DossierEventApi(getIt<Dio>()),
      runner: KeysetPullRunner(getIt<SyncMetaDao>()),
      dao: getIt<DossierEventDao>(),
      bus: getIt<DossierChangeBus>(),
      currentUser: getIt<CurrentUserContext>(),
      extras: getIt<Map<String, dynamic>>(),
    ),
  );
}

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/probe_enrollment_duplicates_use_case.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_duplicate_port.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/repositories/enrollment_draft_discarder_impl.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_draft_discarder.dart';
import 'package:school_app_flutter/features/student_photo/data/local/student_photo_blobs.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_purge_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/data/assistant_draft_writer.dart';
import 'package:school_app_flutter/features/enrollment/wizard/data/returning/returning_candidates_api.dart';
import 'package:school_app_flutter/features/enrollment/wizard/data/returning/returning_candidates_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidates_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_returning_port.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/usecases/enrollment_suspension_use_cases.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';

/// Assistant d'inscription v2 (page 2/3) : la saisie, le brouillon local
/// automatique, la confirmation par l'outbox, et R5 (l'élève désactivé qui
/// revient : sonde en ligne, réactivation v1).
void registerEnrollmentAssistant(GetIt getIt) {
  getIt.registerLazySingleton<AssistantDraftWriter>(
    () => AssistantDraftWriter(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerLazySingleton<EnrollmentDraftDiscarder>(
    () => EnrollmentDraftDiscarderImpl(
      dao: getIt<EnrollmentDraftPurgeDao>(),
      documents: getIt<EncryptedBlobStore>(
        instanceName: AppConstants.studentDocumentsDirectoryName,
      ),
      photos: getIt<StudentPhotoBlobs>(),
    ),
  );
  getIt.registerLazySingleton<ReturningCandidatesRepository>(
    () =>
        ReturningCandidatesRepositoryImpl(ReturningCandidatesApi(getIt<Dio>())),
  );
  getIt.registerLazySingleton<AssistantReturningPort>(
    () => AssistantReturningPort(
      candidates: getIt<ReturningCandidatesRepository>(),
      resolve: getIt<ResolveSuspensionTargetUseCase>(),
      reactivate: getIt<ReactivateStudentsUseCase>(),
      suspension: getIt<LoadEnrollmentSuspensionUseCase>(),
      discarder: getIt<EnrollmentDraftDiscarder>(),
    ),
  );
  getIt.registerLazySingleton<AssistantDuplicatePort>(
    () => AssistantDuplicatePort(
      probe: getIt<ProbeEnrollmentDuplicatesUseCase>(),
      dossier: getIt<DossierRepository>(),
    ),
  );
  getIt.registerFactory<AssistantCubit>(
    () => AssistantCubit(
      repository: getIt<EnrollmentOfflineRepository>(),
      finance: getIt<FinanceOfflineRepository>(),
      writer: getIt<AssistantDraftWriter>(),
      isOnline: getIt<ConnectivityService>().isOnline,
      returning: getIt<AssistantReturningPort>(),
      purgeOldDrafts: getIt<EnrollmentDraftPurgeDao>().purgeDraftsOutsideYear,
    ),
  );
}

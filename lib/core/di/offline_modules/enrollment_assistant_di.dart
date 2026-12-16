import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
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
      purge: getIt<EnrollmentDraftPurgeDao>(),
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

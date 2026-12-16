import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_purge_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/data/assistant_draft_writer.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';

/// Assistant d'inscription v2 (page 2/3) : la saisie, le brouillon local
/// automatique et la confirmation par l'outbox.
void registerEnrollmentAssistant(GetIt getIt) {
  getIt.registerLazySingleton<AssistantDraftWriter>(
    () => AssistantDraftWriter(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerFactory<AssistantCubit>(
    () => AssistantCubit(
      repository: getIt<EnrollmentOfflineRepository>(),
      finance: getIt<FinanceOfflineRepository>(),
      writer: getIt<AssistantDraftWriter>(),
      isOnline: getIt<ConnectivityService>().isOnline,
      purgeOldDrafts: getIt<EnrollmentDraftPurgeDao>().purgeDraftsOutsideYear,
    ),
  );
}

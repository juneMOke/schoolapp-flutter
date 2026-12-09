import 'dart:async';

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_referential_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/finance_local_dao.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/follow_up_outbox_handlers.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/follow_up_pull_handlers.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/payment_promise_dao.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_api.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_change_bus.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_repository_impl.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_mark_dao.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_follow_up_repository.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_settings_reader.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/follow_up/recovery_follow_up_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Le suivi du recouvrement (Recouvrement v3, § 2) : marques « à renvoyer »
/// et promesses de paiement — tables, flux, envoi, dépôt.
///
/// Enregistré après l'inscription et les finances : le geste attend
/// l'inscription de l'élève (sonde `EnrollmentReadDao`), et l'état d'une
/// marque se juge sur les créances locales.
void registerRecouvrementFollowUp(GetIt getIt) {
  getIt.registerLazySingleton<RecoveryFollowUpChangeBus>(
    RecoveryFollowUpChangeBus.new,
  );
  getIt.registerLazySingleton<RecoveryMarkDao>(
    () => RecoveryMarkDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<PaymentPromiseDao>(
    () => PaymentPromiseDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<RecoveryFollowUpApi>(
    () => RecoveryFollowUpApi(getIt<Dio>()),
  );
  getIt.registerLazySingleton<RecoveryFollowUpRepository>(
    () => RecoveryFollowUpRepositoryImpl(
      marks: getIt<RecoveryMarkDao>(),
      promises: getIt<PaymentPromiseDao>(),
      positions:
          ({
            required String academicYearId,
            required List<String> feeCodes,
            required String today,
          }) => getIt<FinanceLocalDao>().getRecoveryPositions(
            academicYearId: academicYearId,
            feeCodes: feeCodes,
            today: today,
          ),
      bus: getIt<RecoveryFollowUpChangeBus>(),
      currentUser: getIt<CurrentUserContext>(),
      ids: getIt<IdGenerator>(),
      kick: () => unawaited(getIt<SyncEngine>().flush()),
    ),
  );

  getIt.registerFactory<RecoveryFollowUpCubit>(
    () => RecoveryFollowUpCubit(
      getIt<RecoveryFollowUpRepository>(),
      settings: getIt.isRegistered<RecoverySettingsReader>()
          ? getIt<RecoverySettingsReader>()
          : null,
    ),
  );

  Future<String?> currentYear(String schoolId) =>
      getIt<EnrollmentReferentialDao>().findCurrentAcademicYearId(schoolId);
  final pulls = getIt<PullCoordinator>();
  pulls.registerHandler(
    FollowUpPullHandler.marks(
      api: getIt<RecoveryFollowUpApi>(),
      dao: getIt<RecoveryMarkDao>(),
      runner: KeysetPullRunner(getIt<SyncMetaDao>()),
      bus: getIt<RecoveryFollowUpChangeBus>(),
      currentUser: getIt<CurrentUserContext>(),
      currentYear: currentYear,
      extras: getIt<Map<String, dynamic>>(),
    ),
  );
  pulls.registerHandler(
    FollowUpPullHandler.promises(
      api: getIt<RecoveryFollowUpApi>(),
      dao: getIt<PaymentPromiseDao>(),
      runner: KeysetPullRunner(getIt<SyncMetaDao>()),
      bus: getIt<RecoveryFollowUpChangeBus>(),
      currentUser: getIt<CurrentUserContext>(),
      currentYear: currentYear,
      extras: getIt<Map<String, dynamic>>(),
    ),
  );

  final engine = getIt<SyncEngine>();
  engine.registerHandler(
    RecoveryMarkOutboxHandler(
      dao: getIt<RecoveryMarkDao>(),
      api: getIt<RecoveryFollowUpApi>(),
      dependency: (s, y) =>
          getIt<EnrollmentReadDao>().studentEnrollmentDependency(s, y),
      bus: getIt<RecoveryFollowUpChangeBus>(),
      currentUser: getIt<CurrentUserContext>(),
      extras: getIt<Map<String, dynamic>>(),
    ),
  );
  engine.registerHandler(
    PaymentPromiseOutboxHandler(
      dao: getIt<PaymentPromiseDao>(),
      api: getIt<RecoveryFollowUpApi>(),
      dependency: (s, y) =>
          getIt<EnrollmentReadDao>().studentEnrollmentDependency(s, y),
      bus: getIt<RecoveryFollowUpChangeBus>(),
      currentUser: getIt<CurrentUserContext>(),
      extras: getIt<Map<String, dynamic>>(),
    ),
  );
}

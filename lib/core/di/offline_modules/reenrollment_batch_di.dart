import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/enrollment_outcome_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/enrollment_outcome_outbox_handler.dart';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_api.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_outbox_handler.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_repository.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Réinscription par classe (R23) : le lot hors ligne et son envoi.
void registerReenrollmentBatch(GetIt getIt) {
  // Un seul canal de changements, partagé par le dépôt (écriture) et le
  // handler (lot tranché) : la liste se relit dans les deux cas.
  final changes = StreamController<void>.broadcast();
  getIt.registerLazySingleton<ReenrollmentBatchDao>(
    () => ReenrollmentBatchDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<ReenrollmentBatchApi>(
    () => ReenrollmentBatchApi(getIt<Dio>()),
  );
  getIt.registerLazySingleton<ReenrollmentBatchRepository>(
    () => ReenrollmentBatchRepositoryImpl(
      dao: getIt<ReenrollmentBatchDao>(),
      ids: getIt<IdGenerator>(),
      currentUser: getIt<CurrentUserContext>(),
      now: systemClock,
      changes: changes,
      syncEngine: getIt<SyncEngine>(),
      outcomeDao: EnrollmentOutcomeDao(getIt<Database>()),
    ),
  );
  getIt.registerFactory<RecordEnrollmentOutcomesUseCase>(
    () => RecordEnrollmentOutcomesUseCase(getIt<ReenrollmentBatchRepository>()),
  );
  getIt.registerFactory<ReenrollClassUseCase>(
    () => ReenrollClassUseCase(getIt<ReenrollmentBatchRepository>()),
  );
  getIt<SyncEngine>().registerHandler(
    ReenrollmentBatchOutboxHandler(
      api: getIt<ReenrollmentBatchApi>(),
      dao: getIt<ReenrollmentBatchDao>(),
      currentUser: getIt<CurrentUserContext>(),
      extras: getIt<Map<String, dynamic>>(),
      changes: changes,
    ),
  );
  getIt<SyncEngine>().registerHandler(
    EnrollmentOutcomeOutboxHandler(
      dio: getIt<Dio>(),
      dao: EnrollmentOutcomeDao(getIt<Database>()),
      currentUser: getIt<CurrentUserContext>(),
      extras: getIt<Map<String, dynamic>>(),
      changes: changes,
    ),
  );
}

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_document_dao.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_attendance_document_repository_impl.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_document_api.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_document_outbox_handler.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_pull_handlers.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_attendance_document_repository.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_attendance_repository.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_document_use_cases.dart';

/// La pièce jointe d'une justification : son flux, son envoi après le
/// pointage, ses gestes. Ses octets partagent le magasin des pièces du
/// personnel. Appelé par `registerStaffOffline`, après les deux.
void registerStaffAttendanceDocuments(GetIt getIt) {
  final store = getIt<EncryptedBlobStore>(
    instanceName: AppConstants.staffDocumentsDirectoryName,
  );
  getIt.registerLazySingleton<StaffAttendanceDocumentApi>(
    () => StaffAttendanceDocumentApi(getIt<Dio>()),
  );
  getIt.registerLazySingleton<StaffAttendanceDocumentRepository>(
    () => StaffAttendanceDocumentRepositoryImpl(
      dao: getIt<StaffAttendanceDocumentDao>(),
      api: getIt<StaffAttendanceDocumentApi>(),
      store: store,
      runner: KeysetPullRunner(getIt<SyncMetaDao>()),
      currentUser: getIt<CurrentUserContext>(),
      ids: getIt<IdGenerator>(),
      extras: getIt<Map<String, dynamic>>(),
      syncEngine: getIt<SyncEngine>(),
    ),
  );
  final repository = getIt<StaffAttendanceDocumentRepository>();
  getIt.registerFactory<LoadStaffAttendanceDocumentUseCase>(
    () => LoadStaffAttendanceDocumentUseCase(repository),
  );
  getIt.registerFactory<HoldStaffAttendanceDocumentUseCase>(
    () => HoldStaffAttendanceDocumentUseCase(repository),
  );
  getIt.registerFactory<RestoreStaffAttendanceDocumentUseCase>(
    () => RestoreStaffAttendanceDocumentUseCase(repository),
  );
  getIt.registerFactory<AttachStaffAttendanceDocumentUseCase>(
    () => AttachStaffAttendanceDocumentUseCase(repository),
  );
  getIt.registerFactory<ResendStaffAttendanceDocumentUseCase>(
    () => ResendStaffAttendanceDocumentUseCase(repository),
  );
  getIt.registerFactory<RemoveStaffAttendanceDocumentUseCase>(
    () => RemoveStaffAttendanceDocumentUseCase(repository),
  );
  getIt.registerFactory<OpenStaffAttendanceDocumentUseCase>(
    () => OpenStaffAttendanceDocumentUseCase(repository),
  );

  getIt<PullCoordinator>().registerHandler(
    StaffPullHandler.of(kStaffAttendanceDocumentsResource, const [
      Perm.hrAttendanceRead,
    ], repository.sync),
  );
  getIt<SyncEngine>().registerHandler(
    StaffAttendanceDocumentOutboxHandler(
      api: getIt<StaffAttendanceDocumentApi>(),
      dao: getIt<StaffAttendanceDocumentDao>(),
      records: getIt<StaffAttendanceDao>(),
      store: store,
      currentUser: getIt<CurrentUserContext>(),
      extras: getIt<Map<String, dynamic>>(),
    ),
  );
}

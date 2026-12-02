import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/report_card_levels_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_pull_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_puller.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_key_service.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/platform_blob_files.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_api.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_outbox_handlers.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/student_document_repository.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/student_document_use_cases.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/student_documents_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Pièces jointes du dossier d'un élève (R10) : leur magasin chiffré, leur
/// écriture hors ligne, leur envoi multipart après le dossier. Appelé après
/// l'inscription hors ligne, dont il lit la sonde de dépendance.
void registerStudentDocuments(GetIt getIt) {
  getIt.registerLazySingleton<EncryptedBlobStore>(
    instanceName: AppConstants.studentDocumentsDirectoryName,
    () => EncryptedBlobStore(
      directoryName: AppConstants.studentDocumentsDirectoryName,
      files: platformBlobFiles(AppConstants.studentDocumentsDirectoryName),
      keyService: BlobKeyService(
        getIt<FlutterSecureStorage>(),
        storageKey: AppConstants.studentDocumentsKeyStorageKey,
      ),
    ),
  );
  EncryptedBlobStore store() => getIt<EncryptedBlobStore>(
    instanceName: AppConstants.studentDocumentsDirectoryName,
  );
  getIt.registerLazySingleton<StudentDocumentDao>(
    () => StudentDocumentDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<StudentDocumentApi>(
    () => StudentDocumentApi(getIt<Dio>()),
  );
  getIt.registerLazySingleton<StudentDocumentRepository>(
    () => StudentDocumentRepositoryImpl(
      dao: getIt<StudentDocumentDao>(),
      levels: ReportCardLevelsDao(getIt<Database>()),
      store: store(),
      currentUser: getIt<CurrentUserContext>(),
      ids: getIt<IdGenerator>(),
      syncEngine: getIt<SyncEngine>(),
    ),
  );
  getIt.registerFactory<LoadStudentDocumentsUseCase>(
    () => LoadStudentDocumentsUseCase(getIt<StudentDocumentRepository>()),
  );
  getIt.registerFactory<AddStudentDocumentUseCase>(
    () => AddStudentDocumentUseCase(getIt<StudentDocumentRepository>()),
  );
  getIt.registerFactory<LoadReportCardLevelsUseCase>(
    () => LoadReportCardLevelsUseCase(getIt<StudentDocumentRepository>()),
  );
  getIt.registerFactory<RemoveStudentDocumentUseCase>(
    () => RemoveStudentDocumentUseCase(getIt<StudentDocumentRepository>()),
  );
  getIt.registerFactory<ReadStudentDocumentBytesUseCase>(
    () => ReadStudentDocumentBytesUseCase(getIt<StudentDocumentRepository>()),
  );
  getIt.registerFactory<StudentDocumentsCubit>(
    () => StudentDocumentsCubit(
      load: getIt<LoadStudentDocumentsUseCase>(),
      add: getIt<AddStudentDocumentUseCase>(),
      remove: getIt<RemoveStudentDocumentUseCase>(),
      levels: getIt<LoadReportCardLevelsUseCase>(),
    ),
  );
  // Les pièces du serveur, toutes années : « Déjà au dossier » (v2).
  getIt<PullCoordinator>().registerHandler(
    StudentDocumentPullHandler(
      StudentDocumentPuller(
        dio: getIt<Dio>(),
        runner: KeysetPullRunner(getIt<SyncMetaDao>()),
        dao: StudentDocumentPullDao(getIt<Database>()),
        store: store(),
        currentUser: getIt<CurrentUserContext>(),
        requiredAuth: getIt<Map<String, dynamic>>(),
      ),
    ),
  );
  getIt<SyncEngine>()
    ..registerHandler(
      StudentDocumentUploadHandler(
        api: getIt<StudentDocumentApi>(),
        dao: getIt<StudentDocumentDao>(),
        store: store(),
        dependency: (studentId, academicYearId) => getIt<EnrollmentReadDao>()
            .studentEnrollmentDependency(studentId, academicYearId),
        currentUser: getIt<CurrentUserContext>(),
        extras: getIt<Map<String, dynamic>>(),
      ),
    )
    ..registerHandler(
      StudentDocumentDeleteHandler(
        api: getIt<StudentDocumentApi>(),
        dao: getIt<StudentDocumentDao>(),
        store: store(),
        currentUser: getIt<CurrentUserContext>(),
        extras: getIt<Map<String, dynamic>>(),
      ),
    );
}

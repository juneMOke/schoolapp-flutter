/// Les paiements de la Paie v2 et les arriérés créés à la main : leurs tables,
/// le magasin des preuves, leurs envois et leurs cas d'usage.
library;

import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_key_service.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/platform_blob_files.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_disbursement_dao.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_settings_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/manual_arrear_outbox_handlers.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_api.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_declaration_handler.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_documents_impl.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_refusal_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_step_handlers.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_proof_blobs.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_proof_sender.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_receipts_impl.dart';
import 'package:school_app_flutter/features/payroll/data/repositories/manual_arrear_repository_impl.dart';
import 'package:school_app_flutter/features/payroll/data/repositories/payroll_online_settings_repository_impl.dart';
import 'package:school_app_flutter/features/payroll/data/repositories/payroll_payment_repository_impl.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_cancellation_outbox_handler.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_sync_api.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_documents.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/manual_arrear_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/book/payroll_book_cubit.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_member_dao.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_local_writer.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_member_gate.dart';
import 'package:school_app_flutter/features/payroll/data/settings/payroll_settings_history_api.dart';
import 'package:school_app_flutter/features/payroll/data/settings/payroll_settings_history_repository_impl.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_settings_history_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_settings_history_use_cases.dart';
import 'package:sqflite_common/sqlite_api.dart';

void registerPayrollPaymentStorage(GetIt getIt) {
  getIt
    ..registerLazySingleton<PayrollPaymentLocal>(
      () => PayrollPaymentLocal(getIt<Database>()),
    )
    ..registerLazySingleton<PayrollPaymentRefusalDao>(
      () => PayrollPaymentRefusalDao(getIt<Database>()),
    )
    ..registerLazySingleton<PayrollPaymentApi>(
      () => PayrollPaymentApi(getIt<Dio>()),
    )
    ..registerLazySingleton<EncryptedBlobStore>(
      instanceName: AppConstants.payrollProofsDirectoryName,
      () => EncryptedBlobStore(
        directoryName: AppConstants.payrollProofsDirectoryName,
        files: platformBlobFiles(AppConstants.payrollProofsDirectoryName),
        keyService: BlobKeyService(
          getIt<FlutterSecureStorage>(),
          storageKey: AppConstants.payrollProofsKeyStorageKey,
        ),
      ),
    )
    ..registerLazySingleton<PayrollProofBlobs>(
      () => PayrollProofBlobs(
        getIt<EncryptedBlobStore>(
          instanceName: AppConstants.payrollProofsDirectoryName,
        ),
      ),
    );
}

/// Dix remontées. Leur ordre est tenu par les handlers eux-mêmes (contrat §8).
void registerPayrollPaymentPushes(GetIt getIt) {
  final engine = getIt<SyncEngine>();
  final db = getIt<Database>();
  final local = getIt<PayrollPaymentLocal>();
  final api = getIt<PayrollPaymentApi>();
  final refusals = getIt<PayrollPaymentRefusalDao>();
  final disbursements = getIt<PayrollDisbursementDao>();
  final outbox = OutboxDao(db);
  final user = getIt<CurrentUserContext>();
  final extras = getIt<Map<String, dynamic>>();
  final proofs = PayrollProofSender(db, getIt<PayrollProofBlobs>());
  engine
    ..registerHandler(
      PayrollPaymentDraftHandler(
        api: api,
        payments: local.payments,
        refusals: refusals,
        disbursements: disbursements,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
    )
    ..registerHandler(
      PayrollPaymentGestureHandler(
        api: api,
        payments: local.payments,
        refusals: refusals,
        disbursements: disbursements,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
    )
    ..registerHandler(
      PayrollPaymentDeclarationHandler(
        proofs: proofs,
        api: api,
        payments: local.payments,
        refusals: refusals,
        disbursements: disbursements,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
    )
    ..registerHandler(
      PayrollPaymentProofHandler(
        proofs: proofs,
        api: api,
        payments: local.payments,
        refusals: refusals,
        disbursements: disbursements,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
    )
    ..registerHandler(
      PayrollPaymentDisbursementHandler(
        api: api,
        payments: local.payments,
        refusals: refusals,
        disbursements: disbursements,
        outbox: outbox,
        currentUser: user,
        extras: extras,
        members: StaffMemberGate(getIt<StaffMemberDao>()),
      ),
    )
    ..registerHandler(
      PayrollCancellationOutboxHandler.manualDisbursement(
        store: local.money.manualCancellations,
        sender: getIt<PayrollSyncApi>().cancelDisbursement,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
    )
    ..registerHandler(
      ManualArrearProofHandler(
        proofs: proofs,
        api: api,
        arrears: local.arrears,
        db: db,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
    )
    ..registerHandler(
      ManualArrearGestureHandler(
        api: api,
        arrears: local.arrears,
        db: db,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
    );
  for (final declares in [false, true]) {
    engine.registerHandler(
      ManualArrearSendHandler(
        declares: declares,
        proofs: proofs,
        api: api,
        arrears: local.arrears,
        db: db,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
    );
  }
}

void registerPayrollPaymentDomain(GetIt getIt) {
  StaffLocalWriter writer() => StaffLocalWriter(
    currentUser: getIt<CurrentUserContext>(),
    syncEngine: getIt<SyncEngine>(),
  );
  getIt
    ..registerLazySingleton<PayrollPaymentRepository>(
      () => PayrollPaymentRepositoryImpl(
        local: getIt<PayrollPaymentLocal>(),
        writer: writer(),
        blobs: getIt<PayrollProofBlobs>(),
        api: getIt<PayrollPaymentApi>(),
        extras: getIt<Map<String, dynamic>>(),
        ids: getIt<IdGenerator>(),
      ),
    )
    ..registerLazySingleton<ManualArrearRepository>(
      () => ManualArrearRepositoryImpl(
        arrears: getIt<PayrollPaymentLocal>().arrears,
        writer: writer(),
        blobs: getIt<PayrollProofBlobs>(),
        api: getIt<PayrollPaymentApi>(),
        extras: getIt<Map<String, dynamic>>(),
        ids: getIt<IdGenerator>(),
      ),
    )
    ..registerLazySingleton<PayrollOnlineSettingsRepository>(
      () => PayrollOnlineSettingsRepositoryImpl(
        api: getIt<PayrollSyncApi>(),
        dao: getIt<PayrollSettingsDao>(),
        writer: writer(),
        extras: getIt<Map<String, dynamic>>(),
      ),
    )
    ..registerLazySingleton<PayrollSettingsHistoryApi>(
      () => PayrollSettingsHistoryApi(getIt<Dio>()),
    )
    ..registerLazySingleton<PayrollSettingsHistoryRepository>(
      () => PayrollSettingsHistoryRepositoryImpl(
        api: getIt<PayrollSettingsHistoryApi>(),
        connectivity: getIt<ConnectivityService>(),
        requiredAuth: getIt<Map<String, dynamic>>(),
      ),
    )
    ..registerLazySingleton<PayrollReceipts>(
      () => PayrollReceiptsImpl(getIt<Database>(), getIt<SyncEngine>()),
    );
  getIt.registerLazySingleton<PayrollPaymentDocuments>(
    () => PayrollPaymentDocumentsImpl(
      getIt<Dio>(),
      getIt<Map<String, dynamic>>(),
    ),
  );
  PayrollPaymentRepository payments() => getIt<PayrollPaymentRepository>();
  ManualArrearRepository arrears() => getIt<ManualArrearRepository>();
  getIt
    ..registerFactory(() => LoadPayrollPaymentsUseCase(payments()))
    ..registerFactory(() => SavePayrollPaymentDraftUseCase(payments()))
    ..registerFactory(() => RecordPayrollPaymentGestureUseCase(payments()))
    ..registerFactory(() => DeclarePayrollPaymentUseCase(payments()))
    ..registerFactory(() => DisbursePayrollPaymentUseCase(payments()))
    ..registerFactory(() => ReattachPayrollDisbursementsUseCase(payments()))
    ..registerFactory(() => AddPayrollPaymentProofUseCase(payments()))
    ..registerFactory(() => OpenPayrollPaymentProofUseCase(payments()))
    ..registerFactory(() => CancelManualArrearDisbursementUseCase(payments()))
    ..registerFactory(() => SendManualArrearUseCase(arrears()))
    ..registerFactory(() => RecordManualArrearGestureUseCase(arrears()))
    ..registerFactory(() => AddManualArrearProofUseCase(arrears()))
    ..registerFactory(() => OpenManualArrearProofUseCase(arrears()))
    ..registerFactory(
      () => PayrollBookCubit(
        load: getIt<LoadPayrollPaymentsUseCase>(),
        gesture: getIt<RecordManualArrearGestureUseCase>(),
        proof: getIt<OpenManualArrearProofUseCase>(),
        receipts: getIt<PayrollReceipts>(),
      ),
    )
    ..registerFactory(
      () => GetPayrollSettingsVersionsUseCase(
        getIt<PayrollSettingsHistoryRepository>(),
      ),
    )
    ..registerFactory(
      () => SavePayrollSettingsOnlineUseCase(
        getIt<PayrollOnlineSettingsRepository>(),
      ),
    );
}

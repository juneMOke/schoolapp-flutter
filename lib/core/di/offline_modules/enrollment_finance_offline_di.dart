import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_purge_dao.dart';
import 'package:school_app_flutter/core/auth/current_permissions.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/di/offline_modules/receipt_book_di.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/local/fee_item_sync_dao.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_book_qr_signer.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment_repository.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_book_pull_handler.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_book_replenisher.dart';
import 'package:school_app_flutter/features/student_photo/data/local/student_photo_blobs.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/repositories/student_remap_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/student_remap_repository.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/former_student_source_reader.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_past_years_reader.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_settings_reader.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/guardian_probe_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/repositories/guardian_probe_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/guardian_probe_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/probe_guardian_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/repositories/previous_arrears_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/previous_arrears_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/get_previous_arrears_use_case.dart';
import 'package:school_app_flutter/core/money/cash_register_lock.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_deduction_type_dao.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_settings_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_settings_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_document_type_dao.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_catalog_dao.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/tablet_key_store.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/fees/local/fee_code_section_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_type_dao.dart';
import 'package:school_app_flutter/features/configuration/data/datasources/provisioning_remote_data_source.dart';
import 'package:school_app_flutter/features/configuration/data/repositories/fee_code_section_cache_repository_impl.dart';
import 'package:school_app_flutter/features/configuration/domain/repositories/fee_code_section_cache_repository.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/coordinator_payments_sync.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/auth/data/services/auth_session_manager.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_ack_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_duplicate_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_reconciliation_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_referential_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_reduction_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/repositories/reduction_grant_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/reduction_grant_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/reduction_selection_cubit.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_seed_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/parent_search_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/pre_enrollments_school_guard.dart';
import 'package:school_app_flutter/features/school/data/local/school_logo_cache_dao.dart';
import 'package:school_app_flutter/features/school/data/school_logo_band_loader.dart';
import 'package:school_app_flutter/features/school/data/school_logo_fetcher.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/repositories/enrollment_offline_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/repositories/enrollment_pull_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_outbox_handler.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_pull_api.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_pull_handler.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_api.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_pull_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/finalize_draft_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/get_draft_detail_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/get_local_enrollment_detail_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/get_local_enrollments_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/get_pre_enrollment_use_case.dart';
import 'package:school_app_flutter/features/documents/data/local/provisional_ticket_dao.dart';
import 'package:school_app_flutter/features/documents/data/repositories/provisional_ticket_repository_impl.dart';
import 'package:school_app_flutter/features/documents/domain/repositories/provisional_ticket_repository.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/build_provisional_ticket_use_case.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/ticket_print_trace_use_cases.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/documents_local_dossier_cubit.dart';
import 'package:school_app_flutter/features/documents/data/local/editique_cache_dao.dart';
import 'package:school_app_flutter/features/documents/domain/cache/editique_cache_entitlement.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/list_cached_documents_use_case.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_eligibility_cubit.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/get_reenrollment_candidate_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/is_student_known_to_server_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/probe_enrollment_duplicates_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/probe_reenrollment_dossier_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/save_draft_address_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/save_draft_guardians_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/save_draft_identity_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/save_draft_previous_academic_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/save_draft_target_academic_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/search_local_enrollments_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/search_parents_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/seed_draft_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/start_draft_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/sync_enrollment_pulls_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_local_list_bloc.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_offline_bloc.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/parent_search_bloc.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/payment_anomaly_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/finance_local_dao.dart';
import 'package:school_app_flutter/features/finance/offline/presentation/bloc/payment_anomalies_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/data/repositories/finance_offline_repository_impl.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/finance_sync_api.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/payment_outbox_handler.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_exchange_rates_use_case.dart';
import 'package:school_app_flutter/features/configuration/domain/usecases/refresh_fee_section_titles_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_fee_section_titles_use_case.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/fee_section_titles_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/save_exchange_rate_use_case.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/exchange_rate_settings_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/exchange_rates_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_local_payments_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_local_student_charges_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_fee_charge_aggregates_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_fee_charge_positions_by_level_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/count_pending_payments_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_recovery_positions_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_fee_codes_for_year_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_fee_natures_for_year_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_fee_tariffs_for_level_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/has_fee_grid_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/initialize_charges_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_payer_suggestions_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/record_counter_payment_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/record_payment_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/search_payers_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/presentation/bloc/finance_offline_bloc.dart';
import 'package:school_app_flutter/features/finance/offline/presentation/bloc/payer_search_bloc.dart';
// Facturation — redirection des lectures online → local-first (Stratégie C).
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/finance/data/datasources/payments_remote_data_source.dart';
import 'package:school_app_flutter/features/finance/data/datasources/student_charges_remote_data_source.dart';
import 'package:school_app_flutter/features/finance/data/repositories/payments_repository_impl.dart';
import 'package:school_app_flutter/features/finance/data/repositories/student_charges_repository_impl.dart';
import 'package:school_app_flutter/features/finance/domain/repositories/payments_repository.dart';
import 'package:school_app_flutter/features/finance/domain/repositories/student_charges_repository.dart';
import 'package:school_app_flutter/features/finance/offline/data/repositories/payments_offline_first_repository.dart';
import 'package:school_app_flutter/features/finance/offline/data/repositories/student_charges_offline_first_repository.dart';
import 'package:school_app_flutter/features/finance/offline/data/repositories/finance_pull_repository_impl.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_pull_repository.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/sync_finance_pulls_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/finance_ledger_refresher.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/exchange_rate_remote_data_source.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/finance_pull_api.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/finance_pull_handler.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/payment_receipt_lookup_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/finance_payment_write_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/payment_correction_write_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/payment_correction_sync_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/finance_payment_ack_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/payment_correction_outbox_handler.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/receipt_recovery_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/payment_receipt_recovery_outbox_handler.dart';
import 'package:school_app_flutter/features/documents/domain/repositories/editique_repository.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/payment_composer.dart';
import 'package:school_app_flutter/features/finance/offline/data/repositories/payment_correction_repository_impl.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/payment_correction_repository.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/correct_payment_use_case.dart';
import 'package:school_app_flutter/core/money/cash_closure_reader.dart';
import 'package:school_app_flutter/features/finance/offline/domain/receipt_book/receipt_book_flag_reader.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/load_payment_correction_origin_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/preview_payment_cancel_cash_use_case.dart';
import 'package:school_app_flutter/features/finance/domain/usecases/get_student_charges_usecase.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/search_payment_correction_targets_use_case.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_target_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/data/receipt/cancelled_receipt_recorder.dart';
import 'package:school_app_flutter/features/finance/offline/data/receipt/payment_receipt_resolver_impl.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_receipt_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/receipt_number_watch_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/ticket_print_status_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_ledger_freshness_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/refresh_ledger_before_collection_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/watch_ledger_revalidation_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/presentation/bloc/ledger_freshness_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/presentation/bloc/ledger_revalidation_cubit.dart';
import 'package:school_app_flutter/features/documents/data/local/cancellation_ticket_dao.dart';
import 'package:school_app_flutter/features/documents/data/local/ticket_print_queue_dao.dart';
import 'package:school_app_flutter/features/documents/data/repositories/cancellation_ticket_repository_impl.dart';
import 'package:school_app_flutter/features/documents/data/repositories/ticket_print_queue_repository_impl.dart';
import 'package:school_app_flutter/features/documents/domain/repositories/cancellation_ticket_repository.dart';
import 'package:school_app_flutter/features/documents/domain/repositories/ticket_print_queue_repository.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/build_cancellation_ticket_use_case.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/ticket_print_queue_use_cases.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/ticket_print_queue_cubit.dart';

/// DI de la branche offline A (Inscription + Facturation).
///
/// Appelé par `registerOfflineModules()` (offline_injection.dart) : enregistre
/// les DataSources locales (DAO), les APIs Retrofit de synchro, les repositories
/// offline-first, les usecases/BLoCs, et branche les 2 handlers d'outbox
/// (ENROLLMENT, PAYMENT) sur le `SyncEngine` du socle.
void registerEnrollmentFinanceOffline(GetIt getIt) {
  // ── DAO locaux (sqflite) ────────────────────────────────────────────────────
  // Inscription : DAO séparés par responsabilité (lecture / draft / ack / ref).
  getIt.registerLazySingleton<EnrollmentReadDao>(
    () => EnrollmentReadDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<EnrollmentDraftDao>(
    () => EnrollmentDraftDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<EnrollmentDraftPurgeDao>(
    () => EnrollmentDraftPurgeDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<EnrollmentAckDao>(
    () => EnrollmentAckDao(getIt<Database>()),
  );
  // DAO de pull Inscription : découpés par discipline d'écriture — référentiel
  // (bundle full), viviers seed RE/PRE (cohorte + préinscriptions + lectures),
  // réconciliation (delta UPDATE-only + snapshots hydratants).
  // ── Logo de l'école (v47) : le cache d'octets, son tirage conditionnel et
  // le chargeur qui en sort une bande pour le ticket.
  //
  // Le tirage est enregistré ICI plutôt que dans un module `school` parce que
  // c'est le pull référentiel qui le déclenche, et que les empreintes vivent
  // sur `ref_school`. Le seam qui les relie est déclaré plus bas.
  getIt.registerLazySingleton<SchoolLogoCacheDao>(
    () => SchoolLogoCacheDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<SchoolLogoFetcher>(
    () => SchoolLogoFetcher(
      dio: getIt<Dio>(),
      cache: getIt<SchoolLogoCacheDao>(),
    ),
  );
  getIt.registerLazySingleton<SchoolLogoBandLoader>(
    () => SchoolLogoBandLoader(getIt<SchoolLogoCacheDao>()),
  );

  getIt.registerLazySingleton<StudentRemapRepository>(
    () => StudentRemapRepositoryImpl(
      getIt<Database>(),
      syncEngine: getIt<SyncEngine>(),
      photoBlobs: getIt.isRegistered<StudentPhotoBlobs>()
          ? getIt<StudentPhotoBlobs>()
          : null,
    ),
  );
  getIt.registerLazySingleton<FormerStudentSourceReader>(
    () => getIt<EnrollmentReferentialDao>(),
  );
  getIt.registerLazySingleton<ReceiptBookFlagReader>(
    () => getIt<EnrollmentReferentialDao>(),
  );
  getIt.registerLazySingleton<RecoverySettingsReader>(
    () => getIt<EnrollmentReferentialDao>(),
  );
  getIt.registerLazySingleton<RecoveryPastYearsReader>(
    () => getIt<EnrollmentReferentialDao>(),
  );
  getIt.registerLazySingleton<EnrollmentReferentialDao>(
    () => EnrollmentReferentialDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<EnrollmentSeedDao>(
    () => EnrollmentSeedDao(getIt<Database>()),
  );
  // Octrois de réduction (ADR-021 V1). Le CATALOGUE, lui, appartient à la
  // Facturation : il est lu par un seam plutôt qu'un import direct, comme la
  // grille tarifaire et le catalogue boutique au pull (invariant I-4).
  getIt.registerLazySingleton<EnrollmentReductionDao>(
    () => EnrollmentReductionDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<ReductionGrantRepository>(
    () => ReductionGrantRepositoryImpl(
      dao: getIt<EnrollmentReductionDao>(),
      readGrantable: (schoolId) =>
          getIt<FinanceLocalDao>().grantableReductionsForSchool(schoolId),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );
  getIt.registerFactory<ReductionSelectionCubit>(
    () => ReductionSelectionCubit(getIt<ReductionGrantRepository>()),
  );

  getIt.registerLazySingleton<EnrollmentReconciliationDao>(
    () => EnrollmentReconciliationDao(getIt<Database>()),
  );
  // ── Ce qu'une ouverture de session décide du vivier de préinscriptions ──
  // `ref_pre_enrollments` n'a pas de colonne `school_id` : une tablette
  // réaffectée continuait de proposer les candidats de l'établissement
  // précédent. La garde efface le vivier ET rembobine le flux — jamais l'un
  // sans l'autre, cette table étant la seule source d'amorçage d'un brouillon.
  getIt.registerLazySingleton<PreEnrollmentsSchoolGuard>(
    () => PreEnrollmentsSchoolGuard(
      seedDao: getIt<EnrollmentSeedDao>(),
      syncMetaDao: getIt<SyncMetaDao>(),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );
  // Recherche de tuteur existant (popin "Rechercher un parent", étape
  // Tuteurs) : lecture seule, DAO dédié (nouvelle responsabilité).
  getIt.registerLazySingleton<ParentSearchDao>(
    () => ParentSearchDao(getIt<Database>()),
  );
  // Sonde de doublon d'inscription (popin de l'étape 1, Première inscription) :
  // lecture seule, projection au strict nécessaire, DAO dédié — sa discipline
  // de lecture n'est pas celle des listes (cf. DOUBLON_INSCRIPTION_PLAN.md §5).
  getIt.registerLazySingleton<EnrollmentDuplicateDao>(
    () => EnrollmentDuplicateDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<FinanceLocalDao>(
    () => FinanceLocalDao(getIt<Database>(), getIt<IdGenerator>()),
  );

  // Titres de sections de frais (GF-0) — cache d'AFFICHAGE, lu par les écrans
  // qui nomment un frais, écrit par le pull et par l'écran de nommage.
  //
  // Le DAO vit dans `core/` et non dans une feature parce qu'il a deux rives qui
  // ne se connaissent pas : Configuration le remplit, Finance le lit, et aucune
  // des deux n'importe l'autre. Même placement qu'`ExchangeRateDao`.
  getIt.registerLazySingleton<FeeCodeSectionDao>(
    () => FeeCodeSectionDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<FeeCodeSectionCacheRepository>(
    () => FeeCodeSectionCacheRepositoryImpl(
      remote: getIt<ProvisioningRemoteDataSource>(),
      dao: getIt<FeeCodeSectionDao>(),
      currentUser: getIt<CurrentUserContext>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  // ── APIs Retrofit de synchro ────────────────────────────────────────────────
  getIt.registerLazySingleton<EnrollmentSyncApi>(
    () => EnrollmentSyncApi(getIt<Dio>()),
  );
  getIt.registerLazySingleton<EnrollmentPullApi>(
    () => EnrollmentPullApi(getIt<Dio>()),
  );
  getIt.registerLazySingleton<FinanceSyncApi>(
    () => FinanceSyncApi(getIt<Dio>()),
  );
  getIt.registerLazySingleton<FinancePullApi>(
    () => FinancePullApi(getIt<Dio>()),
  );

  // ── Repositories offline-first ──────────────────────────────────────────────
  getIt.registerLazySingleton<EnrollmentOfflineRepository>(
    () => EnrollmentOfflineRepositoryImpl(
      readDao: getIt<EnrollmentReadDao>(),
      draftDao: getIt<EnrollmentDraftDao>(),
      seedDao: getIt<EnrollmentSeedDao>(),
      parentSearchDao: getIt<ParentSearchDao>(),
      duplicateDao: getIt<EnrollmentDuplicateDao>(),
      idGenerator: getIt<IdGenerator>(),
      syncEngine: getIt<SyncEngine>(),
      currentUser: getIt<CurrentUserContext>(),
      batchDao: ReenrollmentBatchDao(getIt<Database>()),
    ),
  );
  getIt.registerLazySingleton<FinanceOfflineRepository>(
    () => FinanceOfflineRepositoryImpl(
      dao: getIt<FinanceLocalDao>(),
      idGenerator: getIt<IdGenerator>(),
      syncEngine: getIt<SyncEngine>(),
      currentUser: getIt<CurrentUserContext>(),
      // Caissier et appareil stampés sur la ligne de paiement : le ticket
      // provisoire est une projection de `payments` (ADR-012 D-3/RG-012-11).
      authorDirectory: getIt<AuthSessionManager>(),
      deviceIdentity: getIt<DeviceIdentityService>(),
      // La tablette enregistrée pour le carnet (FAC-01) : ses plages
      // portent son id.
      enrolledDeviceId: _enrolledDeviceId,
      // Poser un taux passe par le SERVEUR : le pull remplace la table en bloc,
      // et un taux resté local disparaîtrait au premier cycle.
      rates: getIt<ExchangeRateRemoteDataSource>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );

  // Correction d'un versement (Annuler / Corriger) : même composition que
  // l'encaissement, parce que le remplaçant EST un encaissement.
  getIt.registerLazySingleton<PaymentCorrectionRepository>(
    () => PaymentCorrectionRepositoryImpl(
      dao: PaymentCorrectionWriteDao(
        getIt<Database>(),
        FinancePaymentWriteDao(getIt<Database>()),
      ),
      composer: PaymentComposer(
        idGenerator: getIt<IdGenerator>(),
        currentUser: getIt<CurrentUserContext>(),
        authorDirectory: getIt<AuthSessionManager>(),
        deviceIdentity: getIt<DeviceIdentityService>(),
      ),
      idGenerator: getIt<IdGenerator>(),
      syncEngine: getIt<SyncEngine>(),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );

  // ── Facturation : redirection des LECTURES online → local-first (Strat. C) ──
  // Les BLoCs/widgets online restent inchangés ; on REMPLACE la liaison des
  // repositories consommés par leurs usecases (`StudentChargesRepository` /
  // `PaymentsRepository`, enregistrés en amont dans injection.dart) par des
  // impls offline-first : lecture du grand-livre LOCAL (reste composé, FRONT §5)
  // + rafraîchissement ciblé best-effort (§6 step 2). Admin/create délégués à
  // l'online. `unregister` sûr : lazy singletons pas encore résolus à ce stade.
  // Enregistré plutôt qu'instancié dans la fermeture ci-dessous : c'est ce qui
  // le rend adressable, donc éprouvable sur le conteneur RÉEL
  // (`offline_core_wiring_test.dart`). Une fermeture anonyme aurait le même
  // effet et aucune preuve — le défaut le plus cher de ce chantier a été une
  // garde écrite, testée, et jamais branchée.
  getIt.registerLazySingleton<CoordinatorPaymentsSync>(
    () => CoordinatorPaymentsSync(getIt<PullCoordinator>()),
  );
  getIt.registerLazySingleton<FinanceLedgerRefresher>(
    () => FinanceLedgerRefresher(
      api: getIt<FinancePullApi>(),
      dao: getIt<FinanceLocalDao>(),
      syncMetaDao: getIt<SyncMetaDao>(),
      connectivity: getIt<ConnectivityService>(),
      credentialsProbe: getIt<AuthSessionManager>(),
      extras: getIt<Map<String, dynamic>>(),
      // Le contrat n'a pas d'endpoint paiements scopé élève : la fraîcheur de
      // l'historique (et donc du « total payé » affiché) passe par le cycle
      // GLOBAL des paiements.
      //
      // ⚠️ Et parce qu'il est global, il passe par le COORDINATEUR — jamais en
      // direct sur le repository. C'était la treizième porte dérobée du lot F6 :
      // l'exemption accordée à Finance visait `finance_ledger:<studentId>`, dont
      // la clé est dynamique par élève ; celui-ci porte la clé de plan
      // `finance.payments` et un handler enregistré comme les autres. Appelé en
      // direct, il échappait à l'autorité du plan (F5), au filtre de droits et à
      // la diffusion sur le bus.
      //
      // Résolution paresseuse : les handlers sont enregistrés plus bas dans ce
      // même fichier, et `FinancePullRepository` juste après ce bloc.
      syncPayments: () => getIt<CoordinatorPaymentsSync>()(),
    ),
  );
  getIt.registerLazySingleton<ExchangeRateRemoteDataSource>(
    () => ExchangeRateRemoteDataSource(getIt<Dio>()),
  );
  getIt.registerLazySingleton<FinancePullRepository>(
    () => FinancePullRepositoryImpl(
      api: getIt<FinancePullApi>(),
      dao: getIt<FinanceLocalDao>(),
      syncMetaDao: getIt<SyncMetaDao>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
      rates: getIt<ExchangeRateRemoteDataSource>(),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );
  if (getIt.isRegistered<StudentChargesRepository>()) {
    getIt.unregister<StudentChargesRepository>();
  }
  getIt.registerLazySingleton<StudentChargesRepository>(
    () => StudentChargesOfflineFirstRepository(
      dao: getIt<FinanceLocalDao>(),
      refresh: getIt<FinanceLedgerRefresher>().refresh,
      online: StudentChargesRepositoryImpl(
        remoteDataSource: getIt<StudentChargesRemoteDataSource>(),
        requiredAuth: getIt<Map<String, dynamic>>(),
      ),
    ),
  );
  if (getIt.isRegistered<PaymentsRepository>()) {
    getIt.unregister<PaymentsRepository>();
  }
  getIt.registerLazySingleton<PaymentsRepository>(
    () => PaymentsOfflineFirstRepository(
      dao: getIt<FinanceLocalDao>(),
      receipts: getIt<PaymentReceiptResolver>(),
      refresh: getIt<FinanceLedgerRefresher>().refresh,
      online: PaymentsRepositoryImpl(
        remoteDataSource: getIt<PaymentsRemoteDataSource>(),
        requiredAuth: getIt<Map<String, dynamic>>(),
      ),
    ),
  );
  // Pulls Inscription (référentiel / cohorte / préinscriptions / delta). La
  // grille tarifaire du bundle référentiel est déléguée à la Facturation, et le
  // catalogue boutique à la caisse, via deux seams étroits (même précédent que
  // le gate PAYMENT ci-dessous).
  getIt.registerLazySingleton<EnrollmentPullRepository>(
    () => EnrollmentPullRepositoryImpl(
      api: getIt<EnrollmentPullApi>(),
      referentialDao: getIt<EnrollmentReferentialDao>(),
      seedDao: getIt<EnrollmentSeedDao>(),
      reconciliationDao: getIt<EnrollmentReconciliationDao>(),
      replaceTariffs: (tariffs, academicYearIds) => getIt<FinanceLocalDao>()
          .replaceTariffsForYears(tariffs, academicYearIds: academicYearIds),
      // Finances v2 · frais et échéances : le bloc `feeItems[]` du bundle.
      replaceFeeItems: (items, academicYearIds) => FeeItemSyncDao(
        getIt<Database>(),
      ).replaceForYears(items, academicYearIds: academicYearIds),
      // Même seam, même raison : le bundle porte le catalogue de la caisse, et
      // `enrollment` n'a rien à savoir de la boutique. Le `schoolId` est résolu
      // à l'appel et non à l'enregistrement — la DI offline est montée AVANT
      // l'authentification, l'école n'est pas encore connue ici.
      // Le logo : deux variantes, chacune alignée sur l'empreinte que le lot
      // annonce. `null` veut dire « cette école n'a pas de logo » et retire la
      // ligne du cache — une école qui retire son sceau cesserait sinon de
      // l'imprimer seulement à la réinstallation.
      //
      // Le `schoolId` est résolu À L'APPEL, comme pour la boutique juste en
      // dessous : la DI offline est montée AVANT l'authentification.
      //
      // ⚠️ Les échecs sont avalés ici ET gardés côté appelant. Un logo qui ne
      // descend pas ne doit pas faire échouer un cycle qui transporte la grille
      // tarifaire et l'année courante.
      syncSchoolLogo: (thermalSha, displaySha) async {
        final schoolId = getIt<CurrentUserContext>().schoolId ?? '';
        if (schoolId.isEmpty) return;
        final fetcher = getIt<SchoolLogoFetcher>();
        await fetcher.ensureFresh(
          schoolId: schoolId,
          variant: SchoolLogoVariant.thermal,
          targetSha: thermalSha,
        );
        await fetcher.ensureFresh(
          schoolId: schoolId,
          variant: SchoolLogoVariant.display,
          targetSha: displaySha,
        );
      },
      replaceBoutiqueArticles: (articles, academicYearIds) =>
          getIt<BoutiqueCatalogDao>().replaceArticlesForYears(
            articles,
            schoolId: getIt<CurrentUserContext>().schoolId ?? '',
            academicYearIds: academicYearIds,
          ),
      // Troisième seam, et le seul scopé par ÉCOLE : le barème de réductions
      // descend à la racine du bundle, sans année. Le `schoolId` est ici
      // **résolu par le repository** et passé en argument, plutôt que relu dans
      // la closure comme ci-dessus — une seule résolution, celle que le pull a
      // déjà faite, donc aucun risque que la purge et l'insertion tombent sur
      // deux écoles différentes si le contexte bascule pendant le cycle.
      replaceReductionCatalog: (types, lines, schoolId) =>
          getIt<FinanceLocalDao>().replaceReductionCatalogForSchool(
            types,
            lines,
            schoolId: schoolId,
          ),
      // Quatrième seam, scopé ÉCOLE lui aussi : les titres de sections
      // descendent à la racine du bundle, et l'école est celle que le pull a
      // résolue — même raison que le barème, ci-dessus.
      replaceFeeCodeSections: (sections, schoolId) => getIt<FinanceLocalDao>()
          .replaceFeeSectionsForSchool(sections, schoolId: schoolId),
      // Cinquième seam, scopé ÉCOLE : les types de dépense descendent à la
      // racine du bundle, et `enrollment` n'importe pas le module Dépenses.
      replaceExpenseTypes: (types, schoolId) =>
          getIt<ExpenseTypeDao>().replaceForSchool(types, schoolId: schoolId),
      // Sixième seam, scopé ÉCOLE : les pièces du dossier RH descendent à la
      // racine du bundle, et `enrollment` n'importe pas le module RH.
      replaceStaffDocumentTypes: (types, schoolId) =>
          getIt<StaffDocumentTypeDao>().replaceForSchool(
            types,
            schoolId: schoolId,
          ),
      // Septième seam, scopé ÉCOLE : les réglages du Pointage RH.
      applyStaffAttendanceSettings: (settings, schoolId) =>
          getIt<StaffAttendanceSettingsDao>().applySeed(
            settings,
            schoolId: schoolId,
            nowMs: DateTime.now().millisecondsSinceEpoch,
          ),
      // Huitième seam, scopé ÉCOLE : les réglages de la Paie RH.
      applyPayrollSettings: (settings, schoolId) async {
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        await getIt<PayrollSettingsDao>().applySeed(
          settings,
          schoolId: schoolId,
          nowMs: nowMs,
        );
        // À part : les réglages en file ne doivent pas retenir le catalogue.
        final types = settings.deductionTypes;
        if (types == null) return;
        await getIt<PayrollDeductionTypeDao>().applySeed(
          types,
          schoolId: schoolId,
          nowMs: nowMs,
        );
      },
      syncMetaDao: getIt<SyncMetaDao>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );

  // ── Usecases ────────────────────────────────────────────────────────────────
  getIt.registerFactory<GetLocalEnrollmentsUseCase>(
    () => GetLocalEnrollmentsUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerFactory<GetLocalEnrollmentDetailUseCase>(
    () => GetLocalEnrollmentDetailUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerLazySingleton<PreviousArrearsRepository>(
    () => PreviousArrearsRepositoryImpl(getIt<EnrollmentSeedDao>()),
  );
  getIt.registerFactory<GetPreviousArrearsUseCase>(
    () => GetPreviousArrearsUseCase(getIt<PreviousArrearsRepository>()),
  );
  getIt.registerLazySingleton<GuardianProbeRepository>(
    () => GuardianProbeRepositoryImpl(GuardianProbeDao(getIt<Database>())),
  );
  getIt.registerFactory<ProbeGuardianUseCase>(
    () => ProbeGuardianUseCase(getIt<GuardianProbeRepository>()),
  );
  getIt.registerFactory<SearchLocalEnrollmentsUseCase>(
    () => SearchLocalEnrollmentsUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  // Wizard offline-first : brouillon local persisté (M1).
  getIt.registerFactory<StartDraftUseCase>(
    () => StartDraftUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerFactory<SeedDraftUseCase>(
    () => SeedDraftUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  // Seed RE/PRE depuis le local (cohorte N-1 / préinscriptions).
  getIt.registerFactory<GetReenrollmentCandidateUseCase>(
    () => GetReenrollmentCandidateUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerFactory<ProbeReenrollmentDossierUseCase>(
    () => ProbeReenrollmentDossierUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  // Garde d'éditique : le serveur connaît-il déjà cet élève ? Lue par le module
  // documents (pièces scopées élève), d'où sa place ici plutôt qu'en DI online.
  getIt.registerFactory<IsStudentKnownToServerUseCase>(
    () => IsStudentKnownToServerUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  // Sonde de doublon : « cet enfant est-il déjà dans nos bases ? », posée après
  // l'étape Identité d'une Première inscription. Jamais bloquante.
  getIt.registerFactory<ProbeEnrollmentDuplicatesUseCase>(
    () =>
        ProbeEnrollmentDuplicatesUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  // ── Anomalies d'encaissement (ADR-012 D-5, amendé) ─────────────────────────
  // Hors de l'outbox et hors de la pastille de synchro : une anomalie survit à
  // la synchro réussie qui l'a révélée, et ne s'éteint que sur accusé explicite.
  getIt.registerLazySingleton<PaymentAnomalyDao>(
    () => PaymentAnomalyDao(getIt<Database>()),
  );
  // `registerFactory`, comme TOUS les BLoCs du projet (règle non-négociable #2)
  // et comme `SyncStatusCubit` : l'instance unique app-lifetime est tenue par
  // `main.dart`, qui la fournit à l'arbre par `.value`. Un lazySingleton en DI
  // survivrait à un `getIt.reset()` de test et interdirait toute instance
  // isolée.
  getIt.registerFactory<PaymentAnomaliesCubit>(
    () => PaymentAnomaliesCubit(
      getIt<PaymentAnomalyDao>(),
      currentUser: getIt<CurrentUserContext>(),
      syncEngine: getIt<SyncEngine>(),
    ),
  );

  // ── Éditique : ticket provisoire (ADR-012 D-3) ─────────────────────────────
  // Lectures dédiées + composition 100 % locale : aucun appel réseau, c'est
  // toute la raison d'être du ticket.
  getIt.registerLazySingleton<ProvisionalTicketDao>(
    () => ProvisionalTicketDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<ProvisionalTicketRepository>(
    () => ProvisionalTicketRepositoryImpl(
      dao: getIt<ProvisionalTicketDao>(),
      // Le solde vient du domaine Facturation, seul détenteur de la sémantique
      // money-grade du reste à payer — jamais recomposé ici.
      finance: getIt<FinanceOfflineRepository>(),
      receipts: getIt<PaymentReceiptResolver>(),
      // Résolu à la construction (lazy) : le carnet s'enregistre dans ce
      // module ; sans lui, le ticket sort sans QR signé.
      signedQr: getIt.isRegistered<TabletEnrollmentRepository>()
          ? ReceiptBookQrSigner(
              getIt<ReceiptBookFlagReader>(),
              getIt<TabletEnrollmentRepository>(),
            )
          : null,
    ),
  );
  getIt.registerFactory<TicketPrintedAtUseCase>(
    () => TicketPrintedAtUseCase(getIt<ProvisionalTicketRepository>()),
  );
  getIt.registerFactory<MarkTicketPrintedUseCase>(
    () => MarkTicketPrintedUseCase(getIt<ProvisionalTicketRepository>()),
  );
  getIt.registerFactory<BuildProvisionalTicketUseCase>(
    () => BuildProvisionalTicketUseCase(getIt<ProvisionalTicketRepository>()),
  );
  // Continuité des tickets RC : le ticket d'annulation (lot B) et la file des
  // tickets à imprimer (lot D).
  getIt.registerLazySingleton<CancellationTicketRepository>(
    () => CancellationTicketRepositoryImpl(
      tickets: getIt<ProvisionalTicketDao>(),
      cancellations: CancellationTicketDao(getIt<Database>()),
      receipts: getIt<PaymentReceiptResolver>(),
    ),
  );
  getIt.registerFactory<BuildCancellationTicketUseCase>(
    () => BuildCancellationTicketUseCase(getIt<CancellationTicketRepository>()),
  );
  getIt.registerLazySingleton<TicketPrintQueueRepository>(
    () => TicketPrintQueueRepositoryImpl(
      queue: TicketPrintQueueDao(getIt<Database>()),
      tickets: getIt<ProvisionalTicketDao>(),
      receipts: getIt<PaymentReceiptResolver>(),
      recoveries: ReceiptRecoveryDao(getIt<Database>()),
      flush: () => getIt<SyncEngine>().flush(),
    ),
  );
  getIt.registerFactory<ListPendingTicketJobsUseCase>(
    () => ListPendingTicketJobsUseCase(getIt<TicketPrintQueueRepository>()),
  );
  getIt.registerFactory<MarkTicketJobPrintedUseCase>(
    () => MarkTicketJobPrintedUseCase(getIt<TicketPrintQueueRepository>()),
  );
  getIt.registerFactory<RecordTicketJobProblemUseCase>(
    () => RecordTicketJobProblemUseCase(getIt<TicketPrintQueueRepository>()),
  );
  getIt.registerFactory<MarkCancellationTicketPrintedUseCase>(
    () => MarkCancellationTicketPrintedUseCase(
      getIt<TicketPrintQueueRepository>(),
    ),
  );
  getIt.registerFactory<RetryTicketReceiptUseCase>(
    () => RetryTicketReceiptUseCase(getIt<TicketPrintQueueRepository>()),
  );
  // Factory : la page et le bandeau ont chacun le leur.
  getIt.registerFactory<TicketPrintQueueCubit>(
    () => TicketPrintQueueCubit(
      getIt<ListPendingTicketJobsUseCase>(),
      getIt<RetryTicketReceiptUseCase>(),
    ),
  );

  getIt.registerFactory<EditiqueEligibilityCubit>(
    () => EditiqueEligibilityCubit(getIt<IsStudentKnownToServerUseCase>()),
  );
  // Ce que la tablette sait du dossier : axe de synchro, pièces déjà scellées,
  // et — depuis L3.5 — celles dont elle détient réellement les octets, seule
  // source de ce qui est consultable hors ligne.
  getIt.registerFactory<DocumentsLocalDossierCubit>(
    () => DocumentsLocalDossierCubit(
      getIt<GetLocalEnrollmentDetailUseCase>(),
      getIt<ListCachedDocumentsUseCase>(),
    ),
  );
  getIt.registerFactory<GetPreEnrollmentUseCase>(
    () => GetPreEnrollmentUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  // Hydratation au montage des scopes : une seule dépendance, le coordinateur
  // (ADR-015 F6). Gardes, ordre, permissions et diffusion sont partis dans le
  // socle ; ces use cases ne portent plus que la liste des ressources dont leur
  // écran a besoin. Résolution paresseuse du `PullCoordinator` : les handlers
  // sont enregistrés en bas de cette fonction, bien après ces deux lignes.
  getIt.registerFactory<SyncEnrollmentPullsUseCase>(
    () => SyncEnrollmentPullsUseCase(getIt<PullCoordinator>()),
  );
  getIt.registerFactory<SyncFinancePullsUseCase>(
    () => SyncFinancePullsUseCase(getIt<PullCoordinator>()),
  );
  getIt.registerFactory<SaveDraftIdentityUseCase>(
    () => SaveDraftIdentityUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerFactory<SaveDraftAddressUseCase>(
    () => SaveDraftAddressUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerFactory<SaveDraftPreviousAcademicUseCase>(
    () =>
        SaveDraftPreviousAcademicUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerFactory<SaveDraftTargetAcademicUseCase>(
    () => SaveDraftTargetAcademicUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerFactory<SaveDraftGuardiansUseCase>(
    () => SaveDraftGuardiansUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerFactory<SearchParentsUseCase>(
    () => SearchParentsUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerFactory<GetDraftDetailUseCase>(
    () => GetDraftDetailUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerFactory<FinalizeDraftUseCase>(
    () => FinalizeDraftUseCase(getIt<EnrollmentOfflineRepository>()),
  );
  getIt.registerFactory<RecordPaymentUseCase>(
    () => RecordPaymentUseCase(
      getIt<FinanceOfflineRepository>(),
      lock: _cashRegisterLock(),
    ),
  );
  // Guichet v2 (Finances v2 §2) : compose le versement depuis les frais cochés,
  // puis l'écrit par le chemin v1 (mêmes gardes, même reçu, même outbox).
  getIt.registerFactory<RecordCounterPaymentUseCase>(
    () => RecordCounterPaymentUseCase(getIt<RecordPaymentUseCase>()),
  );
  getIt.registerFactory<CorrectPaymentUseCase>(
    () => CorrectPaymentUseCase(
      getIt<PaymentCorrectionRepository>(),
      lock: _cashRegisterLock(),
    ),
  );
  getIt.registerFactory<LoadPaymentCorrectionOriginUseCase>(
    () => LoadPaymentCorrectionOriginUseCase(
      getIt<PaymentCorrectionRepository>(),
    ),
  );
  // Résolu à l'appel : la Trésorerie, qui tient les clôtures, s'enregistre
  // après ce module (comme pour les dépenses déclarées).
  getIt.registerFactory<PreviewPaymentCancelCashUseCase>(
    () => PreviewPaymentCancelCashUseCase(
      getIt<PaymentCorrectionRepository>(),
      // Sans `treasury.read`, le flux des clôtures ne descend pas : une
      // table vide dirait « rien n'est clos » à tort.
      getIt.isRegistered<CashClosureReader>() && _seesCashClosures()
          ? getIt<CashClosureReader>()
          : null,
    ),
  );
  getIt.registerFactory<SearchPaymentCorrectionTargetsUseCase>(
    () => SearchPaymentCorrectionTargetsUseCase(
      getIt<PaymentCorrectionRepository>(),
    ),
  );
  getIt.registerFactory<PaymentCorrectionTargetCubit>(
    () => PaymentCorrectionTargetCubit(
      getIt<SearchPaymentCorrectionTargetsUseCase>(),
      getIt<GetStudentChargesByAcademicYearUseCase>(),
    ),
  );
  // Factory : le geste vit et meurt avec sa modale ou sa page.
  getIt.registerFactory<PaymentCorrectionCubit>(
    () => PaymentCorrectionCubit(getIt<CorrectPaymentUseCase>()),
  );
  getIt.registerFactory<GetPayerSuggestionsUseCase>(
    () => GetPayerSuggestionsUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<SearchPayersUseCase>(
    () => SearchPayersUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<GetLocalStudentChargesUseCase>(
    () => GetLocalStudentChargesUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<GetLocalPaymentsUseCase>(
    () => GetLocalPaymentsUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<GetExchangeRatesUseCase>(
    () => GetExchangeRatesUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<SaveExchangeRateUseCase>(
    () => SaveExchangeRateUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<GetFeeSectionTitlesUseCase>(
    () => GetFeeSectionTitlesUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<RefreshFeeSectionTitlesUseCase>(
    () =>
        RefreshFeeSectionTitlesUseCase(getIt<FeeCodeSectionCacheRepository>()),
  );
  getIt.registerFactory<FeeSectionTitlesCubit>(
    () => FeeSectionTitlesCubit(
      getTitles: getIt<GetFeeSectionTitlesUseCase>(),
      // ⚠️ **Pas un `PullHandler`, et ce n'est pas un raccourci.**
      // `/finance/fee-codes` n'est pas un flux de synchro : il n'est pas dans
      // l'énumération serveur, donc il n'a pas de clé de plan. Sous un plan
      // valide, `PullCoordinator` saute tout handler hors plan
      // (`outOfPlan`) — le catalogue ne serait JAMAIS descendu. Et lui
      // fabriquer une clé produirait exactement le défaut que
      // `sync_plan_keys.dart` existe à prévenir : une clé jamais présente au
      // plan.
      refreshTitles: getIt<RefreshFeeSectionTitlesUseCase>(),
    ),
  );
  getIt.registerFactory<ExchangeRatesCubit>(
    () => ExchangeRatesCubit(
      getIt<GetExchangeRatesUseCase>(),
      // Le pull des taux part au montage du scope Finance, donc APRÈS la
      // première lecture : sans ce réveil, la bascule de devise n'apparaît
      // jamais sur l'écran qui vient de s'ouvrir.
      pullBus: getIt.isRegistered<PullCompletionBus>()
          ? getIt<PullCompletionBus>()
          : null,
    ),
  );
  getIt.registerFactory<ExchangeRateSettingsCubit>(
    () => ExchangeRateSettingsCubit(
      getRates: getIt<GetExchangeRatesUseCase>(),
      saveRate: getIt<SaveExchangeRateUseCase>(),
    ),
  );
  getIt.registerFactory<HasFeeGridUseCase>(
    () => HasFeeGridUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<GetFeeTariffsForLevelUseCase>(
    () => GetFeeTariffsForLevelUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<GetFeeChargeAggregatesUseCase>(
    () => GetFeeChargeAggregatesUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<GetFeeCodesForYearUseCase>(
    () => GetFeeCodesForYearUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<GetFeeNaturesForYearUseCase>(
    () => GetFeeNaturesForYearUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<GetFeeChargePositionsByLevelUseCase>(
    () =>
        GetFeeChargePositionsByLevelUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<CountPendingPaymentsUseCase>(
    () => CountPendingPaymentsUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<GetRecoveryPositionsUseCase>(
    () => GetRecoveryPositionsUseCase(getIt<FinanceOfflineRepository>()),
  );

  getIt.registerFactory<InitializeChargesUseCase>(
    () => InitializeChargesUseCase(getIt<FinanceOfflineRepository>()),
  );
  getIt.registerFactory<GetLedgerFreshnessUseCase>(
    () => GetLedgerFreshnessUseCase(getIt<FinanceLedgerRefresher>()),
  );
  getIt.registerFactory<WatchLedgerRevalidationUseCase>(
    () => WatchLedgerRevalidationUseCase(getIt<FinanceLedgerRefresher>()),
  );
  getIt.registerFactory<RefreshLedgerBeforeCollectionUseCase>(
    () => RefreshLedgerBeforeCollectionUseCase(getIt<FinanceLedgerRefresher>()),
  );
  // Reçu d'un versement : ligne locale, puis cache des pièces par
  // `payments.receipt_id`. Deux bases, donc deux DAO — jamais une jointure.
  getIt.registerLazySingleton<PaymentReceiptResolver>(
    () => PaymentReceiptResolverImpl(
      local: PaymentReceiptLookupDao(getIt<Database>()),
      cache: getIt<EditiqueCacheDao>(),
      access: getIt<EditiqueCacheAccess>(),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );

  // ── BLoCs (registerFactory) ─────────────────────────────────────────────────
  // Bloc offline UNIQUE du module Inscription (convergence lecture + brouillon
  // par étape + finalisation + pull).
  getIt.registerFactory<EnrollmentOfflineBloc>(
    () => EnrollmentOfflineBloc(
      getDetail: getIt<GetLocalEnrollmentDetailUseCase>(),
      startDraft: getIt<StartDraftUseCase>(),
      seedDraft: getIt<SeedDraftUseCase>(),
      getReenrollmentCandidate: getIt<GetReenrollmentCandidateUseCase>(),
      probeReenrollment: getIt<ProbeReenrollmentDossierUseCase>(),
      getPreEnrollment: getIt<GetPreEnrollmentUseCase>(),
      saveIdentity: getIt<SaveDraftIdentityUseCase>(),
      saveAddress: getIt<SaveDraftAddressUseCase>(),
      savePreviousAcademic: getIt<SaveDraftPreviousAcademicUseCase>(),
      saveTargetAcademic: getIt<SaveDraftTargetAcademicUseCase>(),
      saveGuardians: getIt<SaveDraftGuardiansUseCase>(),
      getDraftDetail: getIt<GetDraftDetailUseCase>(),
      finalize: getIt<FinalizeDraftUseCase>(),
      syncPulls: getIt<SyncEnrollmentPullsUseCase>(),
    ),
  );
  // Bloc DÉDIÉ du listing LOCAL (bascule dure 100 % local) — séparé du bloc
  // convergé ci-dessus pour éviter toute collision d'état (détail/brouillon
  // poussés) et ne pas le gonfler. Aucune lecture réseau.
  getIt.registerFactory<EnrollmentLocalListBloc>(
    () => EnrollmentLocalListBloc(
      getEnrollments: getIt<GetLocalEnrollmentsUseCase>(),
      search: getIt<SearchLocalEnrollmentsUseCase>(),
    ),
  );
  // Bloc transitoire de la popin "Rechercher un parent" (étape Tuteurs) —
  // créé/fermé avec la popin.
  getIt.registerFactory<ParentSearchBloc>(
    () => ParentSearchBloc(search: getIt<SearchParentsUseCase>()),
  );
  // Bloc transitoire de la popin « Choisir un payeur » (encaissement) —
  // créé/fermé avec la popin, comme la recherche de tuteur.
  getIt.registerFactory<PayerSearchBloc>(
    () => PayerSearchBloc(
      suggestions: getIt<GetPayerSuggestionsUseCase>(),
      search: getIt<SearchPayersUseCase>(),
    ),
  );
  getIt.registerFactory<FinanceOfflineBloc>(
    () => FinanceOfflineBloc(
      getCharges: getIt<GetLocalStudentChargesUseCase>(),
      getPayments: getIt<GetLocalPaymentsUseCase>(),
      recordPayment: getIt<RecordPaymentUseCase>(),
    ),
  );
  getIt.registerFactory<LedgerRevalidationCubit>(
    () => LedgerRevalidationCubit(getIt<WatchLedgerRevalidationUseCase>()),
  );
  getIt.registerFactory<LedgerFreshnessCubit>(
    () => LedgerFreshnessCubit(getIt<GetLedgerFreshnessUseCase>()),
  );
  // Factory : la ligne de rattrapage vit et meurt avec la modale de détail.
  getIt.registerFactory<TicketPrintStatusCubit>(
    () => TicketPrintStatusCubit(getIt<TicketPrintedAtUseCase>()),
  );
  getIt.registerFactory<PaymentReceiptCubit>(
    () => PaymentReceiptCubit(getIt<PaymentReceiptResolver>()),
  );
  // Factory : l'attente du numéro vit et meurt avec l'écran de succès.
  getIt.registerFactory<ReceiptNumberWatchCubit>(
    () => ReceiptNumberWatchCubit(getIt<PaymentReceiptResolver>()),
  );

  // ── Handlers d'outbox → SyncEngine ──────────────────────────────────────────
  final extras = getIt<Map<String, dynamic>>();
  getIt<SyncEngine>().registerHandler(
    EnrollmentOutboxHandler(
      api: getIt<EnrollmentSyncApi>(),
      dao: getIt<EnrollmentAckDao>(),
      extras: extras,
    ),
  );
  getIt<SyncEngine>().registerHandler(
    PaymentOutboxHandler(
      api: getIt<FinanceSyncApi>(),
      dao: getIt<FinanceLocalDao>(),
      dependency: (studentId, academicYearId) => getIt<EnrollmentReadDao>()
          .studentEnrollmentDependency(studentId, academicYearId),
      extras: extras,
    ),
  );
  // Correction d'un versement : attend son origine versement par versement,
  // et l'inscription de l'élève du remplaçant comme tout encaissement.
  getIt<SyncEngine>().registerHandler(
    PaymentCorrectionOutboxHandler(
      api: getIt<FinanceSyncApi>(),
      dao: PaymentCorrectionSyncDao(
        getIt<Database>(),
        FinancePaymentAckDao(getIt<Database>()),
      ),
      dependency: (studentId, academicYearId) => getIt<EnrollmentReadDao>()
          .studentEnrollmentDependency(studentId, academicYearId),
      idGenerator: getIt<IdGenerator>(),
      extras: extras,
      receipts: () => CancelledReceiptRecorder(
        cache: getIt<EditiqueCacheDao>(),
        access: getIt<EditiqueCacheAccess>(),
        currentUser: getIt<CurrentUserContext>(),
        ids: getIt<IdGenerator>(),
      ),
    ),
  );
  // Reçu qu'un accusé n'a pas rapporté : rattrapé par la route d'émission,
  // idempotente (continuité des tickets RC).
  getIt<SyncEngine>().registerHandler(
    PaymentReceiptRecoveryOutboxHandler(
      editique: () => getIt<EditiqueRepository>(),
      dao: ReceiptRecoveryDao(getIt<Database>()),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );

  // ── Handlers de pull (routés par ressource sur le coordinateur) ────────────
  // Le référentiel est enregistré en premier : c'est le socle (années/niveaux/
  // tarifs) dont dépendent logiquement les autres caches. L'ordre est désormais
  // PORTEUR pour la paire snapshots/delta : le pull HYDRATANT (snapshots) INSÈRE
  // les lignes que le delta MAIGRE ne fait qu'UPDATE — snapshots DOIT donc
  // précéder enrollmentDelta (le coordinateur exécute dans l'ordre
  // d'enregistrement).
  //
  // Depuis le repli F6, cet ordre n'est plus recopié nulle part : c'est la SEULE
  // déclaration. `SyncEnrollmentPullsUseCase` ne donne qu'un ENSEMBLE de
  // ressources au coordinateur, qui itère ce registre-ci — les accolades du use
  // case n'ordonnent rien. L'arête est verrouillée par
  // `test/core/di/offline_pull_registration_order_test.dart`.
  final pullRepository = getIt<EnrollmentPullRepository>();
  getIt<PullCoordinator>()
    ..registerHandler(EnrollmentPullHandler.referential(pullRepository))
    ..registerHandler(EnrollmentPullHandler.reenrollmentCohort(pullRepository))
    ..registerHandler(EnrollmentPullHandler.preEnrollments(pullRepository))
    ..registerHandler(EnrollmentPullHandler.enrollmentSnapshots(pullRepository))
    ..registerHandler(EnrollmentPullHandler.enrollmentDelta(pullRepository));

  // Pulls KEYSET du grand-livre Facturation (§2.1 créances, §2.2 paiements).
  // Créances D'ABORD (la vérité du grand-livre : soldes/statuts autoritaires),
  // paiements ENSUITE (les événements, y compris ceux de l'autre poste).
  //
  // ⚠️ CET ORDRE EST UN CHOIX MONEY-GRADE, NE PAS L'INVERSER. Les deux pulls ne
  // sont pas atomiques entre eux ; le sens de la panne dépend de l'ordre :
  //  - créances OK / paiements KO (ordre actuel) → le solde autoritaire compte
  //    déjà un paiement local resté non-SYNCED, que `getChargesByStudent`
  //    redéduit → créance affichée SUR-payée → le caissier REFUSE un
  //    encaissement. Friction, aucun argent perdu. Se résorbe seul (rejeu
  //    outbox, pull des paiements, ou le refresher qui enchaîne les deux).
  //  - paiements OK / créances KO (ordre inverse) → le paiement passe SYNCED et
  //    sort du `pending` alors que `amount_paid` est encore périmé → créance
  //    affichée IMPAYÉE → le caissier RÉENCAISSE. Argent perdu.
  // Le contrat n'expose aucun `serverSeenAt` sur le paiement : sans ce signal on
  // ne peut pas rendre la lecture exacte pendant la fenêtre — on choisit donc le
  // sens de panne conservateur.
  registerReceiptBook(getIt);
  final financePullRepository = getIt<FinancePullRepository>();
  getIt<PullCoordinator>()
    // Le taux AVANT les créances : c'est un référentiel, il ne dépend de rien,
    // et le guichet en a besoin dès qu'un écran d'encaissement s'ouvre.
    ..registerHandler(FinancePullHandler.exchangeRates(financePullRepository))
    ..registerHandler(FinancePullHandler.studentCharges(financePullRepository))
    // Le carnet de reçus (FAC-01) s'approvisionne après chaque tirage des
    // versements : le plan de synchronisation ne connaît pas de flux à lui.
    ..registerHandler(
      ReplenishAfterPull(
        FinancePullHandler.payments(financePullRepository),
        () => getIt.isRegistered<ReceiptBookReplenisher>()
            ? getIt<ReceiptBookReplenisher>()
            : null,
      ),
    );
}

/// L'id de la tablette enregistrée et non révoquée, résolu à l'appel.
/// L'id de CETTE tablette pour l'école courante, à la génération courante :
/// celui de son enregistrement — révoqué compris, c'est toujours elle
/// (doublons FAC-11), et ses plages sont closes —, sinon l'id que portera
/// son prochain enregistrement. `null` : le composeur retombe sur la
/// génération 0.
Future<String?> _enrolledDeviceId() async {
  final getIt = GetIt.instance;
  if (!getIt.isRegistered<TabletEnrollmentRepository>()) return null;
  final enrolled = await getIt<TabletEnrollmentRepository>().current();
  if (enrolled != null) return enrolled.deviceId;
  if (!getIt.isRegistered<TabletKeyStore>()) return null;
  final school = getIt<CurrentUserContext>().schoolId;
  if (school == null || school.isEmpty) return null;
  final generation = await getIt<TabletKeyStore>().generation(school);
  if (generation == 0) return null;
  final install = await getIt<DeviceIdentityService>().getOrCreateDeviceId();
  return DeviceIdentityService.schoolDeviceId(
    install,
    school,
    generation: generation,
  );
}

/// Le verrou des caisses closes, tenu par la Trésorerie (R11). Résolu à la
/// création du cas d'usage, quand tous les modules sont enregistrés.
CashRegisterLock? _cashRegisterLock() =>
    GetIt.instance.isRegistered<CashRegisterLock>()
    ? GetIt.instance<CashRegisterLock>()
    : null;

/// Les clôtures de caisse descendent sous `treasury.read` ; droits inconnus :
/// on ne filtre pas (ADR-014).
bool _seesCashClosures() {
  final getIt = GetIt.instance;
  if (!getIt.isRegistered<CurrentPermissions>()) return true;
  final perms = getIt<CurrentPermissions>().permissions;
  return perms == null || perms.contains(Perm.treasuryRead.wire);
}

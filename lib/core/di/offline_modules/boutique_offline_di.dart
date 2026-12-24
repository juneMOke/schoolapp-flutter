import 'package:school_app_flutter/core/di/offline_modules/boutique_stock_page_di.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/features/boutique/data/dash/shop_dash_cache_dao.dart';
import 'package:school_app_flutter/features/boutique/data/dash/shop_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/boutique/data/dash/shop_sale_device_dao.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard_repository.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_dashboard_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_journal_cubit.dart';
import 'package:school_app_flutter/features/boutique/data/repositories/boutique_stock_repository_impl.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_stock_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/boutique_stock_use_cases.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_delivery_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_stock_dao.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_lot_outbox_handler.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_stock_level_pull_handler.dart';
import 'package:school_app_flutter/core/money/cash_register_lock.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/get_boutique_provisional_sales_use_case.dart';
import 'package:school_app_flutter/core/money/exchange_rate_reader.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_receipt_recovery_dao.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_sale_receipt_recovery_handler.dart';
import 'package:school_app_flutter/features/boutique/presentation/bloc/sale_receipt_watch_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_beneficiary_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_history_dao.dart';
import 'package:school_app_flutter/features/boutique/data/repositories/boutique_history_repository_impl.dart';
import 'package:school_app_flutter/features/boutique/data/repositories/boutique_receipt_repository_impl.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_history_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_receipt_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/claim_sale_receipt_use_case.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/get_boutique_sale_detail_use_case.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/mark_sale_ticket_printed_use_case.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_pull_dao.dart';
import 'package:school_app_flutter/features/boutique/data/ticket/sale_ticket_composer.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_write_dao.dart';
import 'package:school_app_flutter/features/boutique/data/repositories/boutique_pull_repository_impl.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_sale_pull_handler.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_pull_repository.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_referential_dao.dart';
import 'package:school_app_flutter/features/boutique/data/repositories/boutique_sale_repository_impl.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_sale_outbox_handler.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_sync_api.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_sale_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/record_boutique_sale_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/core/auth/current_permissions.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_catalog_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_payer_directory_dao.dart';
import 'package:school_app_flutter/features/boutique/data/repositories/boutique_payer_repository_impl.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_payer_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/find_boutique_payer_use_case.dart';
import 'package:school_app_flutter/features/boutique/data/repositories/boutique_catalog_repository_impl.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_catalog_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/get_boutique_catalog_use_case.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_student_cubit.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_cart_store_impl.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_cart_store.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/search_local_enrollments_use_case.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';

/// Registrar de la branche offline **Boutique** — la caisse point-de-vente
/// (ADR-020). Appelé depuis `registerOfflineModules`.
///
/// **Enregistré AVANT la branche A**, et ce n'est pas cosmétique : le pull du
/// bundle référentiel, qui appartient à `enrollment`, délègue la section
/// `boutiqueArticles` à [BoutiqueCatalogDao] par un seam. Le seam résout
/// paresseusement, donc l'ordre ne casserait rien — mais le lire dans le bon
/// sens évite de chercher qui dépend de qui.
///
/// **Aucune frontière franchie.** `enrollment` n'importe pas `boutique` : il
/// reçoit une fonction. L'isolation du module (invariant I-4) est la raison
/// d'être de la boutique, et c'est par un import « juste pour cette fois »
/// qu'elle commencerait à se défaire.
void registerBoutiqueOffline(GetIt getIt) {
  getIt.registerLazySingleton<BoutiqueCatalogDao>(
    () => BoutiqueCatalogDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<BoutiquePayerDirectoryDao>(
    () => BoutiquePayerDirectoryDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<BoutiquePayerRepository>(
    () => BoutiquePayerRepositoryImpl(
      dao: getIt<BoutiquePayerDirectoryDao>(),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );
  getIt.registerFactory<FindBoutiquePayerUseCase>(
    () => FindBoutiquePayerUseCase(getIt<BoutiquePayerRepository>()),
  );
  getIt.registerLazySingleton<BoutiqueCatalogRepository>(
    () => BoutiqueCatalogRepositoryImpl(
      dao: getIt<BoutiqueCatalogDao>(),
      currentUser: getIt<CurrentUserContext>(),
      // Résolu À L'APPEL, jamais capturé : un droit accordé ou retiré en cours
      // de session (refresh, ADR-014 §4) doit changer ce que l'écran montre au
      // rendu suivant, pas au prochain redémarrage.
      permissions: () => getIt<CurrentPermissions>().permissions,
    ),
  );
  getIt.registerFactory<GetBoutiqueCatalogUseCase>(
    () => GetBoutiqueCatalogUseCase(getIt<BoutiqueCatalogRepository>()),
  );
  // Un seul magasin : il met en file les écritures du panier gardé.
  getIt.registerLazySingleton<BoutiqueCartStore>(
    () => SecureBoutiqueCartStore(
      storage: getIt<FlutterSecureStorage>(),
      currentUser: getIt<CurrentUserContext>(),
      alreadySold: (keys) => getIt<BoutiqueSaleWriteDao>().anySold(keys),
    ),
  );
  getIt.registerFactory<PosCubit>(
    () => PosCubit(
      catalog: getIt<GetBoutiqueCatalogUseCase>(),
      stock: getIt<GetBoutiqueStockUseCase>(),
      findPayer: getIt<FindBoutiquePayerUseCase>(),
      record: getIt<RecordBoutiqueSaleUseCase>(),
      rates: getIt<ExchangeRateReader>(),
      store: getIt<BoutiqueCartStore>(),
      ids: getIt<IdGenerator>(),
    ),
  );
  // L'année est un PARAMÈTRE, pas une dépendance : elle vient du contexte
  // académique résolu par l'écran, et la capturer ici la figerait au premier
  // montage — survivant à un rollover.
  // ── Encaissement ────────────────────────────────────────────────────────
  getIt.registerLazySingleton<BoutiqueSaleWriteDao>(
    () => BoutiqueSaleWriteDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<BoutiqueSyncApi>(
    () => BoutiqueSyncApi(getIt<Dio>()),
  );
  getIt.registerLazySingleton<BoutiqueSaleRepository>(
    () => BoutiqueSaleRepositoryImpl(
      dao: getIt<BoutiqueSaleWriteDao>(),
      currentUser: getIt<CurrentUserContext>(),
      ids: getIt<IdGenerator>(),
      device: getIt<DeviceIdentityService>(),
      rates: getIt<ExchangeRateReader>(),
      stock: getIt<BoutiqueStockDao>(),
      flush: () => getIt<SyncEngine>().flush(),
    ),
  );
  getIt.registerFactory<RecordBoutiqueSaleUseCase>(
    () => RecordBoutiqueSaleUseCase(
      getIt<BoutiqueSaleRepository>(),
      lock: _cashRegisterLock(),
    ),
  );

  // ── Ventes du poste (lecture locale) ────────────────────────────────────
  // Lecture LOCALE seule : la fiche d'une vente se rouvre le jour où le réseau
  // manque, et c'est aussi ce qui rend les ventes non encore parties visibles.
  getIt.registerLazySingleton<BoutiqueSaleHistoryDao>(
    () => BoutiqueSaleHistoryDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<BoutiqueSaleBeneficiaryDao>(
    () => BoutiqueSaleBeneficiaryDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<BoutiqueHistoryRepository>(
    () => BoutiqueHistoryRepositoryImpl(
      dao: getIt<BoutiqueSaleHistoryDao>(),
      beneficiaries: getIt<BoutiqueSaleBeneficiaryDao>(),
      currentUser: getIt<CurrentUserContext>(),
      now: DateTime.now,
    ),
  );
  getIt.registerFactory<GetBoutiqueSaleDetailUseCase>(
    () => GetBoutiqueSaleDetailUseCase(getIt<BoutiqueHistoryRepository>()),
  );
  getIt.registerFactory<SaleReceiptWatchCubit>(
    () => SaleReceiptWatchCubit(
      getIt<GetBoutiqueSaleDetailUseCase>(),
      nudge: () => getIt<SyncEngine>().flush(),
    ),
  );
  getIt.registerFactory<MarkSaleTicketPrintedUseCase>(
    () => MarkSaleTicketPrintedUseCase(getIt<BoutiqueHistoryRepository>()),
  );

  // ── Réclamation du reçu scellé ──────────────────────────────────────────
  // Réseau OBLIGATOIRE, donc délibérément hors de l'historique : celui-ci est
  // une lecture locale seule, et c'est ce qui le rend consultable quand le
  // réseau manque. Une pièce d'éditique, elle, est produite maintenant ou pas
  // du tout et ne passe jamais par l'outbox.
  getIt.registerLazySingleton<BoutiqueReceiptRepository>(
    () => BoutiqueReceiptRepositoryImpl(
      api: getIt<BoutiqueSyncApi>(),
      dao: getIt<BoutiqueSaleWriteDao>(),
      connectivity: getIt<ConnectivityService>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );
  getIt.registerFactory<ClaimSaleReceiptUseCase>(
    () => ClaimSaleReceiptUseCase(getIt<BoutiqueReceiptRepository>()),
  );

  _registerDashboard(getIt);
  _registerStock(getIt);
  registerBoutiqueStockPage(getIt);

  getIt.registerFactoryParam<PosStudentCubit, String, void>(
    (academicYearId, _) => PosStudentCubit(
      search: getIt<SearchLocalEnrollmentsUseCase>(),
      academicYearId: academicYearId,
    ),
  );

  getIt.registerLazySingleton<SaleTicketComposer>(
    () => SaleTicketComposer(getIt<Database>()),
  );

  // ── Pull des ventes ─────────────────────────────────────────────────────
  getIt.registerLazySingleton<BoutiqueSalePullDao>(
    () => BoutiqueSalePullDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<BoutiquePullRepository>(
    () => BoutiquePullRepositoryImpl(
      api: getIt<BoutiqueSyncApi>(),
      dao: getIt<BoutiqueSalePullDao>(),
      syncMetaDao: getIt<SyncMetaDao>(),
      currentUser: getIt<CurrentUserContext>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
      // Résolue À CHAQUE cycle, jamais capturée : une année figée au montage
      // survivrait au rollover, et le poste continuerait de tirer les ventes
      // de l'exercice révolu.
      currentAcademicYearId: () =>
          getIt<EnrollmentReferentialDao>().findCurrentAcademicYearId(
            getIt<CurrentUserContext>().schoolId ?? '',
          ),
    ),
  );
  getIt<PullCoordinator>().registerHandler(
    BoutiqueSalePullHandler(getIt<BoutiquePullRepository>()),
  );

  // ── Handler d'outbox → SyncEngine ───────────────────────────────────────
  //
  // La garde de dépendance est la MÊME sonde que celle du paiement : l'état
  // local de l'inscription de l'élève, scopé année. La recopier ici plutôt que
  // de la partager garderait deux vérités sur la même arête.
  getIt<SyncEngine>().registerHandler(
    BoutiqueSaleOutboxHandler(
      api: getIt<BoutiqueSyncApi>(),
      dao: getIt<BoutiqueSaleWriteDao>(),
      dependency: (studentId, academicYearId) => getIt<EnrollmentReadDao>()
          .studentEnrollmentDependency(studentId, academicYearId),
      extras: getIt<Map<String, dynamic>>(),
    ),
  );
  // Reçu de vente qu'un accusé n'a pas rapporté : réclamé par la route
  // d'émission, idempotente — le ticket n'imprime qu'avec son numéro.
  getIt<SyncEngine>().registerHandler(
    BoutiqueSaleReceiptRecoveryHandler(
      receipts: () => getIt<BoutiqueReceiptRepository>(),
      dao: BoutiqueReceiptRecoveryDao(getIt<Database>()),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );
}

/// Le stock et les remises (Boutique v2) : un flux qui descend, deux envois.
void _registerStock(GetIt getIt) {
  getIt.registerLazySingleton<BoutiqueStockDao>(
    () => BoutiqueStockDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<BoutiqueDeliveryDao>(
    () => BoutiqueDeliveryDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<BoutiqueStockRepository>(
    () => BoutiqueStockRepositoryImpl(
      stock: getIt<BoutiqueStockDao>(),
      deliveries: getIt<BoutiqueDeliveryDao>(),
      currentUser: getIt<CurrentUserContext>(),
      ids: getIt<IdGenerator>(),
      flush: () => getIt<SyncEngine>().flush(),
    ),
  );
  getIt.registerFactory<GetBoutiqueStockUseCase>(
    () => GetBoutiqueStockUseCase(getIt<BoutiqueStockRepository>()),
  );
  getIt.registerFactory<RecordStockGestureUseCase>(
    () => RecordStockGestureUseCase(getIt<BoutiqueStockRepository>()),
  );
  getIt.registerFactory<DeliverSaleItemsUseCase>(
    () => DeliverSaleItemsUseCase(getIt<BoutiqueStockRepository>()),
  );
  getIt<PullCoordinator>().registerHandler(
    BoutiqueStockLevelPullHandler(
      dio: getIt<Dio>(),
      runner: KeysetPullRunner(getIt<SyncMetaDao>()),
      dao: getIt<BoutiqueStockDao>(),
      currentUser: getIt<CurrentUserContext>(),
      extras: getIt<Map<String, dynamic>>(),
    ),
  );
  final outbox = OutboxDao(getIt<Database>());
  getIt<SyncEngine>()
    ..registerHandler(
      BoutiqueStockGestureOutboxHandler(
        dao: getIt<BoutiqueStockDao>(),
        dio: getIt<Dio>(),
        outbox: outbox,
        extras: getIt<Map<String, dynamic>>(),
      ),
    )
    ..registerHandler(
      BoutiqueDeliveryOutboxHandler(
        dao: getIt<BoutiqueDeliveryDao>(),
        dio: getIt<Dio>(),
        outbox: outbox,
        extras: getIt<Map<String, dynamic>>(),
      ),
    );
}

/// Le tableau de bord, son journal et la fiche d'une vente : calculés par le
/// serveur, la dernière photo datée sans réseau.
void _registerDashboard(GetIt getIt) {
  getIt.registerLazySingleton<ShopDashboardRepository>(
    () => ShopDashboardRepositoryImpl(
      dio: getIt<Dio>(),
      extras: getIt<Map<String, dynamic>>(),
      cache: ShopDashCacheDao(getIt<Database>()),
      device: ShopSaleDeviceDao(getIt<Database>()),
      stock: getIt<BoutiqueStockRepository>(),
      currentUser: getIt<CurrentUserContext>(),
      connectivity: getIt<ConnectivityService>(),
    ),
  );
  getIt.registerFactory<GetBoutiqueProvisionalSalesUseCase>(
    () =>
        GetBoutiqueProvisionalSalesUseCase(getIt<BoutiqueHistoryRepository>()),
  );
  getIt.registerFactory<ShopDashboardCubit>(
    () => ShopDashboardCubit(
      getIt<ShopDashboardRepository>(),
      getIt<GetBoutiqueProvisionalSalesUseCase>(),
    ),
  );
  getIt.registerFactory<ShopJournalCubit>(
    () => ShopJournalCubit(getIt<ShopDashboardRepository>()),
  );
}

/// Le verrou des caisses closes, tenu par la Trésorerie (R11). Résolu à la
/// création du cas d'usage, quand tous les modules sont enregistrés.
CashRegisterLock? _cashRegisterLock() =>
    GetIt.instance.isRegistered<CashRegisterLock>()
    ? GetIt.instance<CashRegisterLock>()
    : null;

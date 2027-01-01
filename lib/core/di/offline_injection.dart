import 'package:school_app_flutter/core/di/offline_modules/enrollment_assistant_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/student_documents_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/reenrollment_batch_di.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:school_app_flutter/core/money/exchange_rate_reader.dart';
import 'package:school_app_flutter/core/money/local/exchange_rate_dao.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/components/status/outbox_errors_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/database/offline_database_opener.dart';
import 'package:school_app_flutter/core/database/desktop_database_opener.dart';
import 'package:school_app_flutter/core/database/web_database_opener.dart';
import 'package:school_app_flutter/core/device/desktop_platform.dart';
import 'package:school_app_flutter/core/database/tenant/device_database.dart';
import 'package:school_app_flutter/core/database/tenant/offline_database_files.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_database.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_scope.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_session.dart';
import 'package:school_app_flutter/core/di/offline_modules/recouvrement_follow_up_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/recouvrement_v2_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/enrollment_dashboard_v2_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/class_courses_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/class_evaluations_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/class_results_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/results_dashboard_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/school_calendar_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/cotes_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/communication_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/school_programmes_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/teacher_journals_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/treasury_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/enrollment_finance_offline_di.dart';
import 'package:school_app_flutter/core/database/database_key_service.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/core/offline/school_access.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/auth/current_permissions.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/payment_outbox_tariff_backfill.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/core/offline/plan/sync_plan_holder.dart';
import 'package:school_app_flutter/core/offline/plan/sync_plan_repository.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/features/sync/data/datasources/sync_plan_api.dart';
import 'package:school_app_flutter/features/sync/data/repositories/sync_plan_repository_impl.dart';
import 'package:school_app_flutter/core/offline/session_reauthenticator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/core/offline/tombstone/tombstone_dao.dart';
import 'package:school_app_flutter/core/offline/tombstone/tombstone_pull_api.dart';
import 'package:school_app_flutter/core/offline/tombstone/tombstone_pull_handler.dart';
import 'package:school_app_flutter/core/offline/tombstone/tombstone_pull_repository.dart';
import 'package:school_app_flutter/core/offline/tombstone/tombstone_removal_hooks.dart';
import 'package:school_app_flutter/features/auth/data/local/auth_local_dao.dart';
import 'package:school_app_flutter/features/auth/data/services/auth_session_manager.dart';
import 'package:school_app_flutter/core/di/offline_modules/classroom_attendance_offline_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/academics_offline_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/boutique_offline_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/staff_offline_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/enrollment_level_correction_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/enrollment_dossier_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/classes_v2_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/enrollment_suspension_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/student_identity_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/student_photo_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/expense_offline_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/documents_offline_di.dart';
import 'package:uuid/uuid.dart';
import 'package:school_app_flutter/features/configuration/data/local/provisioning_draft_dao.dart';
import 'package:school_app_flutter/features/configuration/data/repositories/provisioning_draft_repository_impl.dart';
import 'package:school_app_flutter/features/configuration/domain/repositories/provisioning_draft_repository.dart';
import 'package:school_app_flutter/core/di/offline_modules/class_presence_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/attendance_justification_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/class_journal_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/teacher_courses_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/fin_fees_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/first_enrollment_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/finance_cashier_di.dart';
import 'package:school_app_flutter/core/di/offline_modules/course_programme_di.dart';
import 'package:school_app_flutter/features/student_photo/data/student_photo_change_bus.dart';

/// Enregistre le socle offline dans le conteneur GetIt.
///
/// À appeler depuis `configureDependencies()` APRÈS `FlutterSecureStorage`
/// (nécessaire pour la clé SQLCipher) et AVANT les features (qui consomment la
/// base, l'outbox et le moteur de synchro).
///
/// Ouvre `device.db` de façon eager (await) : le login hors ligne la lit avant
/// toute école. La base d'ÉCOLE, elle, ne s'attache qu'à l'ouverture de session
/// (MULTI_ECOLE_PLAN.md §10.2) ; d'ici là, `getIt<Database>()` — un proxy —
/// refuse tout accès.
///
/// [database] : base pré-ouverte injectée (tests). Fournie, on saute les clés
/// et l'ouverture SQLCipher (canal plateforme indisponible hors device) : cette
/// base unique porte l'appareil ET l'école, et rien ne s'attache ni ne se
/// détache — le comportement mono-fichier que les suites existantes supposent.
/// Les tests la construisent depuis `buildOfflineSchema()`.
Future<void> registerOfflineCore(GetIt getIt, {Database? database}) async {
  getIt.registerLazySingleton<Uuid>(() => const Uuid());

  getIt.registerLazySingleton<IdGenerator>(() => IdGenerator(getIt<Uuid>()));

  getIt.registerLazySingleton<DatabaseKeyService>(
    () => DatabaseKeyService(getIt<FlutterSecureStorage>(), getIt<Uuid>()),
  );

  // Identifiant d'installation (ADR-012 zone Z3) — même patron que la clé
  // SQLCipher : généré une fois, persisté en secure storage, jamais relevé
  // depuis la plateforme.
  getIt.registerLazySingleton<DeviceIdentityService>(
    () => DeviceIdentityService(getIt<FlutterSecureStorage>(), getIt<Uuid>()),
  );

  // Reprise des versements enfilés AVANT que l'imputation ne désigne sa ligne
  // de grille (v38). Sans elle, ils repartent en 422 `AMBIGUOUS_FEE_CODE` à
  // chaque cycle, indéfiniment — de l'argent réellement encaissé, avec un reçu
  // déjà remis au parent.
  //
  // Ici et pas dans le palier de schéma : c'est une reprise de DONNÉES, elle
  // lit le grand-livre. Elle est idempotente, donc rejouable — un parc mis à
  // jour par vagues n'a pas de « premier lancement » commun, et une base
  // restaurée depuis une sauvegarde repasserait sinon à côté.
  //
  // Rejouée à chaque ATTACHEMENT d'école depuis l'éclatement par école : avant
  // l'ouverture de session, il n'y a aucune base d'école à reprendre.
  Future<void> backfillPaymentTariffs(Database school) async {
    await PaymentOutboxTariffBackfill(school).run();
  }

  final DeviceDatabase device;
  final Database schoolDatabase;
  final TenantScope tenantScope;
  final TenantSwitch tenants;
  if (database != null) {
    device = DeviceDatabase(database);
    schoolDatabase = database;
    tenantScope = const UnboundTenantScope();
    tenants = const PinnedTenantSession();
    await backfillPaymentTariffs(database);
  } else {
    // Ni le poste de bureau ni le navigateur n'ont de SQLCipher natif. Le
    // poste ouvre la même base, sous la même clé, par ffi sur
    // SQLite3MultipleCiphers ; le navigateur, en WASM dans IndexedDB, non
    // chiffrée — et une base n'y est pas un fichier.
    final files = kIsWeb
        ? OfflineDatabaseFiles(
            directory: webDatabasesDirectory,
            keys: getIt<DatabaseKeyService>(),
            open: openWebDatabase,
            exists: webDatabaseExists,
          )
        : OfflineDatabaseFiles(
            directory: isDesktopPlatform
                ? await desktopDatabasesDirectory()
                : await offlineDatabasesDirectory(),
            keys: getIt<DatabaseKeyService>(),
            open: isDesktopPlatform
                ? openDesktopCipherDatabase
                : openSqlCipherDatabase,
          );
    device = DeviceDatabase(await files.openDevice());
    final tenant = TenantDatabase();
    schoolDatabase = tenant;
    tenantScope = tenant;
    tenants = TenantSession(
      tenant: tenant,
      files: files,
      device: device.db,
      onAttached: [
        () => backfillPaymentTariffs(tenant),
        // Les photos montrées sont celles de l'école ouverte : une autre
        // école attachée, l'index des avatars se relit. Résolu à l'appel —
        // le module photo s'enregistre après ce socle.
        () async {
          if (getIt.isRegistered<StudentPhotoChangeBus>()) {
            getIt<StudentPhotoChangeBus>().emitAll();
          }
        },
      ],
    );
  }
  getIt.registerSingleton<DeviceDatabase>(device);
  getIt.registerLazySingleton<Database>(() => schoolDatabase);
  getIt.registerSingleton<TenantScope>(tenantScope);
  getIt.registerSingleton<TenantSwitch>(tenants);

  getIt.registerLazySingleton<OutboxDao>(() => OutboxDao(getIt<Database>()));
  // Le taux de guichet est un référentiel d'ÉCOLE, pas un objet de la
  // Facturation : les deux caisses le lisent, et le loger dans l'une obligerait
  // l'autre à en dépendre.
  getIt.registerLazySingleton<ExchangeRateReader>(
    () => ExchangeRateReader(
      dao: ExchangeRateDao(getIt<Database>()),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );
  getIt.registerLazySingleton<SyncMetaDao>(
    () => SyncMetaDao(getIt<Database>()),
  );
  // Comptes et session vivent avec l'APPAREIL : le login hors ligne les lit
  // avant de savoir quelle école ouvrir.
  getIt.registerLazySingleton<AuthLocalDao>(
    () => AuthLocalDao(getIt<DeviceDatabase>().db),
  );

  // Configuration — brouillon de mise en service. Pas un module offline (aucune
  // outbox, aucun curseur) : seulement de la reprise de saisie, dans la base
  // chiffrée parce que c'est là que vit tout ce qui doit survivre au processus.
  getIt.registerLazySingleton<ProvisioningDraftDao>(
    () => ProvisioningDraftDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<ProvisioningDraftRepository>(
    () => ProvisioningDraftRepositoryImpl(
      dao: getIt<ProvisioningDraftDao>(),
      currentUser: getIt<CurrentUserContext>(),
    ),
  );

  // Uid courant (ADR-010 D-05) : alimenté par l'auth, lu au write-time par les
  // chemins offline pour estampiller `authorId` sur les payloads `/sync`.
  getIt.registerLazySingleton<CurrentUserContext>(() => CurrentUserContext());

  // Ensemble effectif des permissions (ADR-014 §4) : alimenté par l'auth, lu
  // par la boucle de pull pour sauter les ressources que ce compte n'a pas le
  // droit de lire — sans quoi chaque cycle collectionnerait des 403.
  getIt.registerLazySingleton<CurrentPermissions>(() => CurrentPermissions());

  getIt.registerLazySingleton<Connectivity>(() => Connectivity());
  getIt.registerLazySingleton<ConnectivityService>(
    () => ConnectivityService(getIt<Connectivity>()),
  );
  // En ligne ou non, en direct, pour un écran qui doit le dire (factory : un
  // par écran, il se ferme avec lui).
  getIt.registerFactory<NetworkStatusCubit>(
    () => NetworkStatusCubit(getIt<ConnectivityService>()),
  );

  getIt.registerLazySingleton<SyncEngine>(
    () => SyncEngine(
      outbox: getIt<OutboxDao>(),
      connectivity: getIt<ConnectivityService>(),
      // Gate crédentiels AU MOTEUR (V1.1, revue adversariale) : les repos
      // offline flushent en direct (hors cubit) — le goulot doit être ici.
      // Lazy : AuthSessionManager est enregistré plus tard dans
      // `configureDependencies()`, résolu au premier flush.
      credentialsProbe: getIt<AuthSessionManager>(),
      // Garde d'attribution (tablette partagée) : ne jamais pousser sous le
      // jeton du porteur courant l'écriture hors ligne d'un autre compte.
      currentUser: getIt<CurrentUserContext>(),
      // Pré-garde de permission (ADR-014 §13.3) : une écriture dont le droit a
      // été retiré attend au lieu d'être refusée en terminal.
      permissions: getIt<CurrentPermissions>(),
      // Un lot lié à l'école de son départ (MULTI_ECOLE_PLAN.md §10.1).
      scope: getIt<TenantScope>(),
    ),
  );

  // Orchestrateur de pull delta (SOC-1) — pendant *lecture* du SyncEngine. Les
  // branches enregistrent leurs `PullHandler` dessus dans
  // `registerOfflineModules()` ; déclenché au retour online par le cubit ci-dessous.
  // Bus de fin de pull : réveille les écrans qui ont déjà lu un cache froid
  // (l'hydratation réseau répond bien après la lecture locale). Enregistré
  // AVANT le coordinateur, qui le consomme.
  getIt.registerLazySingleton<PullCompletionBus>(() => PullCompletionBus());

  // Porteur du plan de synchronisation : mémo, single-flight, péremption sur
  // changement de droits (ADR-015 F5/F9). Vit dans le socle avec le coordinateur
  // qui le consomme ; son REPOSITORY, lui, est une implémentation de branche
  // (`features/sync`) enregistrée dans `registerOfflineModules` — résolu
  // paresseusement, comme `AuthSessionManager` ci-dessus.
  //
  // Abonné à `CurrentPermissions`, qui ne notifie que sur un changement RÉEL
  // d'ensemble : cela couvre du même coup les six chemins qui alimentent cet
  // ensemble, dont la bascule de compte — et un ensemble redevenu inconnu
  // (logout, wipe) fait OUBLIER le plan plutôt que le marquer périmé. Sous F5,
  // un plan survivant ne décide plus d'un affichage mais de ce que le compte
  // suivant TIRE.
  getIt.registerLazySingleton<SyncPlanHolder>(() {
    final holder = SyncPlanHolder(
      repository: getIt<SyncPlanRepository>(),
      permissions: getIt<CurrentPermissions>(),
    );
    // Deux écoles aux droits identiques n'ont pas le même plan, et les droits
    // seuls ne diraient rien.
    getIt<CurrentUserContext>().addSessionListener(holder.clear);
    return holder;
  });

  getIt.registerLazySingleton<PullCoordinator>(
    () => PullCoordinator(
      connectivity: getIt<ConnectivityService>(),
      completionBus: getIt<PullCompletionBus>(),
      permissions: getIt<CurrentPermissions>(),
      // Gate crédentiels (ADR-010 V1.1, ADR-015 F6). Les cinq use cases
      // d'hydratation le portaient chacun tant qu'ils tiraient hors
      // coordinateur ; il remonte ici avec eux. **Sans cette ligne le gate est
      // fail-open pour tout le monde** : le paramètre est optionnel, et cinq
      // gardes auraient été retirées pour n'en rétablir aucune — une session
      // rouverte hors ligne sans jetons repartirait taper le réseau à chaque
      // montage d'écran, dix 401 par ouverture de la Facturation.
      // Lazy comme `SyncEngine` ci-dessus : `AuthSessionManager` est enregistré
      // plus tard dans `configureDependencies()`, résolu au premier cycle.
      credentialsProbe: getIt<AuthSessionManager>(),
      // Autorité de périmètre (ADR-015 F5). Résolu paresseusement : le porteur
      // dépend du repository du plan, enregistré plus loin dans
      // `registerOfflineModules`. Sans lui, le coordinateur voit un plan
      // « inconnu » en permanence et retombe sur `requiredPermissions` —
      // c'est-à-dire exactement le comportement d'avant ce lot.
      planHolder: getIt<SyncPlanHolder>(),
      // Un cycle lié à l'école de son départ (MULTI_ECOLE_PLAN.md §10.1).
      scope: getIt<TenantScope>(),
    ),
  );

  // Cubit global d'état de synchro : source de la pastille du top bar. En
  // factory (règle #2), fourni UNE fois à la racine (`main.dart`, `.value`), ce
  // qui garantit une instance unique app-lifetime accessible via `context`.
  getIt.registerFactory<SyncStatusCubit>(
    () => SyncStatusCubit(
      outbox: getIt<OutboxDao>(),
      connectivity: getIt<ConnectivityService>(),
      syncEngine: getIt<SyncEngine>(),
      syncMetaDao: getIt<SyncMetaDao>(),
      pullCoordinator: getIt<PullCoordinator>(),
      // Guardian de révocation (ADR-010 D-11) : évalué APRÈS le flush.
      revocationEvaluator: getIt<AuthSessionManager>(),
      // Sonde de crédentiels (V1.1) : sans jetons utilisables, la boucle ne
      // flushe pas (zéro 401/attempt) et surface « Reconnexion requise ».
      credentialsProbe: getIt<AuthSessionManager>(),
      // Ré-authentification silencieuse : une session ouverte offline revient
      // avec un access vide ou périmé — on mint AVANT de flusher/puller plutôt
      // que de laisser la première écriture métier découvrir le jeton mort.
      // Lazy comme ci-dessus : enregistré plus loin dans `configureDependencies`.
      reauthenticator: getIt<SessionReauthenticator>(),
      isAccessRevoked: () =>
          getIt<SchoolAccess>().isRevoked(getIt<CurrentUserContext>().schoolId),
    ),
  );

  // Feuille de reprise des écritures terminales (`SYNC_ERROR`). En factory
  // (règle #2) : une instance par ouverture de la feuille, fermée avec elle.
  getIt.registerFactory<OutboxErrorsCubit>(
    () => OutboxErrorsCubit(
      outbox: getIt<OutboxDao>(),
      syncEngine: getIt<SyncEngine>(),
      // Explication de l'attente d'un autre compte (tablette partagée) :
      // nombre, ancienneté et nom, jamais le contenu.
      currentUser: getIt<CurrentUserContext>(),
      authorDirectory: getIt<AuthSessionManager>(),
    ),
  );
}

/// Point d'extension des branches offline.
///
/// Chaque branche enregistre ici ses DataSources locales, repositories
/// offline-first, handlers d'outbox (`getIt<SyncEngine>().registerHandler(...)`)
/// et BLoCs, en appelant son registrar dédié. C'est le SEUL corps du socle que
/// les branches éditent pour la DI — conflit de merge réduit à ces lignes.
///
/// Appelé en fin de `configureDependencies()` (après les features online, dont
/// les DataSources distantes réutilisées par les handlers).
void registerOfflineModules(GetIt getIt) {
  _registerSyncPlan(getIt);
  // AVANT les modules, et c'est l'ordre qui compte : le coordinateur tire dans
  // l'ordre d'enregistrement, et retirer doit précéder ce qui recrée. Une ligne
  // supprimée puis recréée côté serveur — le cas est réel, les identifiants de
  // versement et d'inscription venant du poste — est ainsi effacée puis
  // réinsérée par son propre flux, dans le même cycle. L'ordre inverse laisserait
  // le retrait effacer la recréation.
  _registerTombstones(getIt);
  registerBoutiqueOffline(getIt); // Boutique — caisse point-de-vente (ADR-020)
  registerExpenseOffline(
    getIt,
  ); // Dépenses — registre des frais de fonctionnement
  registerStaffOffline(getIt); // RH — fichier du personnel
  registerEnrollmentFinanceOffline(getIt); // branche A
  registerRecouvrementV2(getIt); // Recouvrement v2 — tableau de bord serveur
  registerEnrollmentDashboardV2(
    getIt,
  ); // Inscriptions v2 — tableau de bord serveur
  registerResultsDashboard(getIt); // Résultats — tableau de bord serveur
  registerClassResults(getIt); // Résultats — par classe (serveur)
  registerStudentIdentity(getIt); // Fiches rouvertes par leur adresse
  registerClassroomAttendanceOffline(getIt); // branche B
  registerClassPresence(getIt); // Présences des élèves v2 — registre d'appel
  // Après l'appel et les rosters, dont le flux dépend.
  registerAttendanceJustifications(getIt); // Portail parent — justifications
  registerAcademicsOffline(getIt); // Notes / Cours (academics + schedule)
  registerCourseProgramme(getIt); // Programme de cours — après academics
  registerSchoolProgrammes(getIt); // Orga pédagogique ▸ Programmes
  registerClassCourses(getIt);
  registerClassEvaluations(getIt); // Cours d'une classe (direction)
  registerTeacherJournals(getIt); // Journal des enseignants (direction)
  registerClassJournal(getIt); // Journal de classe — après le programme
  registerTeacherCourses(getIt); // Mes cours v2 — après le journal
  registerDocumentsOffline(getIt); // Éditique — cache de restitution (ADR-012)
  registerStudentPhoto(getIt); // Photo de l'élève — après l'inscription
  registerEnrollmentSuspension(getIt); // Désactivation — après les classes
  registerClassesV2(getIt); // Classes v2 — après la désactivation
  registerRecouvrementFollowUp(
    getIt,
  ); // Renvois et promesses — après l'inscription
  registerReenrollmentBatch(getIt); // Réinscription par classe (lot)
  registerStudentDocuments(getIt); // Pièces jointes du dossier de l'élève
  registerEnrollmentLevelCorrection(getIt); // Correction de niveau — idem
  registerCommunication(getIt); // Communiqués aux parents — en ligne
  registerTreasury(getIt); // Trésorerie — caisses en ligne
  registerCotes(getIt); // Saisie des notes — cache de classe et file d'envoi
  registerSchoolCalendar(getIt); // Calendrier scolaire — flux et lot d'envoi
  registerFirstEnrollment(getIt); // Première inscription v2 — liste locale
  registerFinanceCashier(
    getIt,
  ); // Finances v2 · encaissement — recherche locale
  registerEnrollmentAssistant(getIt); // Assistant d'inscription v2
  registerEnrollmentDossier(getIt); // Dossier v2 — après pièces et photo
  // Finances v2 · frais et échéances — après le tirage du référentiel
  registerFinFees(getIt);
}

/// Plan de synchronisation par profil (ADR-015 F2).
///
/// Enregistré ici plutôt que dans `registerOfflineCore` : celui-ci s'exécute
/// **avant** que `Dio` et la map d'extras d'authentification ne soient dans le
/// conteneur. Tout est de toute façon résolu depuis l'intérieur de la closure —
/// même précaution que `SyncEngine` avec `AuthSessionManager`.
///
/// Depuis le lot F5, le plan est l'**autorité de périmètre** du pull : consommé
/// par le `SyncPlanHolder` enregistré dans `registerOfflineCore`, que
/// `PullCoordinator` interroge à chaque cycle. Sur un plan connu,
/// `requiredPermissions` cesse d'être l'autorité et ne filtre plus que le mode
/// dégradé — il se **substitue**, il ne s'ajoute jamais.
///
/// Il ne gouverne toujours pas l'**ordre** : le coordinateur tire dans l'ordre
/// d'enregistrement, et `PullSequencer` reste dormant.
/// Le registre des disparitions (V121) : un flux, un curseur, une table de
/// correspondance vers les tables locales.
///
/// **Un flux global, et non un tableau `deletions` dans chaque page keyset.**
/// L'arbitrage vient d'ici : le squelette de pagination est une méthode privée
/// recopiée dans chacun des treize dépôts de pull. Enrichir l'enveloppe aurait
/// été treize chantiers, treize occasions d'oublier une garde, et treize
/// endroits où la règle d'effacement pouvait diverger.
void _registerTombstones(GetIt getIt) {
  getIt.registerLazySingleton<TombstoneRemovalHooks>(TombstoneRemovalHooks.new);
  getIt.registerLazySingleton<TombstonePullApi>(
    () => TombstonePullApi(getIt<Dio>()),
  );
  getIt.registerLazySingleton<TombstonePullRepository>(
    () => TombstonePullRepository(
      api: getIt<TombstonePullApi>(),
      dao: TombstoneDao(
        getIt<Database>(),
        getIt<SyncMetaDao>(),
        // L'index éditique vit avec l'appareil (MULTI_ECOLE_PLAN.md §10.2).
        deviceDb: getIt<DeviceDatabase>().db,
        hooks: getIt<TombstoneRemovalHooks>(),
      ),
      syncMetaDao: getIt<SyncMetaDao>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );
  getIt<PullCoordinator>().registerHandler(
    TombstonePullHandler(getIt<TombstonePullRepository>()),
  );
}

void _registerSyncPlan(GetIt getIt) {
  getIt.registerLazySingleton<SyncPlanApi>(() => SyncPlanApi(getIt<Dio>()));
  getIt.registerLazySingleton<SyncPlanRepository>(
    () => SyncPlanRepositoryImpl(
      api: getIt<SyncPlanApi>(),
      syncMetaDao: getIt<SyncMetaDao>(),
      currentUser: getIt<CurrentUserContext>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
    ),
  );
}

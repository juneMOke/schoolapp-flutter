import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/device/pointer_kind_scope.dart';
import 'package:school_app_flutter/features/desktop_update/desktop_update_di.dart';
import 'package:school_app_flutter/features/desktop_update/presentation/widgets/desktop_update_scope.dart';
import 'package:school_app_flutter/core/attachments/ephemeral_attachment_cache.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/web/app_update/app_update_scope.dart';
import 'package:school_app_flutter/core/theme/app_scroll_behavior.dart';
import 'package:school_app_flutter/core/components/status/environment_banner.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_lifecycle_observer.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_document_session_guard.dart';
import 'package:school_app_flutter/features/finance/offline/presentation/bloc/payment_anomalies_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/payment_anomaly_banner.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/core/components/status/web_online_gate.dart';
import 'package:school_app_flutter/core/config/env_config.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/components/startup/local_data_recovery_app.dart';
import 'package:school_app_flutter/core/database/tenant/unreadable_device_database.dart';
import 'package:school_app_flutter/features/documents/data/local/editique_cache_session_guard.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/pre_enrollments_school_guard.dart';
import 'package:school_app_flutter/features/documents/data/local/editique_document_cache.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/web/clean_urls.dart';
import 'package:school_app_flutter/core/web/splash_loader.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/features/auth/presentation/tab_session/tab_session_sync.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/my_schools/presentation/cubit/my_schools_cubit.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/forgot_password_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_degradation_banner.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/reflected_records_parser.dart';
import 'package:school_app_flutter/router/app_router.dart';
import 'package:school_app_flutter/core/components/avatars/person_photo_source.dart';
import 'package:school_app_flutter/features/student_photo/presentation/registry/student_photo_registry.dart';

void main() async {
  // Avant tout : le moteur fige la stratégie d'adresse au premier accès à
  // l'historique du navigateur.
  useCleanWebUrls();
  WidgetsFlutterBinding.ensureInitialized();
  await _start();
  // Web : retirer le pré-splash HTML une fois le 1er frame Flutter peint
  // (évite le trou bleu entre l'attache de la vue et le premier rendu).
  WidgetsBinding.instance.addPostFrameCallback((_) => removeWebSplashLoader());
}

/// Câble les dépendances puis monte l'application — ou, si la base de
/// l'appareil ne s'ouvre plus sous sa clé, l'écran de secours, d'où l'on
/// repasse ici.
Future<void> _start() async {
  try {
    await configureDependencies();
    // Les pièces d'une session interrompue sans déconnexion (application
    // tuée, poste éteint) ne survivent pas au redémarrage.
    await getIt<EphemeralAttachmentCache>().purge();
  } on UnreadableDeviceDatabaseException catch (error) {
    debugPrint('$error');
    // L'injection s'est arrêtée à mi-chemin : la recommencer exige un
    // conteneur vide.
    await getIt.reset();
    runApp(
      LocalDataRecoveryApp(
        onRetry: _start,
        onReset: () async {
          await error.discardUnreadableFiles();
          await _start();
        },
      ),
    );
    return;
  }
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthBloc _authBloc;
  late final AcademicYearContextBloc _academicYearContextBloc;
  late final ForgotPasswordBloc _forgotPasswordBloc;
  late final SyncStatusCubit _syncStatusCubit;
  late final PaymentAnomaliesCubit _paymentAnomaliesCubit;
  late final SchoolIdentityCubit _schoolIdentityCubit;
  late final MySchoolsCubit _mySchoolsCubit;
  late final GoRouter _router;

  /// Créée une fois : un analyseur neuf à chaque reconstruction ferait
  /// invalider au `Router` une analyse en cours.
  late final RouterConfig<Object> _routerConfig =
      ReflectedRecordsParser.configOf(_router);

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>()..add(const AuthCheckRequested());
    // Contrairement à l'ex-bootstrap (lecture Hive spéculative avant même
    // l'auth), la résolution ne peut démarrer qu'une fois le schoolId connu
    // (`CurrentUserContext`, posé par l'auth) : rien à déclencher ici, le
    // redirect du router reste de toute façon bloqué sur `isAuthLoading`
    // jusqu'à la transition `authenticated` ci-dessous.
    _academicYearContextBloc = getIt<AcademicYearContextBloc>();
    _forgotPasswordBloc = getIt<ForgotPasswordBloc>();
    // Cubit global de synchro : instance unique app-lifetime, fournie à tout
    // l'arbre via `.value` (top bar + écrans write-path la lisent par contexte).
    _syncStatusCubit = getIt<SyncStatusCubit>();
    _paymentAnomaliesCubit = getIt<PaymentAnomaliesCubit>()..refresh();
    // Identité de l'établissement : rien à charger avant l'auth (le
    // schoolId vient de la session), la lecture est déclenchée par la
    // transition `authenticated` ci-dessous.
    _schoolIdentityCubit = getIt<SchoolIdentityCubit>();
    _mySchoolsCubit = getIt<MySchoolsCubit>();
    _router = AppRouter.createRouter(_authBloc, _academicYearContextBloc);
  }

  /// Balaie les fichiers du cache éditique que l'index ne désigne plus.
  ///
  /// Volontairement **muet et sans effet visible** : c'est de l'hygiène de
  /// disque, jamais une raison de retarder une ouverture de session ni
  /// d'afficher quoi que ce soit. Passe par le cache et non par le magasin,
  /// seul moyen d'être sûr qu'aucune écriture n'est en cours — un fichier tout
  /// juste scellé, ligne pas encore insérée, serait sinon pris pour un
  /// orphelin.
  Future<void> _reclaimEditiqueCacheOrphans() async {
    try {
      // D'ABORD ce qu'une ouverture de session décide du cache : un profil sans
      // droit l'efface entièrement (ADR-012 D-7, RG-012-4). Un changement
      // d'école ne l'efface plus : les écoles du poste coexistent
      // (MULTI_ECOLE_PLAN.md §10.1). Réclamer des orphelins avant cette
      // décision les aurait épargnés le temps d'un cycle.
      await getIt<EditiqueCacheSessionGuard>().onSessionOpened();
      await getIt<EditiqueDocumentCache>().reclaimOrphans();
    } catch (_) {
      // Cache indisponible, plateforme absente : sans conséquence.
    }
  }

  /// Ce qu'une ouverture de session décide du vivier de préinscriptions.
  ///
  /// `ref_pre_enrollments` ne porte pas de colonne `school_id` : sur une
  /// tablette réaffectée, la recherche PRE continuait de proposer les candidats
  /// de l'établissement précédent. La garde efface le vivier ET rembobine le
  /// flux — cette table étant, depuis la bascule dure du seed vers le local, la
  /// seule source d'amorçage d'un brouillon, une purge sans rembobinage rendrait
  /// ses lignes définitivement inatteignables.
  ///
  /// Déclenché AVANT le cycle de pull, et **réellement avant** : les deux
  /// partaient en `unawaited`, l'un derrière l'autre, ce qui n'ordonne rien.
  ///
  /// ⚠️ La docstring affirmait ici que l'ordre inverse « ne serait pas faux
  /// pour autant », au motif que la purge rembobine tout le flux. Le
  /// raisonnement tient pour un pull qui aurait fini ; il tombe pour un pull
  /// qui s'entrelace. La purge est en deux temps — vider la table, puis
  /// rembobiner — et un cycle de préinscriptions qui insère ses lignes juste
  /// avant le premier temps, puis écrit son curseur keyset juste après le
  /// second, laisse exactement ce que la garde existe à interdire : une table
  /// vide derrière un curseur avancé. Le serveur répond « rien de neuf » pour
  /// toujours, et `ref_pre_enrollments` étant depuis la bascule dure la seule
  /// source d'amorçage d'un brouillon PRE, ces préinscriptions ne reviennent
  /// jamais.
  ///
  /// La fenêtre est étroite — quelques opérations SQLite locales contre un
  /// aller-retour réseau — mais elle s'est élargie avec le lot précédent : la
  /// garde purge désormais aussi quand le marqueur d'école est ABSENT, c'est-à-
  /// dire au premier démarrage de tout le parc après cette mise à jour, et non
  /// plus sur la seule tablette réaffectée.
  Future<void> _guardPreEnrollmentsSchoolThenSync() async {
    await _guardPreEnrollmentsSchool();
    // Jetons frais ou repli offline : dans les deux cas, pousse l'outbox en
    // attente et recalcule la pastille de synchro (D-05, réconciliation
    // silencieuse au retour réseau si offline) — puis TIRE (ADR-015 F0).
    //
    // Le cycle de pull n'avait qu'un seul déclencheur, la transition hors-ligne
    // → en ligne : une tablette allumée le matin dans une école déjà couverte
    // en Wi-Fi n'exécutait aucun cycle de coordinateur de toute la journée.
    // Arme aussi le battement de la file (lot 2) : la cadence est portée par
    // `syncOnLogin` lui-même, pour qu'il n'y ait qu'un seul fil de session à ne
    // pas oublier ici.
    await _syncStatusCubit.syncOnLogin();
  }

  Future<void> _guardPreEnrollmentsSchool() async {
    try {
      await getIt<PreEnrollmentsSchoolGuard>().onSessionOpened();
    } catch (_) {
      // Base indisponible : sans conséquence sur la session.
    }
  }

  /// Une session reprise hors ligne n'a pas toujours la liste des écoles — la
  /// première fois après une mise à jour, l'appareil n'en a aucune copie. Sans
  /// relecture, le sélecteur manquerait jusqu'au redémarrage.
  void _reloadMySchools() {
    final status = _authBloc.state.status;
    if (status == AuthStatus.authenticated ||
        status == AuthStatus.choosingSchool) {
      unawaited(_mySchoolsCubit.load());
    }
  }

  @override
  void dispose() {
    _academicYearContextBloc.close();
    _forgotPasswordBloc.close();
    _authBloc.close();
    _syncStatusCubit.close();
    _paymentAnomaliesCubit.close();
    _schoolIdentityCubit.close();
    _mySchoolsCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<AcademicYearContextBloc>.value(
          value: _academicYearContextBloc,
        ),
        BlocProvider<ForgotPasswordBloc>.value(value: _forgotPasswordBloc),
        BlocProvider<SyncStatusCubit>.value(value: _syncStatusCubit),
        // Anomalies d'encaissement (ADR-012 D-5, amendé). La relecture est
        // pilotée par le cubit lui-même, abonné à la FIN de chaque flush :
        // c'est la transaction d'ACK qui écrit l'anomalie, et aucune transition
        // de connectivité n'encadre correctement ce moment.
        BlocProvider<PaymentAnomaliesCubit>.value(
          value: _paymentAnomaliesCubit,
        ),
        BlocProvider<SchoolIdentityCubit>.value(value: _schoolIdentityCubit),
        BlocProvider<MySchoolsCubit>.value(value: _mySchoolsCubit),
      ],
      child: MultiBlocListener(
        listeners: [
          // Les écoles du compte : relues à chaque arrivée dans une école ou
          // devant leur liste, oubliées à la déconnexion.
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) =>
                previous.status != current.status,
            listener: (context, state) {
              if (state.isSignedIn) {
                unawaited(_mySchoolsCubit.load());
              } else if (state.status == AuthStatus.unauthenticated) {
                _mySchoolsCubit.clear();
              }
            },
          ),
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) =>
                previous.status != current.status,
            listener: (context, state) {
              if (state.status == AuthStatus.authenticated) {
                // Un seul événement, en ligne comme hors-ligne (ADR-010
                // D-01/D-02) : le repository lit d'abord le référentiel local
                // et ne tente un pull réseau que s'il est absent — jamais de
                // fetch distant voué à l'échec en offline.
                _academicYearContextBloc.add(
                  const AcademicYearContextRequested(),
                );
                // La garde du vivier de préinscriptions PUIS le cycle, dans
                // cet ordre et jamais en parallèle : lancés tous deux sans
                // attente, ils s'entrelaçaient, et l'entrelacement perdait des
                // préinscriptions pour de bon (cf.
                // `_guardPreEnrollmentsSchoolThenSync`).
                //
                // L'ensemble reste en `unawaited` : la porte de navigation ne
                // dépend que du contexte académique demandé juste au-dessus, et
                // rien — ni disque ni réseau — ne doit la retarder. Ce qui est
                // ordonné, c'est la paire, pas son rapport à l'écran.
                unawaited(_guardPreEnrollmentsSchoolThenSync());
                // Entretien du cache de restitution éditique (ADR-012 D-7) :
                // réclame les fichiers chiffrés qu'aucune ligne d'index ne
                // désigne plus. Une purge d'école interrompue en laisse — des
                // octets invisibles à la comptabilité de budget, que plus rien
                // ne réclamerait. Ici plutôt qu'au démarrage : c'est le premier
                // instant où l'identité est connue, donc le seul endroit où la
                // garde de rôle du lot L3.6 pourra s'interposer sans que ce
                // crochet ait à être déplacé. Ni clé ni répertoire ne sont
                // touchés par ce balayage.
                unawaited(_reclaimEditiqueCacheOrphans());
                // Pièces du personnel : un compte sans `hr.document.read` ne
                // retrouve pas les copies qu'un autre a ouvertes.
                unawaited(getIt<StaffDocumentSessionGuard>().onSessionOpened());
                // Nom et ville de l'école : le référentiel local peut déjà les
                // porter (session rouverte hors ligne) ou être pullé dans la
                // foulée par le contexte académique — d'où la relecture au
                // retour réseau plus bas.
                unawaited(_schoolIdentityCubit.load());
                // Les anomalies d'encaissement de l'école qui vient d'être
                // attachée : la relecture d'`initState` est partie avant toute
                // école (MULTI_ECOLE_PLAN.md §10.2), sur une base absente.
                unawaited(_paymentAnomaliesCubit.refresh());
                return;
              }

              // TOUTE autre issue coupe le battement, pas seulement
              // `unauthenticated` : un logout dont le nettoyage local échoue
              // émet `failure` alors que les jetons sont DÉJÀ effacés, et le
              // routeur affiche la connexion. Ne fermer que sur
              // `unauthenticated` laissait le battement tourner toute la vie du
              // processus contre une session morte, sans aucun chemin de retour.
              _syncStatusCubit.onSessionClosed();

              if (state.status == AuthStatus.unauthenticated ||
                  state.status == AuthStatus.switching) {
                _academicYearContextBloc.add(
                  const AcademicYearContextResetRequested(),
                );
                // Sans cela, une reconnexion sur une autre école garderait le
                // nom de la précédente le temps du rechargement.
                _schoolIdentityCubit.clear();
              }
            },
          ),
          // Session rejetée côté serveur (401/403) pendant le pull référentiel
          // → logout. Le couplage contexte académique→auth passe par
          // main.dart (sens unique, comme auth→contexte académique).
          BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
            listenWhen: (previous, current) =>
                !previous.sessionExpired && current.sessionExpired,
            listener: (context, state) =>
                _authBloc.add(const AuthLogoutRequested()),
          ),
          // Retour réseau après une période hors-ligne : re-résout le contexte
          // académique (le référentiel a pu changer pendant la coupure — le
          // PullCoordinator le rafraîchit déjà en local, mais l'instance
          // globale de ce Bloc ne le relirait pas d'elle-même).
          BlocListener<SyncStatusCubit, SyncStatusState>(
            listenWhen: (previous, current) =>
                previous.status == SyncStatus.offline &&
                current.status != SyncStatus.offline,
            listener: (context, state) {
              _academicYearContextBloc.add(
                const AcademicYearContextRequested(),
              );
              unawaited(_schoolIdentityCubit.load());
              _reloadMySchools();
            },
          ),
          // Un cycle de pull vient de ramener des données : le référentiel a pu
          // apporter le nom, la ville ou le SCEAU de l'école, dont les octets
          // sont tirés à l'intérieur même du pull référentiel — donc déjà
          // rangés quand ce marqueur bouge.
          //
          // Sans ce troisième déclencheur, un logo déposé après la première
          // ouverture de session n'apparaîtrait qu'au lancement suivant : les
          // deux autres signaux sont des transitions (session, retour réseau)
          // qu'une tablette posée sur le Wi-Fi de l'école ne revoit jamais.
          //
          // Ne coûte un rendu que si quelque chose a changé — l'état d'identité
          // s'égalise sur le nom et sur l'EMPREINTE du sceau, jamais sur ses
          // octets.
          BlocListener<SyncStatusCubit, SyncStatusState>(
            listenWhen: (previous, current) =>
                previous.lastSyncAtMs != current.lastSyncAtMs,
            listener: (context, state) {
              unawaited(_schoolIdentityCubit.load());
              if (_mySchoolsCubit.state.schools == null) _reloadMySchools();
            },
          ),
        ],
        // Troisième déclencheur global de la boucle de synchro (les deux
        // autres événementiels : ouverture de session et retour réseau ; le
        // quatrième est le battement). Aucun délai du moteur ne relance quoi
        // que ce soit — un backoff ou une dépendance qui repousse une entrée ne
        // fait que la rendre *éligible* — et une tablette posée sur le Wi-Fi de
        // l'école ne voit jamais de transition réseau. La reprise au premier
        // plan est le signal qui rattrape le retard immédiatement, sans
        // attendre le prochain tic.
        //
        // Gardé sur la session : sur l'écran de connexion il n'y a ni jetons ni
        // file à pousser. Le cubit s'en garderait de lui-même (sonde de
        // crédentiels), mais un cycle qu'on sait vide ne mérite pas d'être
        // lancé. L'anti-rafale, elle, est dans le cubit — c'est sa politique,
        // pas celle de la racine.
        child: SyncLifecycleObserver(
          onResume: () {
            // Le battement d'abord : il ne dépend pas de la session (le cubit
            // réconcilie les deux conditions lui-même) et un cycle de reprise
            // qui échoue ne doit pas laisser la file sans relance périodique.
            _syncStatusCubit.onForeground();
            if (_authBloc.state.status != AuthStatus.authenticated) return;
            unawaited(_syncStatusCubit.syncOnResume());
          },
          onPause: _syncStatusCubit.onBackground,
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            scrollBehavior: const AppScrollBehavior(),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            locale: const Locale('fr'),
            supportedLocales: AppLocalizations.supportedLocales,
            onGenerateTitle: (context) =>
                AppLocalizations.of(context)!.schoolApp,
            theme: AppTheme.light,
            // Les fiches en lecture ouvertes par `push` prennent leur adresse
            // (F5, favori) ; l'encaissement jamais.
            routerConfig: _routerConfig,
            // Bandeau global au-dessus de toutes les routes : dégradation de
            // session offline (ADR-010 D-08). Le bandeau « données en cache »
            // de l'ex-bootstrap est retiré (plus de distinction local/distant
            // séparée à ce niveau) — le statut réseau global reste signalé par
            // le `SyncIndicator` de la top bar.
            // Deux bandeaux globaux, empilés du plus contraignant au moins :
            // l'anomalie d'argent (non dismissible, ADR-012) prime sur la
            // dégradation de session (informative, ADR-010).
            //
            // La photo des élèves est posée ici, au-dessus de toutes les
            // routes : tout avatar qui la demande la trouve, ceux qui ne la
            // demandent pas gardent leurs initiales.
            //
            // Sur le web, le tout sous le voile « Connexion requise » : la
            // version web est en ligne seulement. Un nouveau déploiement s'y
            // annonce par un bandeau « Recharger », et les onglets d'un même
            // navigateur, qui partagent la session, se tiennent d'accord.
            //
            // Le texte s'agrandit avec le réglage du système, jusqu'à ×1,3.
            //
            // Hors prod, un badge d'angle « DEV » / « STG » coiffe le tout,
            // voile compris.
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: AppTypography.maxTextScaleFactor,
              child: PointerKindScope(
                child: EnvironmentBanner(
                  config: getIt<EnvConfig>(),
                  child: WebOnlineGate(
                    connectivity: getIt<ConnectivityService>(),
                    child: AppUpdateScope(
                      child: DesktopUpdateScope(
                        enabled: getIt.isRegistered<DesktopUpdateContext>(),
                        router: _router,
                        createCubit: () => createDesktopUpdateCubit(
                          getIt,
                          getIt<DesktopUpdateContext>(),
                          syncNow: _syncStatusCubit.syncNow,
                        ),
                        onQuit: quitDesktopApp,
                        child: TabSessionSync(
                          child: PersonPhotoScope(
                            source: getIt<StudentPhotoRegistry>(),
                            child: PaymentAnomalyBanner(
                              child: SessionDegradationBanner(
                                child: child ?? const SizedBox.shrink(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:dartz/dartz.dart' show Either, Left;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:school_app_flutter/features/auth/data/services/school_switcher.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/auth/data/services/auth_session_manager.dart';
import 'package:school_app_flutter/features/auth/domain/entities/auth_session.dart';
import 'package:school_app_flutter/features/auth/domain/entities/session_mode.dart';
import 'package:school_app_flutter/features/auth/domain/session_revocation_bus.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/check_auth_status_use_case.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/login_use_case.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/logout_use_case.dart';
import 'package:school_app_flutter/features/auth/domain/usecases/reset_password_use_case.dart';
import 'package:school_app_flutter/features/auth/domain/repositories/auth_repository.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';

/// Sentinelle du `copyWith` de [AuthState] : distingue « ne touche pas au
/// champ » de « pose `null` », désormais une valeur significative.
const Object _unchanged = Object();

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final CheckAuthStatusUseCase _checkAuthStatusUseCase;
  final LogoutUseCase _logoutUseCase;
  final ResetPasswordUseCase _resetPasswordUseCase;
  final AuthRepository _repository;
  final AuthSessionManager _sessionManager;
  final SessionRevocationBus? _revocationBus;
  final SchoolSwitcher? _schoolSwitcher;

  /// Rend la main une fois les écrans de l'école quittée démontés.
  final Future<void> Function()? _screensClosed;

  /// Ce compte a-t-il plusieurs écoles où entrer ? Demandé après chaque
  /// connexion : une seule école s'ouvre directement.
  final Future<bool> Function()? _hasSchoolChoice;

  /// Recalcul périodique de la dégradation (ADR-010 D-08). Sans réseau.
  Timer? _freshnessTimer;

  /// Abonnement au bus de révocation (D-09) : le guardian (boucle de synchro)
  /// wipe la session et publie → on repasse `unauthenticated`.
  StreamSubscription<void>? _revocationSub;

  /// Cadence du recalcul de fraîcheur (le mode évolue lentement, à l'échelle
  /// des jours — un tick fréquent est inutile).
  static const Duration _freshnessInterval = Duration(minutes: 5);

  AuthBloc({
    required LoginUseCase loginUseCase,
    required CheckAuthStatusUseCase checkAuthStatusUseCase,
    required LogoutUseCase logoutUseCase,
    required ResetPasswordUseCase resetPasswordUseCase,
    required AuthRepository repository,
    required AuthSessionManager sessionManager,
    SessionRevocationBus? revocationBus,
    SchoolSwitcher? schoolSwitcher,
    Future<void> Function()? screensClosed,
    Future<bool> Function()? hasSchoolChoice,
  }) : _loginUseCase = loginUseCase,
       _checkAuthStatusUseCase = checkAuthStatusUseCase,
       _logoutUseCase = logoutUseCase,
       _resetPasswordUseCase = resetPasswordUseCase,
       _repository = repository,
       _sessionManager = sessionManager,
       _revocationBus = revocationBus,
       _schoolSwitcher = schoolSwitcher,
       _screensClosed = screensClosed,
       _hasSchoolChoice = hasSchoolChoice,
       super(AuthState.initial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthResetPasswordRequested>(_onAuthResetPasswordRequested);
    on<AuthFreshnessTick>(_onFreshnessTick);
    on<AuthSessionRevoked>(_onSessionRevoked);
    on<AuthSessionEndedElsewhere>(_onSessionEndedElsewhere);
    on<AuthRefreshExpired>(_onRefreshExpired);
    on<AuthSchoolEntered>(_onSchoolEntered);
    on<AuthSchoolListRequested>(_onSchoolListRequested);
    _revocationSub = _revocationBus?.stream.listen(
      (_) => add(const AuthSessionRevoked()),
    );
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));

    final result = await _checkAuthStatusUseCase();
    await result.fold(
      (failure) async => emit(
        AuthState(
          status: AuthStatus.unauthenticated,
          errorMessage: failure.message,
        ),
      ),
      (session) async {
        if (session == null) {
          // Invariant « unauthenticated ⇒ zéro jeton vivant » (revue I3) : un
          // refresh ACTIF résiduel (session offline tuée par un restart —
          // access vide → session nulle ici) serait sinon minté en arrière-
          // plan par la boucle de synchro pendant que l'écran de login est
          // affiché, puis rouvrirait la session SANS mot de passe au prochain
          // démarrage. Le wipe ordinaire re-consigne ce refresh sous son uid :
          // la resync silencieuse reste disponible au prochain login offline.
          try {
            await _sessionManager.wipeSession();
          } catch (_) {
            // Best-effort : storage indisponible → la sonde de crédentiels
            // (défensive) bloquera de toute façon la boucle.
          }
          emit(const AuthState(status: AuthStatus.unauthenticated));
          return;
        }
        // L'école de la session s'attache avant tout le reste
        // (MULTI_ECOLE_PLAN.md §10.2) : sans elle, aucun écran n'a de base. Si
        // son fichier ne s'ouvre pas, retour à la connexion, jetons effacés —
        // même invariant qu'une session absente (revue I3).
        try {
          await _sessionManager.attachSchool(session.user.schoolId);
        } catch (_) {
          try {
            await _sessionManager.wipeSession();
          } catch (_) {
            // Best-effort, comme ci-dessus.
          }
          emit(const AuthState(status: AuthStatus.unauthenticated));
          return;
        }
        // Amorce l'uid depuis le token store AVANT tout accès aux écrans
        // d'écriture (ADR-010 D-05) : couvre le cold-start où `auth_local` n'a
        // pas de ligne de session (montée de version) — `evaluateFreshness` le
        // confirmera depuis `auth_local` s'il existe. Sans ça, une écriture
        // offline partirait avec `authorId` null → 403 terminal (cash bloqué).
        _sessionManager.primeCurrentUser(
          session.user.id,
          schoolId: session.user.schoolId,
          // Amorce aussi l'ensemble effectif : la boucle de synchro démarre
          // avant tout tick de fraîcheur, et sans lui elle tirerait des
          // ressources que ce compte n'a pas le droit de lire.
          permissions: session.permissions,
        );
        // Session valide en storage : dériver le mode de dégradation courant.
        final eval = await _sessionManager.evaluateFreshness();
        if (eval != null && eval.refreshExpired) {
          await _sessionManager.wipeSession();
          emit(const AuthState(status: AuthStatus.unauthenticated));
          return;
        }
        emit(
          AuthState(
            status: await _isOnSchoolList()
                ? AuthStatus.choosingSchool
                : AuthStatus.authenticated,
            user: session.user,
            sessionMode: eval?.mode ?? SessionMode.normal,
            permissions: await _effectivePermissions(session),
          ),
        );
        _startFreshnessTimer();
      },
    );
  }

  /// Où mène une connexion : dans l'unique école, ou devant leur liste (R1).
  Future<AuthStatus> _statusAfterLogin() async {
    try {
      if (!await (_hasSchoolChoice?.call() ?? Future.value(false))) {
        return AuthStatus.authenticated;
      }
      await _sessionManager.leaveForSchoolList();
      return AuthStatus.choosingSchool;
    } catch (_) {
      return AuthStatus.authenticated;
    }
  }

  Future<bool> _isOnSchoolList() async {
    if (_hasSchoolChoice == null) return false;
    try {
      return await _sessionManager.isOnSchoolList();
    } catch (_) {
      return false;
    }
  }

  /// Ensemble à afficher pour cette session : celui de la réponse s'il a été
  /// COMMUNIQUÉ, sinon la copie durable du compte.
  ///
  /// Applique à l'écran la règle « absent ≠ vide » que toutes les couches de
  /// persistance appliquent déjà (`recordOnlineLogin` fusionne avec l'existant,
  /// `updatePermissions` et `updateTokens` ne font rien sur `null`). Sans elle,
  /// une réponse qui omet le champ vidait la grille de modules et faisait
  /// rediriger toutes les routes de la coquille vers l'accueil, jusqu'à ce que
  /// le tick de fraîcheur relise la base — jusqu'à cinq minutes plus tard.
  ///
  /// Un `null` qui SURVIT à ce repli dit « jamais renseigné », et se propage
  /// tel quel : c'est l'état tri-état attendu (ADR-014), pas un retrait.
  Future<List<String>?> _effectivePermissions(AuthSession session) async {
    final communicated = session.permissions;
    if (communicated != null) return communicated;
    return _sessionManager.currentPermissions();
  }

  /// Plancher d'affichage du spinner de connexion (spec Connexion §07).
  static const _minSubmitDelay = Duration(milliseconds: 400);

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final loginFuture = _loginUseCase(
      email: event.email,
      password: event.password,
    );
    await Future<void>.delayed(_minSubmitDelay);
    final result = await loginFuture;

    await result.fold(
      (failure) => _handleOnlineLoginFailure(event, failure, emit),
      (session) async {
        emit(
          AuthState(
            status: await _statusAfterLogin(),
            user: session.user,
            permissions: await _effectivePermissions(session),
          ),
        );
        _startFreshnessTimer();
      },
    );
  }

  /// Repli offline (ADR-010 D-01/D-02) : si le login online échoue faute de
  /// réseau **et** que l'utilisateur a déjà été vu online sur ce device, on
  /// tente une vérification locale du mot de passe.
  Future<void> _handleOnlineLoginFailure(
    AuthLoginRequested event,
    Failure failure,
    Emitter<AuthState> emit,
  ) async {
    if (failure is! NetworkFailure) {
      emit(
        AuthState(
          status: AuthStatus.failure,
          errorMessage: failure.message,
          errorKind: _mapFailureToKind(failure),
        ),
      );
      return;
    }

    final seen = await _repository.hasLocalUser(event.email);
    if (!seen) {
      // Jamais connecté online ici → le login offline est impossible (D-01).
      // Le bandeau doit l'expliquer (≠ simple panne réseau) : sinon l'agent
      // retente en boucle un login qui ne peut pas aboutir sans réseau.
      emit(
        AuthState(
          status: AuthStatus.failure,
          errorMessage: failure.message,
          errorKind: AuthErrorKind.offlineFirstLoginRequired,
        ),
      );
      return;
    }

    final offline = await _repository.loginOffline(
      email: event.email,
      password: event.password,
    );
    await offline.fold(
      (offFailure) async => emit(
        AuthState(
          status: AuthStatus.failure,
          errorMessage: offFailure.message,
          errorKind: _mapOfflineFailureToKind(offFailure),
        ),
      ),
      (snapshot) async {
        emit(
          AuthState(
            status: await _statusAfterLogin(),
            user: snapshot.session.user,
            sessionMode: snapshot.mode,
            isOffline: true,
            permissions: snapshot.session.permissions,
          ),
        );
        _startFreshnessTimer();
      },
    );
  }

  AuthErrorKind _mapFailureToKind(Failure failure) {
    if (failure is InvalidCredentialsFailure) {
      return AuthErrorKind.invalidCredentials;
    }
    if (failure is NetworkFailure) return AuthErrorKind.network;
    if (failure is NoSchoolFailure) return AuthErrorKind.noSchool;
    if (failure is ServerFailure) return AuthErrorKind.server;
    return AuthErrorKind.generic;
  }

  /// Mapping des refus du **login offline** (`AuthSessionManager.loginOffline`) :
  /// un `AuthFailure` sur ce chemin signifie fenêtre offline close (borne
  /// dépassée, ou brûlée par une révocation D-09) → reconnexion online exigée.
  /// Le mot de passe incorrect reste `invalidCredentials` (même bandeau
  /// qu'online — l'agent n'a pas à savoir qui a vérifié).
  AuthErrorKind _mapOfflineFailureToKind(Failure failure) {
    if (failure is AuthFailure) return AuthErrorKind.offlineWindowExpired;
    return _mapFailureToKind(failure);
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final result = await _logoutUseCase();
    result.fold(
      (failure) => emit(
        AuthState(status: AuthStatus.failure, errorMessage: failure.message),
      ),
      (_) {
        _stopFreshnessTimer();
        emit(const AuthState(status: AuthStatus.unauthenticated));
      },
    );
  }

  Future<void> _onAuthResetPasswordRequested(
    AuthResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final result = await _resetPasswordUseCase(
      email: event.email,
      newPassword: event.newPassword,
      otpToken: event.otpToken,
    );

    result.fold(
      (failure) => emit(
        AuthState(status: AuthStatus.failure, errorMessage: failure.message),
      ),
      (_) {
        // Cohérent avec les autres sorties de session (logout/revoked) : clear
        // du user + arrêt du timer de fraîcheur (piège #1 CLAUDE.md auth).
        _stopFreshnessTimer();
        emit(const AuthState(status: AuthStatus.unauthenticated));
      },
    );
  }

  // ── Session offline : fraîcheur / révocation / horloge (ADR-010) ─────────────

  Future<void> _onFreshnessTick(
    AuthFreshnessTick event,
    Emitter<AuthState> emit,
  ) async {
    if (!state.isSignedIn) return;
    final eval = await _sessionManager.evaluateFreshness();
    if (eval == null) return;
    if (eval.refreshExpired) {
      add(const AuthRefreshExpired());
      return;
    }
    // Une session ouverte OFFLINE qui a eu un contact serveur réel depuis
    // (resynchronisation silencieuse post-déconsignation, V1.1) n'est plus
    // « hors ligne » : le bandeau tombe. Seul un contact réel l'éteint (D-08).
    final clearOffline = state.isOffline && eval.hadServerContact;
    // Les permissions ne descendent qu'au login et au refresh (ADR-014 §4) : le
    // refresh se produit en arrière-plan, sans rien émettre ici. Sans cette
    // relecture, un changement de droits n'atteindrait l'écran qu'au prochain
    // démarrage.
    //
    // `evaluateFreshness` a déjà rendu la main plus haut s'il n'y a pas de
    // session locale : à ce point, un `null` vient donc de la COLONNE, et dit
    // « jamais renseigné » — un état à propager tel quel, puisque l'écran qui
    // en découle (« reconnectez-vous ») n'est pas celui du retrait de droits.
    final permissions = await _sessionManager.currentPermissions();
    final permissionsChanged = !listEquals(permissions, state.permissions);
    if (eval.mode != state.sessionMode || clearOffline || permissionsChanged) {
      emit(
        state.copyWith(
          sessionMode: eval.mode,
          isOffline: clearOffline ? false : null,
          permissions: permissionsChanged ? permissions : _unchanged,
        ),
      );
    }
  }

  Future<void> _onSessionRevoked(
    AuthSessionRevoked event,
    Emitter<AuthState> emit,
  ) async {
    _stopFreshnessTimer();
    // La session a déjà été wipée par le guardian (après flush, D-11).
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  void _onSessionEndedElsewhere(
    AuthSessionEndedElsewhere event,
    Emitter<AuthState> emit,
  ) {
    if (!state.isSignedIn) return;
    _stopFreshnessTimer();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  Future<void> _onRefreshExpired(
    AuthRefreshExpired event,
    Emitter<AuthState> emit,
  ) async {
    _stopFreshnessTimer();
    await _sessionManager.wipeSession();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  Future<void> _onSchoolEntered(
    AuthSchoolEntered event,
    Emitter<AuthState> emit,
  ) async {
    final switcher = _schoolSwitcher;
    final departure = state;
    if (switcher == null || !departure.isSignedIn) return;
    _stopFreshnessTimer();
    // Le routeur quitte l'école sur ce statut : un écran de A encore monté à
    // l'ouverture de B écrirait dans la base de B.
    emit(
      departure.copyWith(
        status: AuthStatus.switching,
        landing: event.landing,
        errorKind: null,
        errorMessage: null,
      ),
    );
    await _screensClosed?.call();
    Either<Failure, AuthSession> result;
    try {
      result = await switcher.enter(event.entry);
    } catch (_) {
      result = const Left(StorageFailure());
    }
    // La session a pu se fermer entre-temps (révocation, déconnexion).
    if (state.status != AuthStatus.switching) return;
    result.fold(
      (failure) => emit(
        departure.copyWith(
          errorKind: AuthErrorKind.schoolSwitchFailed,
          errorMessage: failure.message,
          landing: null,
        ),
      ),
      (session) => emit(
        AuthState(
          status: AuthStatus.authenticated,
          user: session.user,
          sessionMode: departure.sessionMode,
          isOffline: event.entry.fresh == null,
          permissions: session.permissions,
          landing: event.landing,
        ),
      ),
    );
    _startFreshnessTimer();
  }

  Future<void> _onSchoolListRequested(
    AuthSchoolListRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state.status != AuthStatus.authenticated) return;
    try {
      await _sessionManager.leaveForSchoolList();
    } catch (_) {
      // Seul un redémarrage s'en apercevrait : il rouvrirait l'école.
    }
    if (state.status != AuthStatus.authenticated) return;
    emit(
      state.copyWith(
        status: AuthStatus.choosingSchool,
        landing: null,
        errorKind: null,
        errorMessage: null,
      ),
    );
  }

  void _startFreshnessTimer() {
    _freshnessTimer?.cancel();
    _freshnessTimer = Timer.periodic(
      _freshnessInterval,
      (_) => add(const AuthFreshnessTick()),
    );
  }

  void _stopFreshnessTimer() {
    _freshnessTimer?.cancel();
    _freshnessTimer = null;
  }

  @override
  Future<void> close() {
    _stopFreshnessTimer();
    _revocationSub?.cancel();
    return super.close();
  }
}

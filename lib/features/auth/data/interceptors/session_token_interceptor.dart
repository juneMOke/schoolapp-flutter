import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_scope.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/school_access.dart';
import 'package:school_app_flutter/features/auth/data/interceptors/server_contact_interceptor.dart';
import 'package:school_app_flutter/features/auth/data/jwt_claims.dart';
import 'package:school_app_flutter/features/auth/data/services/token_refresher.dart';
import 'package:school_app_flutter/features/auth/data/services/token_storage_service.dart';

/// Attache à chaque requête authentifiée le jeton **de l'école ouverte**, ou ne
/// l'envoie pas.
///
/// Trois cas retiennent une requête : l'école a changé depuis qu'elle a été
/// demandée ; le travail qui la porte appartient à une école fermée ; le jeton
/// en place est celui d'une autre école et n'a pas pu être aligné. Dans le
/// doute, rien ne part : la file attend.
///
/// Au retour, une réponse demandée sous une session fermée **n'est remise à
/// personne** : une vingtaine de dépôts lisent en ligne puis rangent en local,
/// et rangeraient les données de A dans la base de B.
class SessionTokenInterceptor extends Interceptor {
  final TokenStorageService _tokenStorage;
  final TokenRefresher _refresher;
  final CurrentUserContext _currentUser;
  final TenantScope _scope;
  final SchoolAccess _schoolAccess;

  SessionTokenInterceptor({
    required TokenStorageService tokenStorage,
    required TokenRefresher refresher,
    required CurrentUserContext currentUser,
    required TenantScope scope,
    required SchoolAccess schoolAccess,
  }) : _tokenStorage = tokenStorage,
       _refresher = refresher,
       _currentUser = currentUser,
       _scope = scope,
       _schoolAccess = schoolAccess;

  /// Clé `RequestOptions.extra` : numéro de la session sous laquelle la requête
  /// est partie.
  static const String generationExtra = 'sessionGeneration';

  /// L'école sous laquelle la requête est partie : le serveur la compare à
  /// celle du jeton (409 `SCHOOL_MISMATCH`).
  static const String schoolHeader = 'X-School-Id';
  static const String schoolMismatchCode = 'SCHOOL_MISMATCH';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['requiresAuth'] != true) return handler.next(options);

    // Relevés AVANT toute attente : c'est l'école de l'appelant.
    final generation = _currentUser.generation;
    final schoolId = _currentUser.schoolId;
    if (_scope.isStale) return handler.reject(_changed(options));

    try {
      var session = await _tokenStorage.readAuthSession();
      final usable =
          session != null &&
          session.accessToken.isNotEmpty &&
          JwtClaims.servesSchool(session.accessToken, schoolId);
      if (!usable) {
        // Mint PROACTIF (V1.1, revue adversariale) : après une déconsignation,
        // l'access est vide. Ne pas compter sur un 401 « header absent » du
        // serveur — certaines configs Spring répondent 403, que les handlers
        // d'outbox classent TERMINAL (SYNC_ERROR immédiat, argent compris).
        final minted = await _refresher.refresh();
        if (minted != null) session = await _tokenStorage.readAuthSession();
      }
      if (generation != _currentUser.generation || _scope.isStale) {
        return handler.reject(_changed(options));
      }
      if (session != null && session.accessToken.isNotEmpty) {
        if (!JwtClaims.servesSchool(session.accessToken, schoolId)) {
          return handler.reject(_notAligned(options, schoolId));
        }
        options.headers['Authorization'] = 'Bearer ${session.accessToken}';
        // Trace l'identité du JWT attaché : le ServerContactInterceptor ne doit
        // créditer un contact serveur qu'à l'utilisateur sous le JWT duquel la
        // requête est réellement partie (ADR-010, filtre d'identité).
        options.extra[ServerContactInterceptor.authUidExtra] = session.user.id;
      }
      options.extra[generationExtra] = generation;
      if (schoolId != null) options.headers[schoolHeader] = schoolId;
      return handler.next(options);
    } catch (error) {
      return handler.reject(
        DioException(
          requestOptions: options,
          error: error is Failure ? error : const StorageFailure(),
        ),
      );
    }
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _observeAccess(response);
    final options = response.requestOptions;
    final sentUnder = options.extra[generationExtra];
    if (sentUnder is int && sentUnder != _currentUser.generation) {
      return handler.reject(_orphaned(options));
    }
    handler.next(response);
  }

  /// Une lecture se redemande ; une écriture, elle, a été reçue par l'école
  /// d'avant : son sort est incertain pour l'écran qui l'attendait.
  static DioException _orphaned(RequestOptions options) => DioException(
    requestOptions: options,
    type: DioExceptionType.cancel,
    error: const {'GET', 'HEAD'}.contains(options.method.toUpperCase())
        ? const SchoolChangedFailure()
        : const UncertainOutcomeFailure(),
  );

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _observeAccess(err.response);
    handler.next(err);
  }

  void _observeAccess(Response<dynamic>? response) {
    if (response?.headers.value(SchoolAccess.header) !=
        SchoolAccess.revokedValue) {
      return;
    }
    final school = response!.requestOptions.headers[schoolHeader];
    if (school is String) _schoolAccess.markRevoked(school);
  }

  DioException _changed(RequestOptions options) => DioException(
    requestOptions: options,
    type: DioExceptionType.cancel,
    error: const SchoolChangedFailure(),
  );

  /// Pas de réponse HTTP : la file d'écritures y voit un envoi à refaire,
  /// jamais un refus.
  DioException _notAligned(RequestOptions options, String? schoolId) =>
      DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: _schoolAccess.isRevoked(schoolId)
            ? const SchoolAccessRevokedFailure()
            : const NetworkFailure(),
      );
}

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/offline/school_access.dart';
import 'package:school_app_flutter/features/auth/data/jwt_claims.dart';
import 'package:school_app_flutter/features/auth/data/models/login_response_model.dart';
import 'package:school_app_flutter/features/auth/data/services/auth_session_manager.dart';
import 'package:school_app_flutter/features/auth/data/services/token_storage_service.dart';
import 'package:school_app_flutter/features/auth/domain/entities/auth_session.dart';
import 'package:school_app_flutter/features/auth/domain/session_revocation_bus.dart';

/// Les jetons de l'école ouverte : rotation (`/auth/refresh`, ADR-010 §7.2) et
/// bascule (`/auth/switch-school`), avec **single-flight** — plusieurs 401
/// concurrents ne déclenchent qu'un appel.
///
/// Un appel en cours n'est partagé qu'au sein d'une MÊME session : une requête
/// de l'école B ne reçoit jamais le jeton demandé pour A. Rotation et bascule
/// passent l'une après l'autre : la rotation révoque le jeton présenté, et une
/// bascule lancée en même temps en présenterait un déjà mort.
///
/// Utilise un `Dio` **nu** (sans intercepteur d'auth/refresh) pour éviter toute
/// récursion.
class TokenRefresher {
  final Dio _bareDio;
  final TokenStorageService _tokenStorage;
  final AuthSessionManager _sessionManager;
  final SessionRevocationBus? _revocationBus;
  final SchoolAccess? _schoolAccess;
  final int Function() _now;

  Future<String?>? _inFlight;
  int _inFlightGeneration = -1;
  Future<void> _lane = Future<void>.value();

  TokenRefresher({
    required Dio bareDio,
    required TokenStorageService tokenStorage,
    required AuthSessionManager sessionManager,
    SessionRevocationBus? revocationBus,
    SchoolAccess? schoolAccess,
    int Function()? now,
  }) : _bareDio = bareDio,
       _tokenStorage = tokenStorage,
       _sessionManager = sessionManager,
       _revocationBus = revocationBus,
       _schoolAccess = schoolAccess,
       _now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  /// Renvoie un access token **de l'école ouverte**, ou `null` si rien n'a pu
  /// être obtenu — ou si la session a changé entre-temps. Coalesce les appels
  /// concurrents d'une même session.
  Future<String?> refresh() {
    final generation = _sessionManager.generation;
    final existing = _inFlight;
    if (existing != null && _inFlightGeneration == generation) return existing;
    final future = _exclusive(() => _doRefresh(generation));
    _inFlight = future;
    _inFlightGeneration = generation;
    // Réinitialise le verrou une fois l'appel terminé (succès comme échec),
    // sauf si une autre session l'a déjà repris.
    future.whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    });
    return future;
  }

  /// Demande les jetons de [schoolId] **sans rien enregistrer** : l'école
  /// ouverte ne bouge pas tant que l'appelant n'a pas basculé.
  Future<Either<Failure, AuthSession>> requestSchool(String schoolId) {
    final generation = _sessionManager.generation;
    return _exclusive(() async {
      if (generation != _sessionManager.generation) {
        return const Left(SchoolChangedFailure());
      }
      final refreshToken = await _tokenStorage.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        return const Left(AuthFailure('Aucun jeton de renouvellement'));
      }
      try {
        final session = await _postSwitch(refreshToken, schoolId);
        if (session == null) return const Left(ServerFailure());
        _schoolAccess?.markAllowed(schoolId);
        return Right(session);
      } on DioException catch (e) {
        if (isSchoolNotAllowed(e.response)) {
          _schoolAccess?.markRevoked(schoolId);
          return const Left(SchoolAccessRevokedFailure());
        }
        if (e.response?.statusCode == 401) {
          await _endSession(e.response, generation);
          return const Left(AuthFailure('Session refusée par le serveur'));
        }
        // Le serveur n'a pas pu être JOINT : seul cas où l'école peut s'ouvrir
        // hors ligne. Une réponse perdue ou un 503 laissent dans l'école de
        // départ — la bascule se redemande.
        if (e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout) {
          return const Left(NetworkFailure());
        }
        return const Left(ServerFailure());
      } catch (_) {
        return const Left(ServerFailure());
      }
    });
  }

  Future<T> _exclusive<T>(Future<T> Function() body) {
    final result = _lane.then((_) => body());
    _lane = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<String?> _doRefresh(int generation) async {
    if (generation != _sessionManager.generation) return null;
    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    // Le jeton en place est celui d'une autre école du compte (école ouverte
    // hors ligne) : la rotation conserverait cette école-là. On demande les
    // jetons de l'école ouverte.
    final openSchool = _sessionManager.openSchoolId;
    final aligning = !JwtClaims.servesSchool(refreshToken, openSchool);
    try {
      final session = aligning
          ? await _postSwitch(refreshToken, openSchool!)
          : await _postRefresh(refreshToken);
      if (session == null) return null;
      final applied = await _sessionManager.applyRefresh(
        session,
        generation: generation,
      );
      if (!applied) return null;
      _schoolAccess?.markAllowed(openSchool);
      return session.accessToken;
    } on DioException catch (e) {
      // Distinguer un refresh **définitivement rejeté** d'un **échec
      // transitoire** (réseau, timeout, proxy, serveur momentanément
      // injoignable). Ne détruire la session QUE dans le 1er cas : sinon un
      // simple blip réseau éjecterait un utilisateur au refresh parfaitement
      // valide, depuis n'importe quel écran.
      //
      // **Seul le 401 est un verdict du contrat.** Un 403 sans le code
      // `SCHOOL_NOT_ALLOWED` ne dit RIEN de la validité du jeton — il dit que
      // la requête n'a pas atteint le contrôleur (chaîne de sécurité mal
      // ouverte, ingress, WAF, portail Wi-Fi).
      if (isSchoolNotAllowed(e.response)) {
        if (generation == _sessionManager.generation) {
          _schoolAccess?.markRevoked(openSchool);
        }
      } else if (e.response?.statusCode == 401) {
        await _endSession(e.response, generation);
      }
      return null;
    } catch (_) {
      // Erreur non-réseau inattendue (ex. parsing) : ne pas wiper — on retente
      // au prochain 401. La requête d'origine échouera, la session survit.
      return null;
    }
  }

  Future<AuthSession?> _postRefresh(String refreshToken) async => _sessionOf(
    await _bareDio.post<Map<String, dynamic>>(
      AppConstants.refreshEndpoint,
      options: Options(headers: {'X-Refresh-Token': refreshToken}),
    ),
  );

  Future<AuthSession?> _postSwitch(
    String refreshToken,
    String schoolId,
  ) async => _sessionOf(
    await _bareDio.post<Map<String, dynamic>>(
      AppConstants.switchSchoolEndpoint,
      data: {'schoolId': schoolId},
      options: Options(headers: {'X-Refresh-Token': refreshToken}),
    ),
  );

  AuthSession? _sessionOf(Response<Map<String, dynamic>> response) {
    final data = response.data;
    if (data == null) return null;
    return LoginResponseModel.fromJson(data).toAuthSession(nowMs: _now());
  }

  /// Refus définitif → fermeture de LA session qui a présenté ce jeton : un 401
  /// tardif de l'école A ne ferme pas B.
  ///
  /// La fenêtre offline (m4) n'est brûlée QUE si le rejet porte la signature de
  /// NOTRE API (corps JSON structuré avec un `message`) : un portail captif
  /// répond souvent 401 en HTML, et brûler là-dessus enverrait l'agent en zone
  /// blanche (login offline refusé).
  Future<void> _endSession(Response<dynamic>? response, int generation) async {
    final ended = await _sessionManager.wipeSession(
      revokeOfflineWindow: _looksLikeApiRejection(response?.data),
      ifGeneration: generation,
    );
    if (ended) _revocationBus?.notifyRevoked();
  }

  /// Le serveur refuse CETTE école à ce compte, pas le compte lui-même.
  static bool isSchoolNotAllowed(Response<dynamic>? response) =>
      response?.statusCode == 403 &&
      ApiErrorParser.detailCodeOf(response) == SchoolAccess.notAllowedCode;

  /// Vrai si le corps d'erreur porte la signature de **notre** API
  /// (`ApiErrorResponse` = `{timestamp,status,error,message}`) et non celle
  /// d'une couche intermédiaire.
  ///
  /// Le simple `data is Map` ne discrimine pas : le corps `/error` par défaut
  /// de Spring est lui aussi une Map (`{timestamp,status,error,path}`), tout
  /// comme la page JSON d'un proxy. On exige donc un `message` non vide **et**
  /// l'absence de `path` — la clé que le gestionnaire d'erreurs par défaut
  /// ajoute et que notre contrat n'a pas. Dans le doute : pas de brûlure (la
  /// fenêtre offline est irrécupérable, la session non).
  bool _looksLikeApiRejection(Object? data) {
    if (data is! Map) return false;
    if (data.containsKey('path')) return false;
    final message = data['message'];
    return message is String && message.trim().isNotEmpty;
  }
}

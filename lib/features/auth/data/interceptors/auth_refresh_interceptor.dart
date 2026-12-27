import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/auth/data/interceptors/session_token_interceptor.dart';
import 'package:school_app_flutter/features/auth/data/services/token_refresher.dart';

/// Intercepteur de **refresh transparent** (ADR-010 §7.2 / D-07).
///
/// Sur un 401 d'une requête authentifiée (`requiresAuth`), tente **un** refresh
/// (single-flight via [TokenRefresher]) puis **rejoue** la requête d'origine
/// avec le nouvel access token. Si le refresh échoue, laisse l'erreur suivre son
/// cours (l'intercepteur d'erreurs la mappera, et le refresher aura déjà signalé
/// la révocation).
///
/// Un 409 `SCHOOL_MISMATCH` suit le même chemin : le jeton n'est pas celui de
/// l'école ouverte, le renouvellement l'aligne d'abord, et la requête n'est
/// rejouée qu'une fois.
///
/// **Une requête n'est jamais rejouée dans une autre école** : si la session a
/// changé depuis son départ, elle échoue en [SchoolChangedFailure] — le serveur
/// l'avait refusée, rien n'est enregistré.
///
/// Doit être ajouté **avant** l'intercepteur qui mappe/rejette le 401. Le rejeu
/// passe par un `Dio` **nu** (header posé manuellement) pour éviter toute
/// ré-entrance.
class AuthRefreshInterceptor extends Interceptor {
  final TokenRefresher _refresher;
  final Dio _retryDio;
  final CurrentUserContext? _currentUser;

  AuthRefreshInterceptor({
    required TokenRefresher refresher,
    required Dio retryDio,
    CurrentUserContext? currentUser,
  }) : _refresher = refresher,
       _retryDio = retryDio,
       _currentUser = currentUser;

  static const String _retriedFlag = '__auth_retried__';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final requiresAuth = options.extra['requiresAuth'] == true;
    final alreadyRetried = options.extra[_retriedFlag] == true;

    final mismatch = _isSchoolMismatch(err.response);
    if (!requiresAuth ||
        (err.response?.statusCode != 401 && !mismatch) ||
        (alreadyRetried && !mismatch)) {
      return handler.next(err);
    }
    if (_sessionChanged(options)) return handler.reject(_changed(options));
    if (alreadyRetried) return handler.reject(_notSent(options));

    final newToken = await _refresher.refresh();
    if (_sessionChanged(options)) return handler.reject(_changed(options));
    if (newToken == null) {
      // Désaccord d'école non levé : un 409 nu serait lu comme un conflit
      // définitif par les gestionnaires d'envoi, alors que rien n'est écrit.
      if (mismatch) return handler.reject(_notSent(options));
      // Refresh impossible : la session est perdue (le refresher a signalé la
      // révocation). On laisse l'erreur poursuivre.
      return handler.next(err);
    }

    try {
      final retried = await _retryDio.fetch<dynamic>(
        options
          ..headers['Authorization'] = 'Bearer $newToken'
          ..extra[_retriedFlag] = true,
      );
      return handler.resolve(retried);
    } on DioException catch (retryError) {
      if (_isSchoolMismatch(retryError.response)) {
        return handler.reject(_notSent(options));
      }
      return handler.next(retryError);
    } catch (_) {
      return handler.next(err);
    }
  }

  bool _sessionChanged(RequestOptions options) {
    final sentUnder = options.extra[SessionTokenInterceptor.generationExtra];
    final current = _currentUser?.generation;
    return sentUnder is int && current != null && sentUnder != current;
  }

  static bool _isSchoolMismatch(Response<dynamic>? response) =>
      response?.statusCode == 409 &&
      ApiErrorParser.detailCodeOf(response) ==
          SessionTokenInterceptor.schoolMismatchCode;

  static DioException _changed(RequestOptions options) => DioException(
    requestOptions: options,
    type: DioExceptionType.cancel,
    error: const SchoolChangedFailure(),
  );

  static DioException _notSent(RequestOptions options) => DioException(
    requestOptions: options,
    type: DioExceptionType.connectionError,
    error: const NetworkFailure(),
  );
}

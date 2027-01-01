import 'package:school_app_flutter/core/error/failures.dart';

/// Type d'erreur exposé au UI pour le module emploi du temps.
///
/// Identique à `CoursNotationErrorType` (convention projet), **plus** [conflict]
/// pour le HTTP 409 des écritures (double-booking enseignant ou classe).
enum ScheduleErrorType {
  none,
  network,
  notFound,
  validation,
  // HTTP 403 -> UnauthorizedFailure -> forbidden (convention projet). Pas de
  // valeur `unauthorized` : elle ne serait jamais émise par les BLoCs.
  forbidden,
  invalidCredentials,
  // HTTP 409 -> ConflictFailure -> conflict (écritures uniquement).
  conflict,
  server,
  storage,
  auth,
  unknown;

  /// Convention projet (cf. interceptor Dio) : HTTP 403 → UnauthorizedFailure
  /// → forbidden ; HTTP 401 → InvalidCredentialsFailure.
  static ScheduleErrorType of(Failure failure) => switch (failure) {
    NetworkFailure() => network,
    NotFoundFailure() => notFound,
    ValidationFailure() => validation,
    UnauthorizedFailure() => forbidden,
    InvalidCredentialsFailure() => invalidCredentials,
    ConflictFailure() => conflict,
    ServerFailure() => server,
    StorageFailure() => storage,
    AuthFailure() => auth,
    _ => unknown,
  };
}

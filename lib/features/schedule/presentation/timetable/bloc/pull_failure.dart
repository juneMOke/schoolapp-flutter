import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/pull_run_report.dart';

/// Pourquoi il n'y a rien à montrer après un tirage : hors ligne, sans le
/// droit, ou refusé par le serveur. `null` si le tirage a réussi : l'école n'a
/// alors vraiment aucune classe.
Failure? pullFailure(PullRunReport? report) {
  if (report == null) return null;
  if (report.offline) return const NetworkFailure();
  if (report.failed > 0) return const ServerFailure();
  if (report.forbidden > 0) return const UnauthorizedFailure();
  return null;
}

import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/pull_run_report.dart';

/// Pourquoi il n'y a rien à montrer après un tirage : hors ligne, sans session,
/// sans le droit, ou refusé par le serveur. `null` si le tirage a réussi.
///
/// [resource] ne regarde que ce flux ; sans lui, tous ceux du tirage.
Failure? pullFailure(PullRunReport? report, {String? resource}) {
  if (report == null) return null;
  if (report.offline) return const NetworkFailure();
  final found = report.diagnostics.where(
    (d) => resource == null || d.resource == resource,
  );
  for (final d in found) {
    if (d.kind != PullDiagnosticKind.failed) continue;
    return switch (d.cause) {
      // Sur une lecture, un 401 est une session finie, pas une saisie fausse.
      InvalidCredentialsFailure() => const AuthFailure(),
      final Failure cause => cause,
      null => const ServerFailure(),
    };
  }
  if (found.any((d) => d.kind == PullDiagnosticKind.forbidden)) {
    return const UnauthorizedFailure();
  }
  if (resource != null) return null;
  if (report.failed > 0) return const ServerFailure();
  return report.forbidden > 0 ? const UnauthorizedFailure() : null;
}

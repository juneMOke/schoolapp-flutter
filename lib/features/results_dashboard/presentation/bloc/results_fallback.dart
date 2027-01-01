import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

/// Le défaut que le serveur nomme quand la cible n'est pas offerte au
/// périmètre (`422 CIBLE_NOT_OFFERED`).
abstract final class ResultsFallback {
  static const cibleNotOffered = 'CIBLE_NOT_OFFERED';

  /// `null` si l'échec est autre chose, ou ne nomme rien d'utilisable. Sans
  /// périmètre nommé, la cible par défaut s'applique au périmètre demandé.
  static ResultsQuestion? of(Failure failure, ResultsQuestion asked) {
    if (failure is! ApiValidationFailure ||
        failure.detailCode != cibleNotOffered) {
      return null;
    }
    final details = failure.details ?? const {};
    final key = details['defaultCibleKey'];
    final scope = ResultsScope.fromWire(details['defaultScope']);
    final scopeId = details['defaultScopeId'];
    if (key is! String && scope == null) return null;
    final fallback = scope == null
        ? asked.withCible(key as String)
        : ResultsQuestion(
            cibleKey: key is String ? key : null,
            scope: scope,
            scopeId: scopeId is String ? scopeId : null,
          );
    return fallback.isWellFormed ? fallback : null;
  }
}

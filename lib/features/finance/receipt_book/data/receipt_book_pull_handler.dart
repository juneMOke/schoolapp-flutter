import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/offline/pull_handler.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_book_replenisher.dart';

/// Le tirage des versements, suivi d'une passe du carnet (FAC-01).
///
/// Un décorateur et non un flux à part : le plan de synchronisation
/// (ADR-015) ne tire que les ressources qu'il porte, et le carnet n'en est
/// pas une. Accroché aux versements, il s'approvisionne à chaque cycle où la
/// tablette parle au serveur — sans jamais changer l'issue du tirage.
class ReplenishAfterPull implements PullHandler {
  final PullHandler _inner;

  /// Résolu à l'appel : le carnet dépend de modules (identité de
  /// l'appareil, clés) qui ne sont pas encore montés quand les tirages
  /// s'enregistrent.
  final ReceiptBookReplenisher? Function() _replenisher;

  const ReplenishAfterPull(this._inner, this._replenisher);

  @override
  String get resource => _inner.resource;

  @override
  List<Perm> get requiredPermissions => _inner.requiredPermissions;

  @override
  bool get isBaseline => _inner.isBaseline;

  @override
  Future<PullOutcome> pull() async {
    final outcome = await _inner.pull();
    try {
      await _replenisher()?.replenish();
    } catch (_) {
      // Le tirage des versements ne dépend jamais du carnet.
    }
    return outcome;
  }
}

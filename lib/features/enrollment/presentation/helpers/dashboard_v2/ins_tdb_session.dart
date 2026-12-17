import 'package:flutter/foundation.dart';

/// Le tableau de bord a-t-il déjà été affiché dans cette session ? Ses
/// chiffres ne défilent qu'au premier affichage ; au retour, ils sont posés
/// d'emblée (spec v2.1 §6.2, Q12).
abstract final class InsTdbSession {
  static bool _shown = false;

  /// Vrai la première fois seulement.
  static bool firstShow() {
    final first = !_shown;
    _shown = true;
    return first;
  }

  @visibleForTesting
  static void reset() => _shown = false;
}

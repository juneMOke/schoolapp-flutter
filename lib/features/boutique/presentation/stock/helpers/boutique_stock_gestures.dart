import 'package:flutter/foundation.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';

/// Les gestes offerts à ce compte. `null` : le geste n'existe pas pour lui, le
/// bouton n'est pas dessiné. Ceux qui demandent le réseau restent dessinés
/// hors ligne, grisés, avec leur raison ([online]).
class BoutiqueStockGestures {
  final bool online;
  final void Function(BoutiqueArticle article) open;
  final void Function(BoutiqueArticle? article)? receive;
  final void Function(BoutiqueArticle? article)? count;

  /// Le compte peut poser un stock de départ.
  final bool canOpenStock;
  final VoidCallback? create;
  final VoidCallback? editPrices;
  final VoidCallback? print;
  final bool printing;

  const BoutiqueStockGestures({
    required this.online,
    required this.open,
    this.receive,
    this.count,
    this.canOpenStock = false,
    this.create,
    this.editPrices,
    this.print,
    this.printing = false,
  });

  /// « Compter » sur un article : un premier comptage revient à la Direction.
  VoidCallback? countOf(BoutiqueArticle a, {required bool needsOpening}) {
    final count = this.count;
    if (count == null || !a.stockTracked || !a.active) return null;
    if (needsOpening && !canOpenStock) return null;
    return () => count(a);
  }

  VoidCallback? receiveOf(BoutiqueArticle a) {
    final receive = this.receive;
    if (receive == null || !a.stockTracked || !a.active) return null;
    return () => receive(a);
  }
}

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';

/// L'éclat d'un article après un geste (M6 à M8). L'éclat se peint sous le
/// contenu : celui-ci reste sans fond, le blanc est posé autour (Q15).
class StockFlashBox extends StatelessWidget {
  final String articleId;
  final StockFlash? flash;
  final BorderRadius borderRadius;
  final Widget child;

  const StockFlashBox({
    super.key,
    required this.articleId,
    required this.flash,
    this.borderRadius = BorderRadius.zero,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final flash = this.flash;
    final mine = flash != null && flash.articleId == articleId;
    return EtFlash(
      flashId: mine ? flash.seq : null,
      tone: mine ? flash.tone : EtTone.ok,
      borderRadius: borderRadius,
      child: child,
    );
  }
}

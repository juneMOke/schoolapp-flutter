import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Ouvrir le compte : dès 760, il glisse de 28 px depuis la droite en
/// apparaissant (M3) ; dessous, le volet plein écran monte de 40 px au
/// téléphone, glisse de 40 px depuis la droite en tablette portrait (M4).
/// Le retour refait le chemin à l'envers ; mouvement réduit, en place.
Widget cashierAccountTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final media = MediaQuery.maybeOf(context);
  if (media?.disableAnimations ?? false) return child;
  final width = media?.size.width ?? double.infinity;
  final phone = width < AppBreakpoints.dataTableCardsMax;
  final slide = width < AppBreakpoints.detailCompactMax
      ? AppDimensions.finBillAccountSlideNarrow
      : AppDimensions.finBillAccountSlideWide;
  final curved = CurvedAnimation(
    parent: animation,
    curve: AppMotion.outCurve,
    reverseCurve: AppMotion.inCurve,
  );
  return FadeTransition(
    opacity: curved,
    child: AnimatedBuilder(
      animation: curved,
      child: child,
      builder: (context, child) {
        final rest = 1 - curved.value;
        return Transform.translate(
          offset: phone ? Offset(0, slide * rest) : Offset(slide * rest, 0),
          child: child,
        );
      },
    ),
  );
}

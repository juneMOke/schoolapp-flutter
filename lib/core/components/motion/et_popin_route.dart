import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Une popin, ou une feuille montante sur un écran étroit.
///
/// Maquette : `dsbPop`, `ftbPop`, `EtMotion.js`. Large : voile en fondu ;
/// la carte monte de 14 dp et passe de 0,97 à 1 (280 ms, ressort doux).
/// Sortie : 220 ms, accélération. Sous
/// [AppBreakpoints.detailCompactMax] : feuille qui monte de 40 dp.
class EtPopinRoute<T> extends PageRouteBuilder<T> {
  EtPopinRoute({
    required WidgetBuilder builder,
    super.barrierDismissible = true,
    super.barrierLabel,
    super.settings,
    this.blurred = false,
  }) : super(
         opaque: false,
         barrierColor: AppColors.motionScrim,
         transitionDuration: AppMotion.layout,
         reverseTransitionDuration: AppMotion.standard,
         pageBuilder: (context, _, _) => builder(context),
         transitionsBuilder: _transition,
       );

  /// La page derrière se floute avec le voile (popins Finances v2). Faux par
  /// défaut : le voile seul.
  final bool blurred;

  @override
  Widget buildModalBarrier() {
    final barrier = super.buildModalBarrier();
    if (!blurred) return barrier;
    return AnimatedBuilder(
      animation: animation!,
      child: barrier,
      builder: (context, child) {
        final sigma = AppDimensions.motionPopinBlur * animation!.value;
        return BackdropFilter(
          enabled: sigma > 0,
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: child,
        );
      },
    );
  }

  static Widget _transition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondary,
    Widget child,
  ) {
    if (etReduceMotion(context)) return child;
    final narrow =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    final curved = CurvedAnimation(
      parent: animation,
      curve: AppMotion.spring,
      reverseCurve: AppMotion.easeIn,
    );
    return AnimatedBuilder(
      animation: curved,
      child: child,
      builder: (context, child) {
        final t = curved.value;
        final rise = narrow
            ? AppDimensions.motionSheetRise
            : AppDimensions.motionPopinRise;
        const from = AppDimensions.motionPopinFromScale;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, rise * (1 - t)),
            child: Transform.scale(
              scale: narrow ? 1.0 : from + (1 - from) * t,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Ouvre une popin (large) ou une feuille montante (étroit) au mouvement
/// du socle.
///
/// [blurred] floute la page derrière ; [overShell] l'ouvre au-dessus de
/// toute l'app (barre latérale comprise), sous les thèmes de l'appelant.
Future<T?> etShowPopin<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool blurred = false,
  bool overShell = false,
  bool barrierDismissible = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: overShell);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push<T>(
    EtPopinRoute<T>(
      builder: (context) => themes.wrap(Builder(builder: builder)),
      blurred: blurred,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    ),
  );
}

/// Un changement d'étape ou de page, dans le sens du parcours : l'entrante
/// glisse de 28 dp ([forward] : depuis la droite), la quittée sort en même
/// temps de l'autre côté (220 ms).
///
/// Maquette : `pcInR` / `pcInL` (380 ms), `fcxPageIn` / `fcxPageBack`
/// (340 ms), rangés sur [AppMotion.emphasis].
class EtStepSwitcher extends StatelessWidget {
  const EtStepSwitcher({
    super.key,
    required this.stepKey,
    required this.forward,
    required this.child,
  });

  /// L'étape ou la page affichée (index, id d'élève…).
  final Object stepKey;
  final bool forward;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = etReduceMotion(context);
    final dir = forward ? 1.0 : -1.0;
    return AnimatedSwitcher(
      duration: reduce ? Duration.zero : AppMotion.emphasis,
      reverseDuration: reduce ? Duration.zero : AppMotion.standard,
      switchInCurve: AppMotion.spring,
      switchOutCurve: AppMotion.easeIn,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) {
        final incoming = child.key == ValueKey<Object>(stepKey);
        return AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            final t = animation.value;
            // Entrante : de +28·sens vers 0 ; sortante : de 0 vers −28·sens.
            final slide = AppDimensions.motionStepSlide * dir * (1 - t);
            return Opacity(
              opacity: t.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(incoming ? slide : -slide, 0),
                child: child,
              ),
            );
          },
        );
      },
      child: KeyedSubtree(key: ValueKey<Object>(stepKey), child: child),
    );
  }
}

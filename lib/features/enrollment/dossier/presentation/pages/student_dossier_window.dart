import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_page.dart';

/// Le dossier d'un élève en fenêtre, par-dessus l'écran qui l'ouvre (spec
/// dossier v2.2, R15) : « Ouvrir le dossier de l'élève » en fin
/// d'assistant. Même contenu et mêmes gestes qu'en plein écran, sans
/// flèche de retour ; × et Échap ferment (la fenêtre de sortie d'abord si
/// une section est modifiée). Un toucher sur le voile ne ferme pas (Q20).
///
/// Poussée sur le navigateur le plus proche — celui de l'écran qui
/// l'ouvre — pour garder ses fournisseurs (scope du module Inscription).
abstract final class StudentDossierWindow {
  /// Ouvre le dossier de l'inscription [enrollmentId] ; se termine à la
  /// fermeture de la fenêtre. [page] remplace la page du dossier (tests :
  /// cubit et droits imposés) ; elle doit être ouverte `inWindow`.
  static Future<void> show(
    BuildContext context, {
    required String enrollmentId,
    @visibleForTesting DossierPage? page,
  }) => Navigator.of(context).push<void>(
    _DossierWindowRoute(
      builder: (_) => _DossierWindowFrame(
        child: page ?? DossierPage(enrollmentId: enrollmentId, inWindow: true),
      ),
    ),
  );
}

/// M8 : voile sombre flouté en fondu (200 ms) ; la fenêtre monte de 18 dp
/// en passant de 0,97 à 1 (360 ms, cubic-bezier(.2, .8, .2, 1)) ; puis les
/// sections en cascade (celle du dossier, M1). Sortie : 220 ms, accélération.
class _DossierWindowRoute extends PageRouteBuilder<void> {
  _DossierWindowRoute({required WidgetBuilder builder})
    : super(
        opaque: false,
        barrierDismissible: false,
        transitionDuration: AppMotion.windowRise,
        reverseTransitionDuration: AppMotion.standard,
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: _transition,
      );

  static final double _veilShare =
      AppMotion.windowVeil.inMicroseconds / AppMotion.windowRise.inMicroseconds;

  static Widget _transition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondary,
    Widget child,
  ) {
    final reduce = etReduceMotion(context);
    final veil = CurvedAnimation(
      parent: animation,
      curve: Interval(0, _veilShare, curve: AppMotion.outCurve),
      reverseCurve: AppMotion.inCurve,
    );
    final rise = CurvedAnimation(
      parent: animation,
      curve: AppMotion.alertCurve,
      reverseCurve: AppMotion.inCurve,
    );
    return Stack(
      children: [
        Positioned.fill(
          child: FadeTransition(
            opacity: veil,
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: PdDim.windowVeilBlur,
                sigmaY: PdDim.windowVeilBlur,
              ),
              child: const ColoredBox(color: AppColors.motionScrim),
            ),
          ),
        ),
        // La fenêtre en place d'un coup en mouvement réduit : seul le voile
        // paraît.
        if (reduce)
          Positioned.fill(child: child)
        else
          Positioned.fill(
            child: AnimatedBuilder(
              animation: rise,
              child: child,
              builder: (context, child) {
                final t = rise.value;
                const from = AppDimensions.motionPopinFromScale;
                return Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, PdDim.windowRise * (1 - t)),
                    child: Transform.scale(
                      scale: from + (1 - from) * t,
                      child: child,
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// La fenêtre : 1 180 dp au plus, coins arrondis, marges autour (étroites
/// sur téléphone). Le dossier y lit la taille de la fenêtre comme celle de
/// l'écran : ses paliers (téléphone, colonne latérale) suivent ce qu'il
/// occupe vraiment.
class _DossierWindowFrame extends StatelessWidget {
  final Widget child;

  const _DossierWindowFrame({required this.child});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final phone = media.size.width < AppBreakpoints.detailCompactMax;
    final margin = phone ? PdDim.windowMarginPhone : PdDim.windowMargin;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(margin),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: PdDim.windowMaxWidth),
            child: LayoutBuilder(
              builder: (context, box) => ClipRRect(
                borderRadius: BorderRadius.circular(PdDim.windowRadius),
                child: MediaQuery(
                  data: media.copyWith(
                    size: Size(box.maxWidth, box.maxHeight),
                    padding: EdgeInsets.zero,
                    viewPadding: EdgeInsets.zero,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

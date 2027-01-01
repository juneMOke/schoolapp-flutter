import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Une pièce d'un tableau de bord qui arrive en cascade : le bandeau, ses
/// jauges, les cartes d'un panneau, les lignes d'un tableau. Elle monte en
/// fondu au rythme des panneaux ([DashboardMotion.panel], `panelRise`,
/// `panelCurve`), de [AppMotion.stagger] par rang ([index]).
///
/// Elle joue à son montage : dans un panneau qui entre à l'écran
/// ([EteeloScrollReveal] le remonte), les pièces suivent le panneau.
/// [enabled] à `false` rend l'enfant tel quel, pour une pièce qui ne doit
/// pas rejouer (un retour sur la page, un pli qui la déplace).
///
/// **L'état final est la base** : sous `MediaQuery.disableAnimations`, la
/// pièce est là tout de suite.
class DashboardArrival extends StatelessWidget {
  final int index;
  final bool enabled;
  final Widget child;

  const DashboardArrival({
    super.key,
    required this.index,
    required this.child,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final tempo = DashboardMotion.of(context);
    return ResultsCascade(
      index: index,
      stagger: AppMotion.stagger,
      duration: tempo.panel,
      rise: tempo.panelRise,
      curve: tempo.panelCurve,
      child: child,
    );
  }
}

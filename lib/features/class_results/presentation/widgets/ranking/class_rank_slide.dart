import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Une ligne qui glisse de son ancienne place à la nouvelle quand une réponse
/// du serveur arrive (M4, Q16). La clé est l'élève : sa ligne n'est jamais
/// recréée. Mouvement réduit : la ligne est aussitôt à sa place.
class ClassRankSlide extends StatefulWidget {
  final int index;
  final int generation;
  final Widget child;

  const ClassRankSlide({
    super.key,
    required this.index,
    required this.generation,
    required this.child,
  });

  @override
  State<ClassRankSlide> createState() => _ClassRankSlideState();
}

class _ClassRankSlideState extends State<ClassRankSlide>
    with SingleTickerProviderStateMixin {
  late final _slide = AnimationController(
    vsync: this,
    duration: AppMotion.listCascade,
    value: 1,
  );
  late final _curve = CurvedAnimation(parent: _slide, curve: AppMotion.glide);
  double _from = 0;

  @override
  void didUpdateWidget(covariant ClassRankSlide oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Un filtre change l'index sans nouvelle réponse : pas de mouvement.
    if (oldWidget.generation == widget.generation ||
        oldWidget.index == widget.index ||
        !resultsMotion(context)) {
      return;
    }
    _from = (oldWidget.index - widget.index).toDouble();
    _slide.forward(from: 0);
  }

  @override
  void dispose() {
    _curve.dispose();
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _curve,
    child: widget.child,
    // En hauteurs de ligne : elles ont toutes la même.
    builder: (context, child) => FractionalTranslation(
      translation: Offset(0, _from * (1 - _curve.value)),
      child: child,
    ),
  );
}

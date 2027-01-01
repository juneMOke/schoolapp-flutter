import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Les effets ponctuels de la famille Résultats (spec Saisie des notes
/// §4.7) : un halo qui confirme, une case qui tremble, une coche qui saute,
/// des lignes qui arrivent en cascade. Rien en « réduire les animations ».

/// Un halo qui s'étend et s'efface deux fois quand [active] devient vrai
/// (un cours complet).
class ResultsHalo extends StatefulWidget {
  final bool active;
  final Color color;
  final Widget child;

  /// Le halo suit la forme de l'enfant : cercle (anneau, coche) ou carte.
  final BoxShape shape;

  const ResultsHalo({
    super.key,
    required this.active,
    required this.color,
    required this.child,
    this.shape = BoxShape.circle,
  });

  @override
  State<ResultsHalo> createState() => _ResultsHaloState();
}

class _ResultsHaloState extends State<ResultsHalo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.halo,
  );
  int _played = 0;

  @override
  void initState() {
    super.initState();
    _pulse.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      if (++_played < AppMotion.haloRepeat) _pulse.forward(from: 0);
    });
  }

  @override
  void didUpdateWidget(covariant ResultsHalo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active && resultsMotion(context)) {
      _played = 0;
      _pulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    child: widget.child,
    builder: (context, child) {
      final t = _pulse.value;
      final running = _pulse.isAnimating;
      return DecoratedBox(
        decoration: BoxDecoration(
          shape: widget.shape,
          borderRadius: widget.shape == BoxShape.rectangle
              ? BorderRadius.circular(AppDimensions.rtbCellRadius)
              : null,
          boxShadow: running
              ? [
                  BoxShadow(
                    color: widget.color.withValues(
                      alpha: AppDimensions.rtbHaloAlpha * (1 - t),
                    ),
                    spreadRadius: AppDimensions.rtbHaloSpread * t,
                  ),
                ]
              : null,
        ),
        child: child,
      );
    },
  );
}

/// Tremble une fois, de gauche à droite, à chaque changement de
/// [trigger] (une note hors barème).
class ResultsShake extends StatefulWidget {
  final Object? trigger;
  final Widget child;

  const ResultsShake({super.key, required this.trigger, required this.child});

  @override
  State<ResultsShake> createState() => _ResultsShakeState();
}

class _ResultsShakeState extends State<ResultsShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: AppMotion.shake,
  );

  @override
  void didUpdateWidget(covariant ResultsShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != null &&
        widget.trigger != oldWidget.trigger &&
        resultsMotion(context)) {
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shake,
    child: widget.child,
    builder: (context, child) {
      final t = _shake.value;
      // Trois allers-retours qui s'amortissent.
      final dx =
          math.sin(t * math.pi * 6) * AppDimensions.rtbShakeOffset * (1 - t);
      return Transform.translate(offset: Offset(dx, 0), child: child);
    },
  );
}

/// L'enfant apparaît en sautant (rebond), à chaque fois qu'il est monté :
/// une coche d'enregistrement, un nuage coché, la coche d'un cours complet.
class ResultsPop extends StatelessWidget {
  final Widget child;

  const ResultsPop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!resultsMotion(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.pop,
      curve: Curves.elasticOut,
      child: child,
      builder: (context, t, child) => Transform.scale(scale: t, child: child),
    );
  }
}

/// Une icône qui tourne tant qu'elle est montée (« Enregistrement… »).
class ResultsSpin extends StatefulWidget {
  final Widget child;

  const ResultsSpin({super.key, required this.child});

  @override
  State<ResultsSpin> createState() => _ResultsSpinState();
}

class _ResultsSpinState extends State<ResultsSpin>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: AppMotion.spinnerCycle,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (resultsMotion(context)) {
      if (!_turn.isAnimating) _turn.repeat();
    } else {
      _turn.stop();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: _turn, child: widget.child);
}

/// Une ligne d'une liste qui arrive en cascade (léger glissement vers le
/// haut). La cascade est plafonnée : au-delà de [cap] lignes, elles arrivent
/// avec la dernière, pour qu'une classe de 50 élèves ne traîne pas. Changer
/// [replayKey] rejoue l'arrivée (un autre cours) ; une frappe, non.
class ResultsCascade extends StatefulWidget {
  final int index;
  final Duration stagger;
  final Object? replayKey;
  final Widget child;

  /// La durée, la montée et la courbe d'une ligne. Les défauts sont ceux de
  /// la famille Résultats ; une liste de travail prend les siens
  /// ([ResultsCascade.list]).
  final Duration duration;
  final double rise;
  final Curve curve;

  static const cap = 15;

  const ResultsCascade({
    super.key,
    required this.index,
    required this.child,
    this.stagger = AppMotion.cascadeStagger,
    this.replayKey,
    this.duration = AppMotion.cascade,
    this.rise = AppDimensions.rtbCascadeRise,
    this.curve = AppMotion.outCurve,
  });

  /// Une ligne d'une liste de travail (Première inscription v2.1, M1) :
  /// 16 px, 600 ms, 30 ms de décalage, trajet doux. [stagger] : 45 ms pour
  /// les groupes de la vue Par classe (M2).
  const ResultsCascade.list({
    super.key,
    required this.index,
    required this.child,
    this.stagger = AppMotion.listStagger,
    this.replayKey,
  }) : duration = AppMotion.listCascade,
       rise = AppDimensions.listCascadeRise,
       curve = AppMotion.glide;

  /// Une ligne d'un panneau qu'on déplie (Tableau de bord v2.1, M3) : elle
  /// descend de 6 px en apparaissant, en 400 ms.
  const ResultsCascade.drop({
    super.key,
    required this.index,
    required this.child,
    this.replayKey,
  }) : stagger = AppMotion.listStagger,
       duration = AppMotion.disclose,
       rise = -AppDimensions.discloseRowDrop,
       curve = AppMotion.glide;

  @override
  State<ResultsCascade> createState() => _ResultsCascadeState();
}

class _ResultsCascadeState extends State<ResultsCascade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _in,
    curve: widget.curve,
  );
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _play();
  }

  @override
  void didUpdateWidget(covariant ResultsCascade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.replayKey != widget.replayKey) _play();
  }

  void _play() {
    _timer?.cancel();
    if (!resultsMotion(context)) {
      _in.value = 1;
      return;
    }
    _in.value = 0;
    final rank = math.min(widget.index, ResultsCascade.cap - 1);
    _timer = Timer(widget.stagger * rank, () {
      if (mounted) _in.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _curve,
    child: widget.child,
    builder: (context, child) {
      final t = _curve.value;
      return Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, widget.rise * (1 - t)),
          child: child,
        ),
      );
    },
  );
}

/// Glisse depuis la droite (ou depuis la gauche, [fromStart]) en apparaissant,
/// chaque fois qu'il est monté : le bulletin de l'élève suivant ou
/// précédent. Sans mouvement, il est là tout de suite.
class ResultsSlideIn extends StatelessWidget {
  final bool fromStart;
  final Widget child;

  const ResultsSlideIn({
    super.key,
    required this.fromStart,
    required this.child,
    this.enabled = true,
  });

  /// Faux : l'enfant est là tout de suite (le premier affichage).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled || !resultsMotion(context)) return child;
    final shift = fromStart
        ? -AppDimensions.rtbSlideShift
        : AppDimensions.rtbSlideShift;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: AppMotion.slideIn,
      curve: AppMotion.outCurve,
      child: child,
      builder: (context, t, child) => FractionalTranslation(
        translation: Offset(shift * t, 0),
        child: Opacity(opacity: 1 - t, child: child),
      ),
    );
  }
}

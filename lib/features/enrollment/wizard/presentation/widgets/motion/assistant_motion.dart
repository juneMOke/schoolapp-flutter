import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Le mouvement est-il permis ? (mouvement réduit respecté partout.)
bool assistantMotion(BuildContext context) =>
    !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);

/// M6 (spec v2.1) : tremble −6, +6, −4, +3 px en 420 ms à l'apparition, puis
/// à chaque nouvelle valeur de [trigger] (un nouvel essai). `null` : immobile.
class AssistantShake extends StatefulWidget {
  final Object? trigger;
  final Widget child;

  const AssistantShake({super.key, required this.trigger, required this.child});

  @override
  State<AssistantShake> createState() => _AssistantShakeState();
}

class _AssistantShakeState extends State<AssistantShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: AppMotion.pop,
  );

  // Les appuis de la maquette : 0 → −6 → +6 → −4 → +3 → 0.
  static final _offsets = TweenSequence<double>([
    for (final (a, b) in const [
      (0.0, -6.0),
      (-6.0, 6.0),
      (6.0, -4.0),
      (-4.0, 3.0),
      (3.0, 0.0),
    ])
      TweenSequenceItem(
        tween: Tween(
          begin: a,
          end: b,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 1,
      ),
  ]);

  @override
  void initState() {
    super.initState();
    if (widget.trigger != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _play());
    }
  }

  @override
  void didUpdateWidget(covariant AssistantShake old) {
    super.didUpdateWidget(old);
    if (widget.trigger != null && widget.trigger != old.trigger) _play();
  }

  void _play() {
    if (mounted && assistantMotion(context)) _shake.forward(from: 0);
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
    builder: (context, child) => Transform.translate(
      offset: Offset(_shake.isAnimating ? _offsets.evaluate(_shake) : 0, 0),
      child: child,
    ),
  );
}

/// M7 · M10 · M11 (spec v2.1) : le bloc monte de 14 px en apparaissant
/// (450 ms, trajet doux), après [delay]. Il rejoue quand sa clé change (une
/// autre classe). En mouvement réduit, il est en place aussitôt.
class AssistantRise extends StatefulWidget {
  final Duration delay;
  final Duration duration;
  final Widget child;

  const AssistantRise({
    super.key,
    this.delay = Duration.zero,
    this.duration = AppMotion.blockRise,
    required this.child,
  });

  @override
  State<AssistantRise> createState() => _AssistantRiseState();
}

class _AssistantRiseState extends State<AssistantRise>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rise = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_rise.isAnimating || _rise.isCompleted || _timer != null) return;
    if (!assistantMotion(context)) {
      _rise.value = 1;
      return;
    }
    if (widget.delay == Duration.zero) {
      _rise.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _rise.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _rise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _rise,
    child: widget.child,
    builder: (context, child) {
      final t = AppMotion.glide.transform(_rise.value);
      return Opacity(
        opacity: _rise.value,
        child: Transform.translate(
          offset: Offset(0, AppDimensions.asstBlockRise * (1 - t)),
          child: child,
        ),
      );
    },
  );
}

/// Un anneau qui s'élargit et s'efface autour de [child], [times] fois, à
/// partir de [delay] (M11 : autour de l'icône d'alerte). Rien en mouvement
/// réduit.
class AssistantPulseRing extends StatefulWidget {
  final Color color;
  final Duration delay;
  final Duration duration;
  final int times;
  final BorderRadius? borderRadius;
  final Widget child;

  const AssistantPulseRing({
    super.key,
    required this.color,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.alertRing,
    this.times = 2,
    this.borderRadius,
  });

  @override
  State<AssistantPulseRing> createState() => _AssistantPulseRingState();
}

class _AssistantPulseRingState extends State<AssistantPulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  Timer? _timer;
  int _played = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!assistantMotion(context)) return;
    _ring.addStatusListener((s) {
      if (s == AnimationStatus.completed && ++_played < widget.times) {
        _ring.forward(from: 0);
      }
    });
    _timer = Timer(widget.delay, () {
      if (mounted) _ring.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    alignment: Alignment.center,
    children: [
      Positioned.fill(
        child: AnimatedBuilder(
          animation: _ring,
          builder: (context, _) {
            if (!_ring.isAnimating) return const SizedBox.shrink();
            final t = AppMotion.outCurve.transform(_ring.value);
            return Transform.scale(
              scale: 1 + (AppDimensions.asstRingScale - 1) * t,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: widget.borderRadius == null
                      ? BoxShape.circle
                      : BoxShape.rectangle,
                  borderRadius: widget.borderRadius,
                  border: Border.all(
                    color: widget.color.withValues(alpha: 1 - t),
                    width: AppDimensions.asstDoneRingWidth,
                  ),
                ),
              ),
            );
          },
        ),
      ),
      widget.child,
    ],
  );
}

/// Une icône qui tourne tant qu'elle est montée (« Enregistrement… », M11),
/// fixe en mouvement réduit.
class AssistantSpin extends StatefulWidget {
  final Widget child;

  const AssistantSpin({super.key, required this.child});

  @override
  State<AssistantSpin> createState() => _AssistantSpinState();
}

class _AssistantSpinState extends State<AssistantSpin>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: AppMotion.spinnerCycle,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (assistantMotion(context)) {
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

/// M11 : la popin d'alerte monte de 14 px en passant de 0,97 à 1 (320 ms).
class AssistantAlertEntrance extends StatelessWidget {
  final Widget child;

  const AssistantAlertEntrance({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!assistantMotion(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.alertIn,
      curve: AppMotion.alertCurve,
      child: child,
      builder: (context, t, child) => Transform.translate(
        offset: Offset(0, AppDimensions.asstBlockRise * (1 - t)),
        child: Transform.scale(
          scale:
              AppDimensions.asstAlertStartScale +
              (1 - AppDimensions.asstAlertStartScale) * t,
          child: child,
        ),
      ),
    );
  }
}

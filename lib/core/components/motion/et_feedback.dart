import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un rebond, rejoué à chaque changement de [trigger] : compteur du panier,
/// case cochée, pastille d'une frise.
///
/// Maquette : `bqpBump` (0,5 → 1,3 → 1, 420 ms, ressort doux), `fcxChk`
/// (0,6 → 1,2 → 1, 300 ms), `pc-pop` (0,4 → 1,12 → 1).
class EtBump extends StatefulWidget {
  const EtBump({
    super.key,
    required this.trigger,
    required this.child,
    this.from = AppDimensions.motionBumpFrom,
    this.peak = AppDimensions.motionBumpPeak,
    this.peakAt = AppDimensions.motionBumpPeakAt,
    this.duration = AppMotion.emphasis,
    this.playOnFirstBuild = false,
  });

  final Object? trigger;
  final Widget child;
  final double from;
  final double peak;
  final double peakAt;
  final Duration duration;
  final bool playOnFirstBuild;

  @override
  State<EtBump> createState() => _EtBumpState();
}

class _EtBumpState extends State<EtBump> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: widget.from,
        end: widget.peak,
      ).chain(CurveTween(curve: AppMotion.spring)),
      weight: widget.peakAt * 100,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: widget.peak,
        end: 1.0,
      ).chain(CurveTween(curve: AppMotion.spring)),
      weight: (1 - widget.peakAt) * 100,
    ),
  ]).animate(_c);

  bool _first = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_first) return;
    _first = false;
    if (widget.playOnFirstBuild && !etReduceMotion(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(EtBump old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && !etReduceMotion(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}

/// Le tremblement d'un message d'erreur, au premier affichage puis à
/// chaque nouvel essai ([attempt]).
///
/// Maquette : `pcShake` (−6, +6, −4, +3, 0 px ; 420 ms), `pdShake`
/// (−5, +5, −3 ; 380 ms).
class EtShake extends StatefulWidget {
  const EtShake({
    super.key,
    required this.attempt,
    required this.child,
    this.offsets = AppDimensions.motionShakeOffsets,
    this.duration = AppMotion.emphasis,
  });

  final int attempt;
  final Widget child;
  final List<double> offsets;
  final Duration duration;

  @override
  State<EtShake> createState() => _EtShakeState();
}

class _EtShakeState extends State<EtShake> with SingleTickerProviderStateMixin {
  bool _first = true;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );
  late final Animation<double> _dx = TweenSequence<double>([
    for (var i = 0; i < widget.offsets.length - 1; i++)
      TweenSequenceItem(
        tween: Tween(begin: widget.offsets[i], end: widget.offsets[i + 1]),
        weight: 1,
      ),
  ]).animate(CurvedAnimation(parent: _c, curve: AppMotion.inOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_first) return;
    _first = false;
    if (!etReduceMotion(context)) _c.forward(from: 0);
  }

  @override
  void didUpdateWidget(EtShake old) {
    super.didUpdateWidget(old);
    if (old.attempt != widget.attempt && !etReduceMotion(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _dx,
    child: widget.child,
    builder: (context, child) =>
        Transform.translate(offset: Offset(_dx.value, 0), child: child),
  );
}

/// La cible grossit brièvement quand elle reçoit (le panier) :
/// 1 → 1,08 → 0,98 → 1, 380 ms. Rejoué à chaque changement de [trigger].
class EtPulse extends StatefulWidget {
  const EtPulse({super.key, required this.trigger, required this.child});

  final Object? trigger;
  final Widget child;

  @override
  State<EtPulse> createState() => _EtPulseState();
}

class _EtPulseState extends State<EtPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.targetPulse,
    value: 1,
  );
  late final Animation<double> _s = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: AppDimensions.motionPulsePeak),
      weight: 1,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: AppDimensions.motionPulsePeak,
        end: AppDimensions.motionPulseDip,
      ),
      weight: 1,
    ),
    TweenSequenceItem(
      tween: Tween(begin: AppDimensions.motionPulseDip, end: 1.0),
      weight: 1,
    ),
  ]).animate(CurvedAnimation(parent: _c, curve: AppMotion.easeOut));

  @override
  void didUpdateWidget(EtPulse old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && !etReduceMotion(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _s, child: widget.child);
}

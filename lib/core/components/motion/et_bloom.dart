import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Des cases qui éclosent l'une après l'autre (RH · Présences : les jours du
/// calendrier, les mois de l'année). Un seul minuteur pour toutes : une grille
/// de plusieurs centaines de cases n'en ouvre pas autant.
///
/// Joue à son montage ; une relecture qui garde la clé ne rejoue rien.
/// Mouvement réduit : posé d'emblée.
class EtBloomScope extends StatefulWidget {
  /// Le nombre de cases.
  final int count;

  /// La durée d'une case, et l'écart entre deux.
  final Duration duration;
  final Duration step;

  /// L'attente avant la première (le rang de la ligne dans sa cascade).
  final Duration delay;
  final Widget child;

  const EtBloomScope({
    super.key,
    required this.count,
    required this.duration,
    required this.step,
    required this.child,
    this.delay = Duration.zero,
  });

  @override
  State<EtBloomScope> createState() => _EtBloomScopeState();
}

class _EtBloomScopeState extends State<EtBloomScope>
    with SingleTickerProviderStateMixin {
  late final Duration _total =
      widget.delay +
      widget.duration +
      widget.step * (widget.count > 1 ? widget.count - 1 : 0);
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: _total,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (etReduceMotion(context)) {
      _clock.value = 1;
    } else if (!_started) {
      _clock.forward();
    }
    _started = true;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  /// Le temps de la case [index], de 0 à 1.
  Animation<double> _at(int index) {
    final total = _total.inMicroseconds;
    final from = widget.delay + widget.step * index;
    final to = from + widget.duration;
    return _clock.drive(
      CurveTween(
        curve: Interval(
          (from.inMicroseconds / total).clamp(0, 1),
          (to.inMicroseconds / total).clamp(0, 1),
          curve: AppMotion.outCurve,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      _EtBloomClock(at: _at, child: widget.child);
}

class _EtBloomClock extends InheritedWidget {
  final Animation<double> Function(int index) at;

  const _EtBloomClock({required this.at, required super.child});

  @override
  bool updateShouldNotify(_EtBloomClock old) => false;
}

/// Une case d'un [EtBloomScope] : elle grandit en apparaissant, à son rang.
/// Hors d'un [EtBloomScope], elle est là.
class EtBloom extends StatelessWidget {
  final int index;
  final Widget child;

  const EtBloom({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final clock = context.dependOnInheritedWidgetOfExactType<_EtBloomClock>();
    if (clock == null) return child;
    final own = clock.at(index);
    return FadeTransition(
      opacity: own,
      child: ScaleTransition(
        scale: own.drive(Tween(begin: AppDimensions.motionBloomFrom, end: 1)),
        child: child,
      ),
    );
  }
}

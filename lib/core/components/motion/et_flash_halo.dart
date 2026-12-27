import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// L'éclat d'une ligne après un geste : retour d'un dossier (bleu),
/// annulation (rouge), encaissement (vert).
///
/// Maquette : `etFx.flash` — le fond doux du ton s'efface en 1 100 ms,
/// 260 ms après la fermeture de la popin. `null` pour [flashId] : pas
/// d'éclat ; toute nouvelle valeur non nulle en déclenche un.
///
/// Voir aussi [EteeloRowFlash] (déjà branché sur les tables du socle).
class EtFlash extends StatefulWidget {
  const EtFlash({
    super.key,
    required this.flashId,
    required this.child,
    this.tone = EtTone.info,
    this.delay = AppMotion.flashDelay,
    this.duration = AppMotion.confirm,
    this.borderRadius = BorderRadius.zero,
    this.playOnMount = false,
  });

  final Object? flashId;
  final Widget child;
  final EtTone tone;
  final Duration delay;
  final Duration duration;
  final BorderRadius borderRadius;

  /// Une ligne qui entre dans la liste déjà désignée par [flashId] s'éclaire
  /// en apparaissant. Éteint par défaut : l'éclat n'attend qu'un changement.
  final bool playOnMount;

  @override
  State<EtFlash> createState() => _EtFlashState();
}

class _EtFlashState extends State<EtFlash> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: AppMotion.easeOut,
  );
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.playOnMount) _play();
  }

  @override
  void didUpdateWidget(EtFlash old) {
    super.didUpdateWidget(old);
    if (widget.flashId != old.flashId) _play();
  }

  void _play() {
    if (widget.flashId == null || etReduceMotion(context)) return;
    _timer?.cancel();
    _timer = Timer(widget.delay, () {
      if (mounted) _c.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    child: widget.child,
    builder: (context, child) => DecoratedBox(
      decoration: BoxDecoration(
        color: widget.tone.soft.withValues(alpha: 1 - _a.value),
        borderRadius: widget.borderRadius,
      ),
      child: child,
    ),
  );
}

/// Un anneau qui s'élargit et s'efface autour d'un élément retrouvé ou
/// enregistré, [repeat] fois.
///
/// Maquette : `fbmFlash` (terre cuite, 0 → 16 px, 900 ms × 2), `pdSaved`
/// (vert, 0 → 14 px, × 1), halo or du panier (6 px, après 250 ms).
class EtHalo extends StatefulWidget {
  const EtHalo({
    super.key,
    required this.haloId,
    required this.child,
    this.color = AppColors.terreCuite,
    this.spread = AppDimensions.motionHaloSpread,
    this.repeat = AppMotion.haloRepeat,
    this.delay = Duration.zero,
    this.duration = AppMotion.highlight,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(AppDimensions.motionHaloRadius),
    ),
  });

  final Object? haloId;
  final Widget child;
  final Color color;
  final double spread;
  final int repeat;
  final Duration delay;
  final Duration duration;
  final BorderRadius borderRadius;

  @override
  State<EtHalo> createState() => _EtHaloState();
}

class _EtHaloState extends State<EtHalo> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: AppMotion.easeOut,
  );
  Timer? _timer;
  int _left = 0;

  void _play() {
    _timer?.cancel();
    _left = widget.repeat;
    _timer = Timer(widget.delay, _next);
  }

  void _next() {
    if (!mounted || _left <= 0) return;
    _left--;
    _c.forward(from: 0).whenCompleteOrCancel(() {
      if (mounted && _c.isCompleted) _next();
    });
  }

  @override
  void didUpdateWidget(EtHalo old) {
    super.didUpdateWidget(old);
    if (widget.haloId != null &&
        widget.haloId != old.haloId &&
        !etReduceMotion(context)) {
      _play();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    child: widget.child,
    builder: (context, child) => DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        boxShadow: _c.value >= 1
            ? const []
            : [
                BoxShadow(
                  color: widget.color.withValues(
                    alpha: AppDimensions.motionHaloOpacity * (1 - _a.value),
                  ),
                  spreadRadius: widget.spread * _a.value,
                ),
              ],
      ),
      child: child,
    ),
  );
}

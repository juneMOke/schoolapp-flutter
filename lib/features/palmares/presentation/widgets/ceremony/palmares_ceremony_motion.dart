import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_tones.dart';

/// Un élément d'un écran de cérémonie qui monte et grandit légèrement, à
/// son tour (spec §4.10 : 0,55 s, décalés de 0,12 s) : la place, puis le
/// nom, puis le % et la mention. Rien en « réduire les animations ».
class PalmaresCeremonyRise extends StatefulWidget {
  final int index;
  final Widget child;

  const PalmaresCeremonyRise({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<PalmaresCeremonyRise> createState() => _PalmaresCeremonyRiseState();
}

class _PalmaresCeremonyRiseState extends State<PalmaresCeremonyRise>
    with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: AppMotion.entranceSlow,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _in,
    curve: AppMotion.outCurve,
  );
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!resultsMotion(context)) {
      _in.value = 1;
      return;
    }
    _timer = Timer(AppMotion.ceremonyStagger * widget.index, () {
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
          offset: Offset(0, (1 - t) * AppDimensions.rplCeremonyRise),
          child: Transform.scale(
            scale:
                AppDimensions.rplCeremonyRiseScale +
                (1 - AppDimensions.rplCeremonyRiseScale) * t,
            child: child,
          ),
        ),
      );
    },
  );
}

/// La lueur douce d'une place d'honneur (1 à 3) : un halo or qui respire en
/// boucle (2,4 s). Rien en « réduire les animations ».
class PalmaresCeremonyGlow extends StatefulWidget {
  final String text;
  final TextStyle style;

  const PalmaresCeremonyGlow({
    super.key,
    required this.text,
    required this.style,
  });

  @override
  State<PalmaresCeremonyGlow> createState() => _PalmaresCeremonyGlowState();
}

class _PalmaresCeremonyGlowState extends State<PalmaresCeremonyGlow>
    with SingleTickerProviderStateMixin {
  // Une respiration = un aller et un retour : chaque sens dure la moitié.
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: AppMotion.ceremonyGlow ~/ 2,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (resultsMotion(context)) {
      if (!_breath.isAnimating) _breath.repeat(reverse: true);
    } else {
      _breath.stop();
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!resultsMotion(context)) {
      return Text(
        widget.text,
        textAlign: TextAlign.center,
        style: widget.style,
      );
    }
    return AnimatedBuilder(
      animation: _breath,
      builder: (context, _) => Text(
        widget.text,
        textAlign: TextAlign.center,
        style: widget.style.copyWith(
          shadows: [
            Shadow(
              color: AppColors.orDoux.withValues(
                alpha:
                    PalmaresTones.glowAlphaMin +
                    PalmaresTones.glowAlphaSpan * _breath.value,
              ),
              blurRadius: AppDimensions.rplCeremonyGlowBlur * _breath.value,
            ),
          ],
        ),
      ),
    );
  }
}

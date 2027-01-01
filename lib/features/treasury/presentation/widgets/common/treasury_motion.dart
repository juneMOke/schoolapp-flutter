import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';

/// Un état qui vient de changer surgit : 0,6 → 1,08 → 1 (Clôture §6.2, M5 et
/// M8). Au premier affichage, et en mouvement réduit, il est posé.
class TreasuryPop extends StatefulWidget {
  /// Ce dont le changement fait surgir l'enfant.
  final Object? trigger;
  final Widget child;

  const TreasuryPop({super.key, required this.trigger, required this.child});

  @override
  State<TreasuryPop> createState() => _TreasuryPopState();
}

class _TreasuryPopState extends State<TreasuryPop>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.stepSlide,
    value: 1,
  );
  late final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.6, end: 1.08), weight: 60),
    TweenSequenceItem(tween: Tween(begin: 1.08, end: 1), weight: 40),
  ]).animate(CurvedAnimation(parent: _controller, curve: AppMotion.outCurve));

  @override
  void didUpdateWidget(TreasuryPop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}

/// La lueur qui entoure un bloc quand [lit] devient vrai : une fois pour la
/// caisse qu'on vient de clôturer, trois fois pour le rapport qui se
/// déverrouille. Rien en mouvement réduit.
class TreasuryGlow extends StatefulWidget {
  final bool lit;
  final Color color;
  final BorderRadius borderRadius;
  final Duration duration;
  final int times;
  final Widget child;

  const TreasuryGlow({
    super.key,
    required this.lit,
    required this.color,
    required this.borderRadius,
    required this.duration,
    required this.child,
    this.times = 1,
  });

  @override
  State<TreasuryGlow> createState() => _TreasuryGlowState();
}

class _TreasuryGlowState extends State<TreasuryGlow>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration * widget.times,
  );

  @override
  void didUpdateWidget(TreasuryGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.lit &&
        widget.lit &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      // Chaque pulsation monte puis retombe : 0 → 1 → 0.
      final step = (_controller.value * widget.times) % 1;
      final force = !_controller.isAnimating
          ? 0.0
          : Curves.easeInOut.transform(step < 0.5 ? step * 2 : 2 - step * 2);
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          boxShadow: force == 0
              ? const []
              : [
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.45 * force),
                    blurRadius: AppDimensions.treasuryGlowBlur * force,
                    spreadRadius: AppDimensions.treasuryGlowSpread * force,
                  ),
                ],
        ),
        child: child,
      );
    },
  );
}

/// Un montant qui roule vers sa nouvelle valeur (450 ms). En route, il ne
/// montre que des unités entières : des centimes d'un battement se liraient
/// comme un vrai solde.
class TreasuryRollingAmount extends StatelessWidget {
  final int cents;
  final TreasuryCurrency currency;
  final bool signed;
  final TextStyle style;

  const TreasuryRollingAmount({
    super.key,
    required this.cents,
    required this.currency,
    required this.style,
    this.signed = false,
  });

  @override
  Widget build(BuildContext context) => EtCountUp(
    value: cents,
    duration: AppMotion.blockRise,
    style: style,
    format: (value) {
      final shown = value == cents ? cents : (value / 100).round() * 100;
      return signed
          ? TreasuryFormat.signedMoney(shown, currency)
          : TreasuryFormat.money(shown, currency);
    },
  );
}

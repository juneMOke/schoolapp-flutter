import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un chiffre qui défile jusqu'à sa valeur : bandeaux, repères.
///
/// Maquette : `RtbCount` (900 ms). Depuis l'ancienne valeur, et seulement
/// si elle change ; les lecteurs d'écran ne lisent que la valeur finale.
/// Les tableaux de bord déjà branchés utilisent `ResultsCount`, qui suit le
/// tempo de `DashboardMotionScope`.
class EtCountUp extends StatefulWidget {
  const EtCountUp({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration = AppMotion.highlight,
    this.fromZeroOnFirstBuild = true,
  });

  final num value;
  final String Function(num value) format;
  final TextStyle? style;
  final Duration duration;
  final bool fromZeroOnFirstBuild;

  @override
  State<EtCountUp> createState() => _EtCountUpState();
}

class _EtCountUpState extends State<EtCountUp> {
  late num _from = widget.fromZeroOnFirstBuild ? 0 : widget.value;

  @override
  void didUpdateWidget(EtCountUp old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _from = old.value;
  }

  @override
  Widget build(BuildContext context) {
    final finalText = widget.format(widget.value);
    return Semantics(
      label: finalText,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: _from.toDouble(), end: widget.value.toDouble()),
        duration: etDuration(context, widget.duration),
        curve: AppMotion.easeOut,
        builder: (context, v, _) => Text(
          // La dernière image est exactement la valeur, jamais un arrondi.
          v == widget.value.toDouble() ? finalText : widget.format(v.round()),
          style: widget.style,
        ),
      ),
    );
  }
}

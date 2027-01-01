import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le téléphone : glisser la ligne à droite la marque arrivée, à gauche
/// absente. Elle suit le doigt, le fond dit ce qui va se passer ; au-delà de
/// 90 px la ligne part, sinon elle revient. Elle revient aussi quand le geste
/// n'a rien écrit : absence annulée, écriture refusée. Les boutons font la
/// même chose : le glisser n'est jamais le seul chemin.
class SwipeToMark extends StatefulWidget {
  final bool enabled;
  final String rightLabel;
  final String leftLabel;
  final Color rightColor;

  /// Chacun se termine quand le geste est écrit, ou abandonné.
  final Future<void> Function() onRight;
  final Future<void> Function() onLeft;

  /// Le pointage est écrit : la ligne s'en va, elle ne revient plus.
  final bool leaving;
  final Widget child;

  const SwipeToMark({
    super.key,
    required this.enabled,
    required this.rightLabel,
    required this.leftLabel,
    required this.rightColor,
    required this.onRight,
    required this.onLeft,
    required this.leaving,
    required this.child,
  });

  @override
  State<SwipeToMark> createState() => _SwipeToMarkState();
}

class _SwipeToMarkState extends State<SwipeToMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shift;

  /// Un geste est parti : la ligne ne se reprend pas au doigt.
  bool _going = false;

  @override
  void initState() {
    super.initState();
    // Ici et non à la déclaration : sur une ligne qui ne glisse pas, `late` ne
    // le créerait qu'au `dispose`, trop tard.
    _shift = AnimationController.unbounded(vsync: this, value: 0);
  }

  @override
  void didUpdateWidget(SwipeToMark old) {
    super.didUpdateWidget(old);
    // « Annuler » : la ligne reprend sa place d'un coup.
    if (old.leaving && !widget.leaving) _shift.value = 0;
  }

  @override
  void dispose() {
    _shift.dispose();
    super.dispose();
  }

  Future<void> _settle() async {
    if (!mounted) return;
    if (etReduceMotion(context)) {
      _shift.value = 0;
      return;
    }
    await _shift.animateTo(
      0,
      duration: AppMotion.entrance,
      curve: AppMotion.glide,
    );
  }

  void _drag(DragUpdateDetails details) {
    if (!_going) _shift.value += details.delta.dx;
  }

  void _release(DragEndDetails _) {
    if (_going) return;
    final moved = _shift.value;
    if (moved.abs() < AppDimensions.hrPresRegSwipeThreshold) {
      unawaited(_settle());
    } else {
      unawaited(_go(right: moved > 0));
    }
  }

  void _cancel() {
    if (!_going) unawaited(_settle());
  }

  /// Le geste s'écrit tout de suite ; la ligne finit de sortir pendant ce
  /// temps, et ne revient que s'il n'a rien changé.
  Future<void> _go({required bool right}) async {
    _going = true;
    final written = right ? widget.onRight() : widget.onLeft();
    if (etReduceMotion(context)) {
      _shift.value = 0;
    } else {
      final width = context.size?.width ?? 0;
      final out = Completer<void>();
      _shift
          .animateTo(
            right ? width : -width,
            duration: AppMotion.standard,
            curve: AppMotion.outCurve,
          )
          .whenCompleteOrCancel(out.complete);
      await out.future;
    }
    await written;
    // La ligne écrite reçoit son départ à l'image suivante.
    await WidgetsBinding.instance.endOfFrame;
    _going = false;
    if (mounted && !widget.leaving && _shift.value != 0) await _settle();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: _drag,
      onHorizontalDragEnd: _release,
      onHorizontalDragCancel: _cancel,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _shift,
          child: ColoredBox(
            color: AppColors.surfaceRaised,
            child: widget.child,
          ),
          builder: (context, child) => Stack(
            children: [
              if (_shift.value != 0) Positioned.fill(child: _behind()),
              Transform.translate(
                offset: Offset(_shift.value, 0),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _behind() {
    final right = _shift.value > 0;
    final strength =
        (_shift.value.abs() / AppDimensions.hrPresRegSwipeThreshold).clamp(
          0.0,
          1.0,
        );
    return ExcludeSemantics(
      child: ColoredBox(
        color: (right ? widget.rightColor : AppColors.presenceMarkAbsent)
            .withValues(alpha: strength),
        child: Align(
          alignment: right ? Alignment.centerLeft : Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  right ? Icons.check : Icons.close,
                  color: AppColors.textOnDark,
                  size: AppSpacing.xl,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  right ? widget.rightLabel : widget.leftLabel,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textOnDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

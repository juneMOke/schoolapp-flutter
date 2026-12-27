import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le téléphone : glisser la ligne à droite la marque arrivée, à gauche
/// absente. Elle suit le doigt, le fond dit ce qui va se passer ; au-delà de
/// 90 px le geste part, sinon la ligne revient. Les boutons font la même
/// chose : le glisser n'est jamais le seul chemin.
class SwipeToMark extends StatefulWidget {
  final bool enabled;
  final String rightLabel;
  final String leftLabel;
  final Color rightColor;
  final VoidCallback onRight;

  /// Rend `false` quand le geste est abandonné : la ligne reprend sa place.
  final Future<bool> Function() onLeft;
  final Widget child;

  const SwipeToMark({
    super.key,
    required this.enabled,
    required this.rightLabel,
    required this.leftLabel,
    required this.rightColor,
    required this.onRight,
    required this.onLeft,
    required this.child,
  });

  @override
  State<SwipeToMark> createState() => _SwipeToMarkState();
}

class _SwipeToMarkState extends State<SwipeToMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shift;

  @override
  void initState() {
    super.initState();
    // Ici et non à la déclaration : sur une ligne qui ne glisse pas, `late` ne
    // le créerait qu'au `dispose`, trop tard.
    _shift = AnimationController.unbounded(vsync: this, value: 0);
  }

  @override
  void dispose() {
    _shift.dispose();
    super.dispose();
  }

  Future<void> _settle() async {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _shift.value = 0;
      return;
    }
    await _shift.animateTo(
      0,
      duration: AppMotion.entrance,
      curve: AppMotion.glide,
    );
  }

  void _release(DragEndDetails _) {
    final moved = _shift.value;
    if (moved >= AppDimensions.hrPresRegSwipeThreshold) {
      widget.onRight();
      unawaited(_settle());
    } else if (moved <= -AppDimensions.hrPresRegSwipeThreshold) {
      unawaited(widget.onLeft());
      unawaited(_settle());
    } else {
      unawaited(_settle());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: (details) => _shift.value += details.delta.dx,
      onHorizontalDragEnd: _release,
      onHorizontalDragCancel: () => unawaited(_settle()),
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

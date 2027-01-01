import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Le corps d'une popin qui confirme son geste sur place : attente, puis
/// tampon par-dessus (M10).
class ExpenseStampedBody extends StatelessWidget {
  final Widget child;

  /// Le geste est en route : la popin ne répond plus.
  final bool busy;
  final Widget? stamp;

  const ExpenseStampedBody({
    super.key,
    required this.child,
    this.busy = false,
    this.stamp,
  });

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      AbsorbPointer(absorbing: busy || stamp != null, child: child),
      if (busy && stamp == null)
        const PositionedDirectional(
          top: 0,
          start: 0,
          end: 0,
          child: LinearProgressIndicator(
            minHeight: AppDimensions.depTdbShareBar,
            color: AppColors.orDoux,
            backgroundColor: Colors.transparent,
          ),
        ),
      if (stamp case final stamp?) Positioned.fill(child: stamp),
    ],
  );
}

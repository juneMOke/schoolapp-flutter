import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_done_veil.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';

/// Une ligne tranchée : elle se teinte et dit la décision, glisse vers la
/// droite, puis sa place se referme (M6, M8). Aucun clic pendant ce temps.
class ExpenseQueueLeave extends StatelessWidget {
  /// `null` : la ligne reste.
  final ExpenseGesture? gesture;

  /// La décision est partie, le serveur n'a pas répondu : la ligne s'éteint
  /// et ne répond plus, sans rien annoncer.
  final bool sending;
  final Widget child;

  const ExpenseQueueLeave({
    super.key,
    required this.gesture,
    required this.child,
    this.sending = false,
  });

  static final Duration _total = AppMotion.rowLeave + AppMotion.standard;
  static final double _slideEnd =
      AppMotion.rowLeave.inMilliseconds / _total.inMilliseconds;

  /// La teinte tient 35 % du départ avant de glisser.
  static final double _slideStart = _slideEnd * AppDimensions.depLeaveHold;

  @override
  Widget build(BuildContext context) {
    final gesture = this.gesture;
    // L'arbre garde sa forme : la ligne ne perd pas son état en partant.
    return IgnorePointer(
      ignoring: gesture != null || sending,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: gesture == null ? 0 : 1),
        duration: gesture == null || MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : _total,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            AnimatedOpacity(
              opacity: sending ? AppDimensions.depRowIdleActions : 1,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppMotion.fast,
              child: child,
            ),
            if (gesture != null)
              Positioned.fill(child: ExpenseDoneVeil(gesture: gesture)),
          ],
        ),
        builder: (context, t, child) {
          final slide = Interval(
            _slideStart,
            _slideEnd,
            curve: AppMotion.inCurve,
          ).transform(t);
          final fold = Interval(_slideEnd, 1).transform(t);
          return ClipRect(
            clipBehavior: fold == 0 ? Clip.none : Clip.hardEdge,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: 1 - fold,
              child: Opacity(
                opacity: 1 - slide,
                child: Transform.translate(
                  offset: Offset(AppDimensions.rowLeaveSlide * slide, 0),
                  child: child,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

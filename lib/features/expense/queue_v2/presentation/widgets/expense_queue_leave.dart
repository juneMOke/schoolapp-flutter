import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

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

  static (Color, Color) _tone(ExpenseGesture gesture) => switch (gesture) {
    ExpenseGesture.approve => (AppColors.bleuArdoise, AppColors.depFilterOn),
    ExpenseGesture.visa => (
      AppColors.feeStatusPaid,
      AppColors.feeStatusPaidSoft,
    ),
    ExpenseGesture.refuse ||
    ExpenseGesture.flag => (AppColors.feeStatusDue, AppColors.feeStatusDueSoft),
    _ => (AppColors.textSecondary, AppColors.depDayTrack),
  };

  static String _word(AppLocalizations l10n, ExpenseGesture gesture) =>
      switch (gesture) {
        ExpenseGesture.approve => l10n.depValDoneApproved,
        ExpenseGesture.refuse => l10n.depValDoneRefused,
        ExpenseGesture.visa => l10n.expenseVisaVisaed,
        ExpenseGesture.flag => l10n.expenseVisaFlagged,
        _ => l10n.depValDoneRetracted,
      };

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
            if (gesture != null) _veil(context, gesture),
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

  Widget _veil(BuildContext context, ExpenseGesture gesture) {
    final (ink, soft) = _tone(gesture);
    return Positioned.fill(
      child: ColoredBox(
        color: soft.withValues(alpha: AppDimensions.depLeaveVeil),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_rounded, color: ink),
              const SizedBox(width: AppSpacing.sm),
              Text(
                _word(AppLocalizations.of(context)!, gesture),
                style: AppTypography.titleSmall.copyWith(color: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

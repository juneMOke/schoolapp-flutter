import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « ✓ Approuvée », posé sur la ligne que le serveur vient d'accepter (M6).
class ExpenseDoneVeil extends StatelessWidget {
  final ExpenseGesture gesture;

  const ExpenseDoneVeil({super.key, required this.gesture});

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

  @override
  Widget build(BuildContext context) {
    final (ink, soft) = _tone(gesture);
    return ColoredBox(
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
    );
  }
}

/// Le même mot, tenu un instant puis effacé : la ligne, elle, reste.
class ExpenseDoneFlash extends StatelessWidget {
  final ExpenseGesture gesture;

  const ExpenseDoneFlash({super.key, required this.gesture});

  static final Duration _total = AppMotion.dashArrivalLead + AppMotion.standard;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: _total,
      builder: (context, t, child) => Opacity(
        opacity:
            1 -
            Interval(
              AppMotion.dashArrivalLead.inMilliseconds / _total.inMilliseconds,
              1,
            ).transform(t),
        child: child,
      ),
      child: ExpenseDoneVeil(gesture: gesture),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre étapes d'une demande : déposée, approuvée, décaissée, retenue.
/// [done] sont faites, la suivante attend, les autres viendront.
class PayrollAdvanceSteps extends StatelessWidget {
  final int done;

  const PayrollAdvanceSteps({super.key, required this.done});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final steps = [
      (l10n.payrollLoansStepFiled, Icons.edit_outlined),
      (l10n.payrollLoansStepApproved, Icons.approval_outlined),
      (l10n.payrollLoansStepPaid, Icons.payments_outlined),
      (l10n.payrollLoansStepWithheld, Icons.repeat_rounded),
    ];
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, (label, icon)) in steps.indexed)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              if (i > 0)
                SizedBox(
                  width: AppSpacing.sm,
                  child: Divider(
                    color: i < done
                        ? AppColors.gestureOk
                        : AppColors.borderStrong,
                  ),
                ),
              Flexible(child: _step(l10n, i, label, icon)),
            ],
          ),
      ],
    );
  }

  Widget _step(AppLocalizations l10n, int index, String label, IconData icon) {
    final isDone = index < done;
    final isCurrent = index == done;
    final (ink, soft) = isDone
        ? (AppColors.gestureOk, AppColors.gestureOkSoft)
        : isCurrent
        ? (AppColors.gestureWarn, AppColors.gestureWarnSoft)
        : (AppColors.textMutedAa, AppColors.surfaceRaised);
    return Semantics(
      label: isDone
          ? l10n.payrollLoansStepDone(label)
          : isCurrent
          ? l10n.payrollLoansStepCurrent(label)
          : label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: soft,
          borderRadius: AppRadius.brPill,
          border: Border.all(
            color: isDone || isCurrent ? ink : AppColors.borderStrong,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Icon(
              isDone ? Icons.check_rounded : icon,
              size: AppSpacing.md,
              color: ink,
            ),
            Flexible(
              child: Text(
                label,
                style: AppTypography.labelSmall.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

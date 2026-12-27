import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_columns.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Total · 14 agents » : l'équation du bandeau, redite au pied. Une ligne par
/// devise, avec les agents qu'elle paie.
class RecapTotal extends StatelessWidget {
  final HrAttendanceRecap recap;
  final bool stacked;

  const RecapTotal({super.key, required this.recap, required this.stacked});

  @override
  Widget build(BuildContext context) {
    final amounts = recap.hasPay
        ? recap.totals.amounts ?? const <HrAttendanceRecapAmount>[]
        : const <HrAttendanceRecapAmount>[];
    return Container(
      color: AppColors.rowHoverWash,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (amounts.isEmpty)
            _label(AppLocalizations.of(context)!, recap.staff.length, null)
          else
            for (final amount in amounts)
              _line(context, amount, alone: amounts.length == 1),
        ],
      ),
    );
  }

  Widget _line(
    BuildContext context,
    HrAttendanceRecapAmount amount, {
    required bool alone,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final label = alone
        ? _label(l10n, recap.staff.length, null)
        : _label(
            l10n,
            recap.staff
                .where((row) => row.pay?.currency == amount.currency)
                .length,
            amount.currency,
          );
    final deducted = amount.absenceDeductionInCents;
    final deduction = Text(
      deducted == 0
          ? l10n.hrPresenceNoValue
          : RecapText.minus(deducted, amount.currency),
      style: AppTypography.labelLarge.copyWith(
        color: deducted == 0
            ? AppColors.textMutedAa
            : AppColors.presenceMarkAbsentInk,
        fontWeight: FontWeight.w700,
      ),
    );
    final toPay = Text(
      RecapText.money(amount.grossAfterAbsenceInCents, amount.currency),
      style: AppTypography.titleSmall.copyWith(
        color: AppColors.financeInk,
        fontWeight: FontWeight.w700,
      ),
    );
    if (stacked) {
      return Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        children: [
          label,
          // Deux gros montants en francs passent à la ligne, jamais coupés.
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.md,
            children: [if (deducted > 0) deduction, toPay],
          ),
        ],
      );
    }
    return RecapColumns(
      agent: label,
      presence: const SizedBox.shrink(),
      absences: const SizedBox.shrink(),
      figures: [
        Text(
          RecapText.money(amount.grossInCents, amount.currency),
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        deduction,
        toPay,
      ],
    );
  }

  static Widget _label(AppLocalizations l10n, int count, String? currency) =>
      Text(
        [l10n.hrPresenceRecapTotal(count), ?currency].join(' · '),
        style: AppTypography.labelLarge.copyWith(
          color: AppColors.financeInk,
          fontWeight: FontWeight.w700,
        ),
      );
}

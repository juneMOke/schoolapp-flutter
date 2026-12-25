import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bon de sortie (R13) : son numéro, son état — celui de la dépense —, sa
/// barre à trois segments, et l'impression.
class ExpenseSheetSlip extends StatelessWidget {
  final Expense expense;

  /// `null` : hors ligne, ou pas encore de numéro.
  final VoidCallback? onPrint;
  final bool printing;

  const ExpenseSheetSlip({
    super.key,
    required this.expense,
    required this.onPrint,
    this.printing = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final number = expense.slipNumber;
    final (label, ink, steps) = _state(l10n);
    final voided = steps == 0;
    final issued = expense.submittedAt?.toLocal() ?? expense.expenseDate;
    final lines = number == null
        ? l10n.depSheetSlipPendingHint
        : voided
        ? l10n.depSheetSlipKept
        : [
            l10n.depSheetSlipIssued(
              MaterialLocalizations.of(context).formatCompactDate(issued),
            ),
            if (expense.isPaid &&
                expense.fundingSource == ExpenseFundingSource.cash)
              l10n.depSheetSlipSigned,
          ].join(' ');
    return ExpenseSheetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.depFilterMenuMaxHeight,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      color: AppColors.terreCuite,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: number == null
                                      ? l10n.depSheetSlipPending
                                      : l10n.depSheetSlip(number),
                                  style: voided
                                      ? const TextStyle(
                                          decoration:
                                              TextDecoration.lineThrough,
                                        )
                                      : null,
                                ),
                                const TextSpan(text: ' · '),
                                TextSpan(
                                  text: label,
                                  style: TextStyle(color: ink),
                                ),
                              ],
                            ),
                            style: AppTypography.labelLarge,
                          ),
                          Text(
                            lines,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (number != null)
                EteeloButton.secondary(
                  label: l10n.depSheetSlipPrint,
                  icon: Icons.print_outlined,
                  onPressed: printing ? null : onPrint,
                  isLoading: printing,
                  fullWidth: false,
                ),
            ],
          ),
          if (!voided && !expense.isDeclaration) ...[
            const SizedBox(height: AppSpacing.sm),
            _Bar(steps: steps),
          ],
        ],
      ),
    );
  }

  /// L'état, sa couleur, et le nombre de segments pleins (0 : annulé).
  (String, Color, int) _state(AppLocalizations l10n) {
    if (expense.isCancelledDeclaration || expense.isWithdrawn) {
      return (l10n.depSheetSlipCancelled, AppColors.error, 0);
    }
    return switch (expense.status) {
      ExpenseStatus.pending => (
        l10n.depSheetSlipWaiting,
        AppColors.feeStatusPartialInk,
        1,
      ),
      ExpenseStatus.approved => (
        l10n.depSheetSlipToPay,
        AppColors.bleuArdoise,
        2,
      ),
      ExpenseStatus.paid => (l10n.depSheetSlipPaid, AppColors.feeStatusPaid, 3),
      ExpenseStatus.refused => (l10n.depSheetSlipRefused, AppColors.error, 0),
      ExpenseStatus.retracted => (
        l10n.depSheetSlipRetracted,
        AppColors.error,
        0,
      ),
    };
  }
}

class _Bar extends StatelessWidget {
  final int steps;

  const _Bar({required this.steps});

  static const _colors = [
    AppColors.feeStatusPartialInk,
    AppColors.bleuArdoise,
    AppColors.feeStatusPaid,
  ];

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.xs,
    children: [
      for (var i = 0; i < _colors.length; i++)
        Expanded(
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.modeSwitch,
            height: AppDimensions.depSheetBar,
            decoration: BoxDecoration(
              color: i < steps ? _colors[i] : AppColors.border,
              borderRadius: AppRadius.brPill,
            ),
          ),
        ),
    ],
  );
}

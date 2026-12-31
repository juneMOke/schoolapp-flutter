import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Avance retenue en une fois, ou prêt étalé : deux cartes, dont l'école peut
/// avoir coupé l'une.
class PayrollAdvanceKindPicker extends StatelessWidget {
  final bool loan;
  final int maxMonths;
  final bool canAdvance;
  final bool canLoan;
  final ValueChanged<bool> onLoan;

  const PayrollAdvanceKindPicker({
    super.key,
    required this.loan,
    required this.maxMonths,
    required this.canAdvance,
    required this.canLoan,
    required this.onLoan,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (canAdvance)
            Expanded(
              child: _card(
                false,
                Icons.volunteer_activism_outlined,
                l10n.payrollLoansPickAdvance,
                l10n.payrollLoansPickAdvanceHint,
              ),
            ),
          if (canLoan)
            Expanded(
              child: _card(
                true,
                Icons.account_balance_outlined,
                l10n.payrollLoansPickLoan,
                l10n.payrollLoansPickLoanHint(maxMonths),
              ),
            ),
        ],
      ),
    );
  }

  Widget _card(bool value, IconData icon, String title, String hint) {
    final selected = value == loan;
    final ink = selected ? AppColors.bleuArdoise : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.stateHover : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(
            color: selected ? AppColors.bleuArdoise : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onLoan(value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                spacing: AppSpacing.sm,
                children: [
                  Icon(icon, color: ink),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: AppTypography.labelLarge.copyWith(color: ink),
                        ),
                        Text(
                          hint,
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
          ),
        ),
      ),
    );
  }
}

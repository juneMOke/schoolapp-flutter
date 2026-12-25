import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bon de sortie : il passe à « payé », et se signe quand l'argent sort
/// en espèces.
class ExpensePaySlipNote extends StatelessWidget {
  final Expense expense;
  final bool cash;

  const ExpensePaySlipNote({
    super.key,
    required this.expense,
    required this.cash,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final number = expense.slipNumber;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.receipt_long_outlined,
          size: AppDimensions.depRowActionIcon,
          color: AppColors.terreCuite,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            [
              number == null ? l10n.depPaySlipPending : l10n.depPaySlip(number),
              if (cash) l10n.depPaySlipSign,
            ].join(' '),
            style: AppTypography.bodySmall,
          ),
        ),
      ],
    );
  }
}

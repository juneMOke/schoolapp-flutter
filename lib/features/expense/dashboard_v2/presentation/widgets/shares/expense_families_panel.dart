import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_block.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/shares/expense_family_row.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_labels.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/common/expense_overview_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc D : les familles d'une devise, par montant décroissant.
class ExpenseFamiliesPanel extends StatelessWidget {
  final ExpenseOverviewCurrency block;
  final bool salariesVisible;

  /// « Divers » dépasse 15 % dans cette devise.
  final bool miscHigh;
  final Map<String, ExpenseType> types;

  /// `null` : le compte n'entre pas dans les Dépenses salariales.
  final VoidCallback? onSalaries;
  final void Function(ExpenseStatsTypeShare type, String label) onType;

  const ExpenseFamiliesPanel({
    super.key,
    required this.block,
    required this.salariesVisible,
    required this.miscHigh,
    required this.types,
    required this.onSalaries,
    required this.onType,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currency = ExpenseOverviewLabels.inline(l10n, block.currency);
    final highest = block.families.fold(
      0,
      (max, f) => f.tally.amount > max ? f.tally.amount : max,
    );
    return ExpenseOverviewPanel(
      icon: Icons.layers_outlined,
      tone: FinDashLook.ink(block.currency),
      toneSoft: FinDashLook.wash(block.currency),
      title: l10n.depTdbFamilies(currency),
      subtitle: block.families.any((f) => f.isSalaries)
          ? l10n.depTdbFamiliesHintSalaries
          : l10n.depTdbFamiliesHint,
      child: block.families.isEmpty
          ? Text(
              l10n.depTdbFamiliesNone(currency),
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, family) in block.families.indexed)
                  ExpenseFamilyRow(
                    key: ValueKey(family.code),
                    index: i,
                    family: family,
                    currency: block.currency,
                    fraction: highest == 0 ? 0 : family.tally.amount / highest,
                    miscPercent: miscHigh ? block.miscSharePercent : null,
                    types: types,
                    onSalaries: onSalaries,
                    onType: onType,
                  ),
              ],
            ),
    );
  }
}

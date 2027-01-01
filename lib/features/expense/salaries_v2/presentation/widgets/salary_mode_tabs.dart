import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sliding_tabs.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Tous modes · Espèces · Mobile money · Virement » : au téléphone les
/// libellés se replient en pastilles sur deux rangs plutôt que de se couper.
class SalaryModeTabs extends StatelessWidget {
  final PayoutMode? selected;
  final ValueChanged<PayoutMode?> onSelected;

  /// Combien de chacun ; `null` : pas de compte.
  final int Function(PayoutMode? mode)? countOf;

  const SalaryModeTabs({
    super.key,
    required this.selected,
    required this.onSelected,
    this.countOf,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final modes = <PayoutMode?>[null, ...PayoutMode.values];
    String label(PayoutMode? mode) =>
        mode == null ? l10n.depSalAllModes : PayrollLabels.mode(l10n, mode);
    return LayoutBuilder(
      builder: (context, box) {
        // Sans compte, le rang est plus court ; un texte agrandi l'allonge.
        final needed = countOf == null
            ? AppBreakpoints.dialogCompactMax
            : AppBreakpoints.detailCompactMax;
        if (box.maxWidth >= MediaQuery.textScalerOf(context).scale(needed)) {
          return ExpenseSlidingTabs<PayoutMode?>(
            selected: selected,
            onSelected: onSelected,
            tabs: [
              for (final mode in modes)
                ExpenseSlidingTab(
                  value: mode,
                  label: label(mode),
                  dot: mode == null ? null : SalaryLabels.modeInk(mode),
                  count: switch (countOf?.call(mode)) {
                    0 => null,
                    final count => count,
                  },
                ),
            ],
          );
        }
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final mode in modes)
              EteeloFilterChip(
                label: countOf == null
                    ? label(mode)
                    : l10n.depSalCounter(label(mode), countOf!(mode)),
                selected: selected == mode,
                color: AppColors.terreCuite,
                soft: AppColors.terreCuiteSoft,
                ink: AppColors.terreCuiteDark,
                onTap: () => onSelected(mode),
              ),
          ],
        );
      },
    );
  }
}

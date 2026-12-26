import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le fantôme de la liste au premier chargement.
class ExpenseRegisterLoading extends StatelessWidget {
  const ExpenseRegisterLoading({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ResultsPanel.decoration(),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: EteeloListSkeleton(
        rowCount: 6,
        showAvatar: false,
        semanticsLabel: AppLocalizations.of(context)!.depRegLoading,
      ),
    ),
  );
}

/// Deux vides : la période n'a rien, ou les filtres ne laissent rien passer.
class ExpenseRegisterEmpty extends StatelessWidget {
  final bool filtered;

  /// « ce mois », et les jours en toutes lettres.
  final String period;
  final String window;
  final VoidCallback onReset;

  /// `null` : l'année entière est déjà affichée.
  final VoidCallback? onYear;

  const ExpenseRegisterEmpty({
    super.key,
    required this.filtered,
    required this.period,
    required this.window,
    required this.onReset,
    required this.onYear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      label: filtered ? l10n.depRegNoMatch : l10n.depRegEmptyPeriod(period),
      description: filtered
          ? l10n.depRegNoMatchHint
          : l10n.depRegEmptyPeriodHint(window),
      fullWidthCard: true,
      accentColor: AppColors.terreCuite,
      primaryAction: filtered
          ? EteeloButton.primary(
              label: l10n.expenseResetFilters,
              icon: Icons.restart_alt_rounded,
              onPressed: onReset,
              fullWidth: false,
            )
          : onYear == null
          ? null
          : EteeloButton.primary(
              label: l10n.depRegShowYear,
              icon: Icons.calendar_month_outlined,
              onPressed: onYear,
              fullWidth: false,
            ),
    );
  }
}

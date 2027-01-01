import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_question.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le premier chargement.
class PaymentsLoading extends StatelessWidget {
  const PaymentsLoading({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ResultsPanel.decoration(),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: EteeloListSkeleton(
        rowCount: 8,
        semanticsLabel: AppLocalizations.of(context)!.payrollPaymentsLoading,
      ),
    ),
  );
}

/// Rien à montrer : un fichier du personnel vide, des filtres trop serrés, ou
/// aucun paiement encore (Q12).
class PaymentsEmpty extends StatelessWidget {
  final PayrollPaymentsState state;
  final VoidCallback onClear;

  /// `null` : le compte ne prépare pas de paiement.
  final VoidCallback? onCreate;
  final VoidCallback onOpenStaff;

  const PaymentsEmpty({
    super.key,
    required this.state,
    required this.onClear,
    required this.onCreate,
    required this.onOpenStaff,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final question = state.question;
    final month = question.month;
    final noStaff =
        state.snapshot.members.isEmpty && state.snapshot.hasEverSynced;
    final agents = question.view == PayrollPaymentsView.agents;
    final (title, hint) = noStaff
        ? (l10n.payrollPaymentsNoStaffTitle, l10n.payrollPaymentsNoStaffHint)
        : agents
        ? (l10n.payrollPaymentsEmptyAgents, l10n.payrollPaymentsEmptyAgentsHint)
        : (
            l10n.payrollPaymentsEmptyTitle,
            month != null
                ? l10n.payrollPaymentsEmptyMonth(
                    PayrollPaymentLabels.month(context, month),
                  )
                : question.hasFilters
                ? l10n.payrollPaymentsEmptyFiltered
                : l10n.payrollPaymentsEmptyFirst,
          );
    KubaButton button(String label, IconData icon, VoidCallback onPressed) =>
        KubaButton(
          label: label,
          icon: icon,
          height: AppDimensions.minTouchTarget,
          onPressed: onPressed,
        );
    return EteeloEmptyResult(
      medallionIcon: noStaff ? Icons.groups_outlined : Icons.payments_outlined,
      label: title,
      description: hint,
      primaryAction: noStaff
          ? button(
              l10n.payrollPaymentsOpenStaffFile,
              Icons.groups_outlined,
              onOpenStaff,
            )
          : question.hasFilters || month != null
          ? KubaButton(
              label: l10n.payrollPaymentsClearFilters,
              icon: Icons.filter_alt_off_outlined,
              tone: KubaButtonTone.outline,
              height: AppDimensions.minTouchTarget,
              onPressed: onClear,
            )
          : onCreate == null || agents
          ? null
          : button(
              l10n.payrollPaymentsPaySalaries,
              Icons.add_rounded,
              onCreate!,
            ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_deduction.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_notice_with_action.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que le mois choisi a à dire, repris du livre du mois : un geste refusé
/// par le serveur (une réouverture), une retenue saisie dans une autre devise,
/// une retenue refusée — à lire par l'économe, jamais effacée en silence.
class PaymentsMonthNotices extends StatelessWidget {
  final PayrollMonthView view;
  final PayrollSnapshot snapshot;
  final String Function(String staffMemberId) nameOf;

  /// `null` : le compte ne fait que lire.
  final VoidCallback? onDismissRefused;

  const PaymentsMonthNotices({
    super.key,
    required this.view,
    required this.snapshot,
    required this.nameOf,
    required this.onDismissRefused,
  });

  static bool shows(PayrollMonthView view) =>
      view.lastRefusal != null ||
      view.deductionIssues.refused.isNotEmpty ||
      (view.deductionIssues.foreign.isNotEmpty && !view.phase.isLocked);

  String _named(AppLocalizations l10n, PayrollDeductionEntry entry) {
    final name = nameOf(entry.staffMemberId);
    final type = snapshot.deductionTypes
        .where((type) => type.id == entry.deductionTypeId)
        .firstOrNull;
    return type == null ? name : l10n.payrollDeductionNamed(name, type.label);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final refusal = view.lastRefusal;
    final issues = view.deductionIssues;
    final foreign = issues.foreign
        .map((entry) => _named(l10n, entry))
        .join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        if (refusal != null)
          PayrollTone.alert.notice(
            l10n.payrollGestureRefused(
              PayrollLabels.serverRefusal(
                l10n,
                refusal.syncErrorCode ?? refusal.syncError,
                month: PayrollLabels.month(context, view.month),
              ),
            ),
            icon: Icons.error_outline,
          ),
        if (foreign.isNotEmpty && !view.phase.isLocked)
          PayrollTone.alert.notice(
            view.phase == PayrollPhase.submitted
                ? l10n.payrollDeductionForeignNoticeSubmitted(foreign)
                : l10n.payrollDeductionForeignNotice(foreign),
            icon: Icons.currency_exchange,
          ),
        if (issues.refused.isNotEmpty)
          PayrollNoticeWithAction(
            notice: PayrollTone.alert.notice(
              l10n.payrollDeductionRefusedNotice(
                issues.refused
                    .map(
                      (entry) => l10n.payrollDeductionRefusedItem(
                        _named(l10n, entry),
                        PayrollLabels.serverRefusal(l10n, entry.syncErrorCode),
                      ),
                    )
                    .join(', '),
              ),
              icon: Icons.remove_circle_outline,
            ),
            action: onDismissRefused == null
                ? null
                : KubaButton(
                    label: l10n.payrollDeductionRefusedDismiss,
                    tone: KubaButtonTone.outline,
                    height: AppDimensions.minTouchTarget,
                    onPressed: onDismissRefused,
                  ),
          ),
      ],
    );
  }
}

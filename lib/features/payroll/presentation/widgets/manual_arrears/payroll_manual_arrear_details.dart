import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_gesture.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_amount_row.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/manual_arrears/payroll_manual_arrear_proofs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le contenu de la fenêtre d'un arriéré créé à la main : état, montants,
/// agents, preuves, histoire.
class PayrollManualArrearDetails extends StatelessWidget {
  final ManualArrear arrear;
  final PayrollSnapshot snapshot;

  const PayrollManualArrearDetails({
    super.key,
    required this.arrear,
    required this.snapshot,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final tag in PayrollDebtLabels.status(l10n, arrear))
              tag.pill(),
          ],
        ),
        ..._warnings(l10n),
        _facts(context, l10n),
        _agents(l10n),
        if (arrear.proofs.isNotEmpty) PayrollManualArrearProofs(arrear: arrear),
        if (arrear.gestures.isNotEmpty) _story(context, l10n),
      ],
    );
  }

  /// Ce qui demande une réponse : un refus, un signalement.
  List<Widget> _warnings(AppLocalizations l10n) {
    final refused = arrear.gestures.where((g) => g.isRefused).lastOrNull;
    final flag = arrear.reviewStatus == PayrollReviewStatus.flagged
        ? arrear.flag
        : null;
    return [
      if (arrear.status == null)
        PayrollTone.alert.notice(
          l10n.payrollManualSendRefused(
            PayrollDebtLabels.serverRefusal(l10n, arrear.syncErrorCode),
          ),
          icon: Icons.error_outline,
        ),
      if (arrear.rejectionReason case final reason?)
        PayrollTone.alert.notice(
          l10n.payrollManualRejectedFor(reason),
          icon: Icons.cancel_outlined,
        ),
      if (flag != null)
        PayrollTone.submitted.notice(
          l10n.payrollManualFlaggedFor(
            [flag.label ?? flag.code, ?_filled(flag.note)].join(' · '),
          ),
          icon: Icons.flag_outlined,
        ),
      if (refused != null)
        PayrollTone.alert.notice(
          l10n.payrollManualGestureRefused(
            PayrollDebtLabels.gesture(l10n, refused.kind),
            PayrollDebtLabels.serverRefusal(l10n, refused.syncErrorCode),
          ),
          icon: Icons.error_outline,
        ),
    ];
  }

  Widget _facts(BuildContext context, AppLocalizations l10n) {
    String money(int cents) => PayrollLabels.money(cents, arrear.currency);
    final declaration = arrear.declaration;
    final due = arrear.status == ManualArrearStatus.approved;
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PayrollAmountRow(
            l10n.payrollManualPeriod,
            PayrollDebtLabels.monthTitle(context, arrear.originMonth),
          ),
          PayrollAmountRow(
            l10n.payrollManualPerAgent,
            money(arrear.amountPerStaffInCents),
          ),
          PayrollAmountRow(
            l10n.payrollManualTotalFor(arrear.staffMemberIds.length),
            money(arrear.totalInCents),
          ),
          if (due || arrear.status == ManualArrearStatus.settled)
            PayrollAmountRow(
              l10n.payrollManualColLeft,
              money(due ? arrear.remainingInCents : 0),
              ink: due ? AppColors.error : null,
            ),
          if (arrear.reason?.trim() case final reason? when reason.isNotEmpty)
            _text(l10n.payrollManualReason, reason),
          if (declaration != null)
            _text(
              l10n.payrollManualAgreement,
              [
                declaration.approvalMethodLabel ??
                    declaration.approvalMethodCode,
                ?_filled(declaration.note),
              ].join(' · '),
            ),
        ],
      ),
    );
  }

  static String? _filled(String? text) =>
      (text?.trim() ?? '').isEmpty ? null : text!.trim();

  static Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(text, style: AppTypography.titleSmall),
  );

  static Widget _text(String label, String value) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(value, style: AppTypography.bodyMedium),
      ],
    ),
  );

  Widget _agents(AppLocalizations l10n) => KubaPopinCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(l10n.payrollManualColAgents),
        for (final id in arrear.staffMemberIds)
          PayrollAmountRow(
            snapshot.member(id)?.fullName ?? id,
            arrear.status == ManualArrearStatus.approved &&
                    arrear.paidTo(id) > 0
                ? l10n.payrollManualLeft(
                    PayrollLabels.money(
                      arrear.remainingOf(id),
                      arrear.currency,
                    ),
                  )
                : PayrollLabels.money(
                    arrear.amountPerStaffInCents,
                    arrear.currency,
                  ),
          ),
      ],
    ),
  );

  Widget _story(BuildContext context, AppLocalizations l10n) => KubaPopinCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(l10n.payrollManualStory),
        for (final gesture in arrear.gestures)
          if (!gesture.isRefused) _gesture(context, l10n, gesture),
      ],
    ),
  );

  Widget _gesture(
    BuildContext context,
    AppLocalizations l10n,
    PayrollPaymentGesture gesture,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Text.rich(
      TextSpan(
        text: PayrollDebtLabels.gesture(l10n, gesture.kind),
        style: AppTypography.labelLarge,
        children: [
          TextSpan(
            text: [
              '',
              PayrollLabels.dated(context, gesture.at),
              ?gesture.authorName,
              if (gesture.isInFlight) l10n.payrollManualSending.toLowerCase(),
            ].join(' · '),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_agent_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/agent/payment_split_bar.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_pills.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_contract_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// En tête de la fenêtre d'un agent : qui il est, la part de son dû que ce
/// paiement lui verse, et ce qui devient arriéré.
class PaymentAgentHead extends StatelessWidget {
  final PayrollPaymentEntry entry;
  final PayrollAgentPayment payment;
  final StaffMember? member;

  const PaymentAgentHead({
    super.key,
    required this.entry,
    required this.payment,
    required this.member,
  });

  String _money(int cents) => PayrollPaymentLabels.money(cents, entry.currency);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = payment.line;
    final mode = line.disbursements.lastOrNull?.mode ?? line.line?.plannedMode;
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            children: [
              PersonAvatar(
                firstName: member?.firstName ?? '',
                lastName: member?.lastName ?? line.staffMemberId,
                personId: line.staffMemberId,
                size: AppDimensions.payAgentAvatarLarge,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (member?.jobTitle case final job? when job.isNotEmpty)
                      Text(
                        job,
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.financeInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    PaymentPills(entry: entry),
                    if (payment.month?.line.contractKind case final kind?)
                      StaffContractBadge(kind: kind),
                    for (final text in [
                      ?member?.staffNumber,
                      if (mode != null) PayrollLabels.mode(l10n, mode),
                    ])
                      Text(
                        text,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              _ring(l10n, line.sharePercent),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              _figure(
                l10n.payrollPaymentsAgentDue,
                line.dueInCents,
                AppColors.financeInk,
              ),
              _figure(
                entry.isPaid
                    ? l10n.payrollPaymentsAgentReceived
                    : l10n.payrollPaymentsColToPay,
                payment.thisInCents,
                AppColors.gestureOk,
              ),
              _figure(
                l10n.payrollPaymentsAgentLeft,
                payment.leftInCents,
                AppColors.gestureWarn,
              ),
            ],
          ),
          PaymentSplitBar(
            parts: [
              (payment.thisInCents, AppColors.vertSavane),
              (payment.leftInCents, AppColors.orDoux),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ring(AppLocalizations l10n, int percent) => Semantics(
    label:
        '${l10n.payrollPaymentsSharePart(percent)} '
        '${l10n.payrollPaymentsAgentShare}',
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: AppDimensions.payRing,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ResultsRing(
            fraction: percent / 100,
            size: AppDimensions.payRing,
            stroke: AppDimensions.payRingStroke,
            color: AppColors.orDoux,
          ),
          MediaQuery.withNoTextScaling(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.payrollPaymentsSharePart(percent),
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.payrollPaymentsAgentShare,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _figure(String label, int cents, Color ink) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textMutedAa,
          ),
        ),
        Text(
          _money(cents),
          style: AppTypography.titleMedium.copyWith(
            color: ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

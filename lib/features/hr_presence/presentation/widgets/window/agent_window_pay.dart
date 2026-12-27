import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_month.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Effet sur la paie » : l'opération que fait la Paie, avec les montants
/// du serveur (ou du même moteur sur la tablette). La carte n'existe pas pour
/// qui ne voit pas la paie.
class AgentWindowPay extends StatelessWidget {
  final HrAttendanceAgentPay effect;

  /// `AAAA-MM`.
  final String month;

  const AgentWindowPay({super.key, required this.effect, required this.month});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pay = effect.pay;
    String money(int cents) => MoneyFormat.format(Money(cents, pay.currency));
    final deduction = pay.absenceDeductionInCents ?? 0;
    final kept = deduction > 0;
    final (chips, message) = pay.isHourly
        ? (
            [
              _Chip(
                PresenceLabels.hours(l10n, effect.workedMinutes),
                l10n.hrPresFilePayHours,
              ),
              const _Operator('×'),
              _Chip(money(pay.hourlyRateInCents!), l10n.hrPresFilePayRate),
              const _Operator('='),
              _Chip(
                money(pay.baseInCents),
                l10n.hrPresFilePayGross,
                tone: PresenceStatus.present,
              ),
            ],
            l10n.hrPresFilePayHourly,
          )
        : !effect.deductionEnabled
        ? (const <Widget>[], l10n.hrPresFilePayOff)
        : (
            [
              _Chip(money(pay.baseInCents), l10n.hrPresFilePayBase),
              const _Operator('÷'),
              _Chip(
                l10n.hrPresFileDays(effect.workingDays),
                l10n.hrPresFilePayWorkingDays,
              ),
              const _Operator('×'),
              _Chip(
                l10n.hrPresFileDays(effect.unjustifiedAbsences),
                l10n.hrPresFilePayUnjustified,
              ),
              const _Operator('='),
              _Chip(
                money(deduction),
                l10n.hrPresFilePayDeduction,
                tone: kept ? PresenceStatus.absent : PresenceStatus.present,
              ),
            ],
            '${l10n.hrPresFilePayAfter(money(pay.grossAfterAbsenceInCents))} '
                '${l10n.hrPresFilePayFree}',
          );
    return AgentWindowCard(
      icon: Icons.payments_outlined,
      title: l10n.hrPresFilePay(
        PresenceLabels.month(MaterialLocalizations.of(context), month),
      ),
      trailing: AgentWindowPill(
        label: l10n.hrPresFilePayRule,
        fill: AppColors.bleuArdoiseSoft,
        ink: AppColors.bleuArdoise,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (chips.isNotEmpty)
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: chips,
            ),
          Text(
            message,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Operator extends StatelessWidget {
  final String sign;

  const _Operator(this.sign);

  @override
  Widget build(BuildContext context) => Text(
    sign,
    style: AppTypography.titleSmall.copyWith(color: AppColors.textMutedAa),
  );
}

class _Chip extends StatelessWidget {
  final String value;
  final String label;
  final PresenceStatus? tone;

  const _Chip(this.value, this.label, {this.tone});

  @override
  Widget build(BuildContext context) {
    final status = tone;
    final colors = status == null ? null : PresenceTone.of(status);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + AppSpacing.xs / 2,
          vertical: AppSpacing.tight,
        ),
        decoration: BoxDecoration(
          color: colors?.soft ?? AppColors.finFeesDateSoft,
          borderRadius: AppRadius.brMd,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: AppTypography.titleSmall.copyWith(
                color: colors?.ink ?? AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.labelSmall.copyWith(
                color: colors?.ink ?? AppColors.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

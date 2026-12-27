import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'effet des absences sur la paie du mois : une ligne par devise, jamais
/// deux additionnées. Sans `hr.pay.read`, la bande reste et ne dit aucun
/// montant.
class PayEffectBand extends StatelessWidget {
  final HrAttendanceOverview overview;
  final Map<String, StaffMember> members;
  final VoidCallback onRecap;

  const PayEffectBand({
    super.key,
    required this.overview,
    required this.members,
    required this.onRecap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final effect = overview.payEffect;
    final month = HrPresenceDashLabels.month(
      effect?.month ?? overview.month,
      MaterialLocalizations.of(context),
    );
    // « d'avril », « d'août », « d'octobre » : ignoré hors du français.
    final elided = '${month.startsWith(RegExp('[ao]'))}';
    final due = effect != null && effect.hasDeduction;
    final text = _Text(
      titles: switch (effect) {
        null => [l10n.hrPresDashPayHidden(elided, month)],
        _ when due => [
          for (final total in effect.totals)
            if (total.absenceDeductionInCents > 0)
              l10n.hrPresDashPayDue(elided, month, _amount(total)),
        ],
        _ => [l10n.hrPresDashPayNone(elided, month)],
      },
      detail: switch (effect) {
        null => l10n.hrPresDashPayHiddenHint,
        _ when due =>
          effect.top
              .map(
                (agent) => l10n.hrPresDashPayAgent(
                  members[agent.staffMemberId]?.displayName ??
                      l10n.hrPresDashUnknownAgent,
                  _amount(agent),
                ),
              )
              .join(' · '),
        HrAttendancePayEffect(deductionEnabled: false) =>
          l10n.hrPresDashPayOffHint,
        _ => l10n.hrPresDashPayNoneHint,
      },
    );
    final tone = due
        ? AppColors.presenceMarkAbsent
        : AppColors.presenceMarkPresent;
    final soft = due
        ? AppColors.presenceMarkAbsentSoft
        : AppColors.presenceMarkPresentSoft;
    final icon = Container(
      width: AppDimensions.hrPresDashPayIcon,
      height: AppDimensions.hrPresDashPayIcon,
      decoration: BoxDecoration(color: tone, borderRadius: AppRadius.brMd),
      child: const Icon(
        Icons.payments_outlined,
        size: AppSpacing.xl,
        color: AppColors.surfaceRaised,
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [soft, AppColors.surfaceRaised],
          stops: const [0, 0.6],
        ),
        borderRadius: AppRadius.brCard,
        border: Border.all(
          color: due
              ? AppColors.presenceMarkAbsentBorder
              : AppColors.presenceMarkPresentBorder,
        ),
        boxShadow: AppElevation.shadowCard,
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final head = Row(
            children: [
              icon,
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: text),
            ],
          );
          final button = _button(l10n);
          if (box.maxWidth >= AppBreakpoints.hrPresDashPayRowMin) {
            return Row(
              children: [
                Expanded(child: head),
                const SizedBox(width: AppSpacing.lg),
                button,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              head,
              const SizedBox(height: AppSpacing.md),
              button,
            ],
          );
        },
      ),
    );
  }

  static String _amount(HrAttendanceDeduction deduction) => MoneyFormat.format(
    Money(deduction.absenceDeductionInCents, deduction.currency),
  );

  Widget _button(AppLocalizations l10n) => FilledButton(
    onPressed: onRecap,
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.bleuArdoise,
      foregroundColor: AppColors.surfaceRaised,
      shape: const StadiumBorder(),
      minimumSize: const Size(0, AppDimensions.minTouchTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      textStyle: AppTypography.finance.copyWith(fontWeight: FontWeight.w600),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(l10n.hrPresDashPayRecap)),
        const SizedBox(width: AppSpacing.sm),
        const Icon(Icons.arrow_forward_rounded, size: AppSpacing.lg),
      ],
    ),
  );
}

class _Text extends StatelessWidget {
  final List<String> titles;
  final String detail;

  const _Text({required this.titles, required this.detail});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final title in titles)
        Text(
          title,
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w700,
          ),
        ),
      if (detail.isNotEmpty)
        Text(
          detail,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
    ],
  );
}

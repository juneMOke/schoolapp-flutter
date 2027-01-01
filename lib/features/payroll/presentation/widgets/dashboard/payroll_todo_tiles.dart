import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/grid/equal_height_row.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_dashboard_reading.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_cost_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « À traiter » : ce que l'école doit, ce qu'on lui doit, les absences
/// retenues ; puis les agents dont les retenues dépassent le salaire.
class PayrollTodoTiles extends StatelessWidget {
  final PayrollDashboard dashboard;
  final PayrollDashboardCurrency section;
  final VoidCallback onSettle;
  final VoidCallback onAdvances;

  /// `null` : ce compte ne lit pas les présences.
  final VoidCallback? onRecap;

  const PayrollTodoTiles({
    super.key,
    required this.dashboard,
    required this.section,
    required this.onSettle,
    required this.onAdvances,
    required this.onRecap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currency = section.currency;
    final debts = [
      for (final debt in PayrollDashboardReading.debts(dashboard, currency))
        if (debt.currency == currency) debt,
    ];
    final loans = [
      for (final advance in dashboard.advances)
        if (advance.currency == currency && advance.phase.isOngoing) advance,
    ];
    final absence = section.forecast.absenceInCents;
    final tiles = [
      _Tile(
        icon: Icons.schedule_rounded,
        tone: AppColors.error,
        soft: AppColors.finDashPointRedSoft,
        label: l10n.payrollTbTileArrears,
        cents: debts.fold(0, (sum, debt) => sum + debt.cents),
        currency: currency,
        detail: debts.isEmpty
            ? l10n.payrollTbTileArrearsNone
            : l10n.payrollTbTileArrearsHint(debts.length),
        action: l10n.payrollTbSettle,
        onTap: onSettle,
      ),
      _Tile(
        icon: Icons.volunteer_activism_outlined,
        tone: AppColors.gestureWarn,
        soft: AppColors.gestureWarnSoft,
        label: l10n.payrollTbTileLoans,
        cents: loans.fold(0, (sum, loan) => sum + loan.remainingInCents),
        currency: currency,
        detail: loans.isEmpty
            ? l10n.payrollTbTileLoansNone
            : l10n.payrollTbRepaying(
                {for (final loan in loans) loan.staffMemberId}.length,
              ),
        action: l10n.payrollDashManage,
        onTap: onAdvances,
      ),
      _Tile(
        icon: Icons.event_busy_outlined,
        tone: AppColors.bleuArdoise,
        soft: AppColors.finFeesIconBlueSoft,
        label: l10n.payrollTbTileAbsence,
        cents: absence,
        currency: currency,
        detail: absence > 0
            ? l10n.payrollTbTileAbsenceHint
            : PayrollDashboardReading.awaitsAttendance(dashboard)
            ? l10n.payrollTbTileAbsenceWaiting
            : l10n.payrollTbTileAbsenceNone,
        action: l10n.payrollTbRecap,
        onTap: onRecap,
      ),
    ];
    final over = [
      for (final agent in dashboard.overDeducted)
        if (agent.currency == currency) agent,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final fit = (box.maxWidth / AppDimensions.payrollTbTileMin)
                .floor()
                .clamp(1, tiles.length);
            return Column(
              spacing: AppSpacing.md,
              children: [
                for (var i = 0; i < tiles.length; i += fit)
                  EqualHeightRow(
                    flexes: List.filled(fit, 1),
                    gap: AppSpacing.md,
                    children: [
                      for (var j = i; j < i + fit; j++)
                        j < tiles.length ? tiles[j] : const SizedBox.shrink(),
                    ],
                  ),
              ],
            );
          },
        ),
        if (over.isNotEmpty)
          PayrollTone.alert.notice(
            l10n.payrollTbOverDeducted(
              over.length,
              [
                for (final agent in over)
                  '${agent.fullName} '
                      '(${PayrollLabels.money(agent.excessInCents, currency)})',
              ].join(', '),
            ),
            icon: Icons.warning_amber_rounded,
          ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final Color tone;
  final Color soft;
  final String label;
  final int cents;
  final String currency;
  final String detail;
  final String action;
  final VoidCallback? onTap;

  const _Tile({
    required this.icon,
    required this.tone,
    required this.soft,
    required this.label,
    required this.cents,
    required this.currency,
    required this.detail,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final idle = cents == 0;
    final money = PayrollLabels.money(cents, currency);
    final wide =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.payrollTbTileAction;
    final card = PayrollEdgeCard(
      edge: idle ? AppColors.border : tone,
      fill: AppColors.surfaceRaised,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: AppDimensions.payrollTbTileIcon,
            height: AppDimensions.payrollTbTileIcon,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: AppRadius.brMd,
            ),
            child: Icon(icon, size: AppSpacing.xl, color: tone),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: EtCountUp(
                    value: cents,
                    duration: AppMotion.dashFigure,
                    format: (value) =>
                        PayrollLabels.money(value.toInt(), currency),
                    style: AppTypography.titleLarge.copyWith(
                      color: idle
                          ? AppColors.textMutedAa
                          : AppColors.financeInk,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                Text(
                  detail,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: AppSpacing.sm),
            if (wide) ...[
              Text(
                action,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.bleuProfond,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            const Icon(
              Icons.arrow_forward_rounded,
              size: AppDimensions.detailMiniIconSize,
              color: AppColors.bleuProfond,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return MergeSemantics(child: card);
    return EtHoverLift(
      borderRadius: AppRadius.brLg,
      builder: (context, _) => EtPressable(
        onTap: onTap,
        borderRadius: AppRadius.brLg,
        semanticLabel: '$label, $money, $detail. $action',
        child: ExcludeSemantics(child: card),
      ),
    );
  }
}

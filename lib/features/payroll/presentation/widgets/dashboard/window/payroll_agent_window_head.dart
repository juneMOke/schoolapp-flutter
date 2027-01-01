import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_head.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_tile.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_square.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_agents_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_cells.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dashboard_equation.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La tête du bulletin : le mois, le rang dans la liste, l'identité, puis
/// « Prévu − Retenues = Net · À verser ».
class PayrollAgentWindowHead extends StatelessWidget {
  final PayrollDashboard dashboard;
  final String currency;
  final PayrollDashboardRow row;
  final int index;
  final int count;
  final bool compact;
  final bool forward;
  final ValueChanged<int> onStep;

  const PayrollAgentWindowHead({
    super.key,
    required this.dashboard,
    required this.currency,
    required this.row,
    required this.index,
    required this.count,
    required this.compact,
    required this.forward,
    required this.onStep,
  });

  @override
  Widget build(BuildContext context) => KubaHead(
    filet: true,
    padding: EdgeInsets.all(
      compact ? AppSpacing.gridGap : AppDimensions.finCollectHeadSide,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        _bar(context),
        EtStepSwitcher(
          stepKey: row.staffMemberId,
          forward: forward,
          child: _identity(context),
        ),
        _figures(context),
      ],
    ),
  );

  Widget _bar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final month = PayrollLabels.month(context, dashboard.month);
    return Row(
      children: [
        Expanded(
          child: Text(
            dashboard.provisional
                ? l10n.payrollTbPayslipProvisional(month)
                : l10n.payrollTbPayslip(month),
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.orDoux,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (count > 1) ...[
          Text(
            l10n.hrPresFilePosition(index + 1, count),
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.kubaBannerOnMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          AgentWindowSquare(
            icon: Icons.chevron_left,
            tooltip: l10n.hrPresFilePrevious,
            onPressed: index > 0 ? () => onStep(-1) : null,
          ),
          AgentWindowSquare(
            icon: Icons.chevron_right,
            tooltip: l10n.hrPresFileNext,
            onPressed: index < count - 1 ? () => onStep(1) : null,
          ),
        ],
        AgentWindowSquare(
          icon: Icons.close,
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _identity(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = PayrollDashboardLabels.name(row.fullName);
    final status = PayrollDashboardLabels.status(l10n, row);
    final kind = context
        .watch<PayrollDashboardAgentsCubit>()
        .state
        .monthOf(row.staffMemberId, dashboard.month)
        ?.line
        .contractKind;
    final serif = AppTypography.serifTitle.copyWith(
      color: AppColors.kubaBannerOn,
      fontSize: AppDimensions.finCollectName,
    );
    return Row(
      children: [
        PayrollDashName.avatar(
          row.staffMemberId,
          row.fullName,
          AppDimensions.payrollTbAvatar,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text.rich(
                  TextSpan(
                    text: name.family,
                    style: serif.copyWith(fontWeight: FontWeight.w700),
                    children: [
                      TextSpan(
                        text: ' ${name.given}',
                        style: serif.copyWith(fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (row.jobTitle case final job? when job.isNotEmpty)
                    Text(
                      job,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.kubaBannerOnMuted,
                      ),
                    ),
                  if (kind != null)
                    PayrollDashPill(
                      label: StaffLabels.contract(l10n, kind),
                      icon: Icons.verified_user_outlined,
                      ink: AppColors.bleuArdoise,
                      soft: AppColors.finFeesDateSoft,
                    ),
                  PayrollDashPill(
                    label: status.label,
                    icon: status.icon,
                    ink: status.ink,
                    soft: status.soft,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _figures(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final arrears = row.arrearsInCents;
    Widget tile(
      String label,
      int cents, {
      bool minus = false,
      bool strong = false,
      Color? color,
      String? hint,
    }) => RecapTile(
      label: label,
      hint: hint,
      strong: strong,
      narrow: true,
      child: PayrollBannerFigure(
        cents: cents,
        currency: currency,
        minus: minus,
        color: color,
        size: strong
            ? AppDimensions.hrPresRecapFigure
            : AppDimensions.hrPresRecapFigurePhone,
      ),
    );
    final planned = tile(l10n.payrollTbPlannedGross, row.plannedInCents);
    final deducted = tile(
      l10n.payrollDashColDeductions,
      row.deductionsInCents,
      minus: true,
    );
    final net = tile(
      arrears > 0 ? l10n.payrollTbNetPlusArrears : l10n.payrollDashColNet,
      row.netInCents + arrears,
      strong: true,
    );
    final left = tile(
      dashboard.isValidated
          ? l10n.payrollTbLeftToReceive
          : l10n.payrollDashStatusToDisburse,
      row.remainingInCents,
      color: dashboard.isValidated && row.remainingInCents > 0
          ? AppColors.resultsBannerDanger
          : AppColors.payrollAgentBannerGood,
    );
    Widget line(List<Widget> children) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    if (compact) {
      return Column(
        spacing: AppSpacing.sm,
        children: [
          line([
            Expanded(child: planned),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: deducted),
          ]),
          line([
            Expanded(child: net),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: left),
          ]),
        ],
      );
    }
    return line([
      Expanded(child: planned),
      const _Sign('−'),
      Expanded(child: deducted),
      const _Sign('='),
      Expanded(child: net),
      const _Sign('·'),
      Expanded(child: left),
    ]);
  }
}

class _Sign extends StatelessWidget {
  final String sign;

  const _Sign(this.sign);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: AppSpacing.xl,
    child: Center(
      child: ExcludeSemantics(
        child: Text(
          sign,
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.orDoux,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}

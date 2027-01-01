import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_segments.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_month_picker.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/on_dark_ink_well.dart';
import 'package:school_app_flutter/core/widgets/touch_target.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_banner.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_day_parts.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_months.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dashboard_equation.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_phase_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau : la question, « Ouvrir la paie », le mois et son état, puis
/// « Coût prévu − Retenues = À payer ». Il reste en place sous un squelette,
/// un vide ou une erreur : c'est souvent le mois qui fait sortir du vide.
class PayrollDashboardBanner extends StatelessWidget {
  final PayrollDashboardState state;
  final double width;
  final VoidCallback onOpenPayroll;

  /// Le calcul du mois se montre-t-il ? Faux sur un vide.
  final bool figures;

  const PayrollDashboardBanner({
    super.key,
    required this.state,
    required this.width,
    required this.onOpenPayroll,
    required this.figures,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final section = state.section;
    return HrPresenceBanner(
      eyebrow: l10n.payrollTbEyebrow,
      title: l10n.subMenuDashboard,
      intro: l10n.payrollTbIntro,
      width: width,
      ledger: true,
      actions: [
        KubaBannerAction(
          label: l10n.payrollDashOpenPayroll,
          icon: Icons.receipt_long_outlined,
          fill: AppColors.bleuArdoise,
          onPressed: onOpenPayroll,
        ),
      ],
      children: [
        _MonthLine(state: state),
        if (figures && section != null)
          PayrollDashboardEquation(section: section),
      ],
    );
  }
}

/// « ‹ Septembre 2026 › · Brouillon · 14 agents · dollars ».
class _MonthLine extends StatelessWidget {
  final PayrollDashboardState state;

  const _MonthLine({required this.state});

  Future<void> _pick(BuildContext context) async {
    final cubit = context.read<PayrollDashboardCubit>();
    final picked = await pickPresenceMonth(
      context,
      month: state.month,
      firstMonth: PayrollDashboardMonths.firstPickable(state),
      lastMonth: state.currentMonth,
    );
    if (picked != null && !cubit.isClosed) unawaited(cubit.showMonth(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PayrollDashboardCubit>();
    final dashboard = state.dashboard;
    final phase = dashboard == null
        ? null
        : PayrollDashboardMonths.phaseOfShown(dashboard);
    final section = state.section;
    final currencies = [
      for (final c in dashboard?.currencies ?? const []) c.currency as String,
    ];
    final count = section == null ? null : state.headcounts[section.currency];
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RegisterBannerButton(
              icon: Icons.chevron_left,
              tooltip: l10n.presenceMarkPreviousMonth,
              onPressed: state.canStepBack
                  ? () => unawaited(cubit.stepMonth(-1))
                  : null,
            ),
            Flexible(child: _month(context, l10n)),
            RegisterBannerButton(
              icon: Icons.chevron_right,
              tooltip: l10n.presenceMarkNextMonth,
              onPressed: state.canStepForward
                  ? () => unawaited(cubit.stepMonth(1))
                  : null,
            ),
          ],
        ),
        if (phase != null) PayrollPhaseBadge(phase: phase),
        if (section != null)
          Text(
            [
              if (count != null) l10n.payrollTbAgents(count),
              if (currencies.length == 1) _currencyName(l10n, section.currency),
            ].join(' · '),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        if (currencies.length > 1)
          SegmentedTabFilter<String>(
            semanticsLabel: l10n.payrollTbCurrencyA11y,
            style: kubaBannerSegments,
            selected: section!.currency,
            onSelected: cubit.selectCurrency,
            options: [
              for (final code in currencies)
                SegmentedTabOption(
                  value: code,
                  label: _currencyName(l10n, code),
                ),
            ],
          ),
      ],
    );
  }

  Widget _month(BuildContext context, AppLocalizations l10n) => ConstrainedBox(
    constraints: const BoxConstraints(minWidth: AppDimensions.hrPresRecapMonth),
    child: Semantics(
      button: true,
      child: Tooltip(
        message: l10n.presenceMarkPickMonth,
        child: OnDarkInkWell(
          onTap: () => unawaited(_pick(context)),
          borderRadius: AppRadius.brSm,
          child: TouchTarget(
            child: Text(
              PayrollDashboardLabels.monthTitle(context, state.month),
              textAlign: TextAlign.center,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.kubaBannerOn,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  static String _currencyName(AppLocalizations l10n, String currency) =>
      switch (MoneyFormat.symbolOf(currency)) {
        r'$' => l10n.payrollTbDollars,
        'FC' => l10n.payrollTbFrancs,
        final symbol => symbol,
      };
}

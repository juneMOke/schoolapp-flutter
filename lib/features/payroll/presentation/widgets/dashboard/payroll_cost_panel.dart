import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_split_bar.dart';
import 'package:school_app_flutter/core/components/grid/equal_height_row.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/common/expense_overview_panel.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_dashboard_reading.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_chart_tones.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Où va le coût prévu » : une barre, et une case par part non nulle.
class PayrollCostPanel extends StatelessWidget {
  final PayrollDashboardCurrency section;

  const PayrollCostPanel({super.key, required this.section});

  static Color toneOf(PayrollCostPart part) => switch (part) {
    PayrollCostPart.net => PayrollChartTones.net,
    PayrollCostPart.absence => PayrollChartTones.absence,
    PayrollCostPart.advances => AppColors.gestureWarn,
    PayrollCostPart.legal => PayrollChartTones.legalPart,
    PayrollCostPart.childcare => PayrollChartTones.childcarePart,
    PayrollCostPart.custom => PayrollChartTones.custom,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String money(int cents) => PayrollLabels.money(cents, section.currency);
    final shares = PayrollDashboardReading.costShares(section.forecast);
    final priority = section.priorityArrearsInCents;
    final cards = [
      for (final share in shares)
        _PartCard(
          share: share,
          currency: section.currency,
          row: PayrollWindow.isNarrow(context),
        ),
    ];
    return ExpenseOverviewPanel(
      icon: Icons.account_balance_wallet_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finFeesIconBlueSoft,
      title: l10n.payrollTbCostTitle,
      subtitle: l10n.payrollTbCostHint(money(section.forecast.grossInCents)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          EteeloSplitBar(
            showLegend: false,
            semanticsLabel: [
              l10n.payrollTbCostTitle,
              for (final share in shares)
                '${PayrollDashboardLabels.part(l10n, share.part)} '
                    '${money(share.cents)}',
            ].join(', '),
            segments: [
              for (final share in shares)
                EteeloSplitBarSegment(
                  label: PayrollDashboardLabels.part(l10n, share.part),
                  valueLabel: money(share.cents),
                  value: share.cents,
                  color: toneOf(share.part),
                ),
            ],
          ),
          if (PayrollWindow.isNarrow(context))
            ...cards
          else
            LayoutBuilder(
              builder: (context, box) {
                final fit = (box.maxWidth / AppDimensions.payrollTbPartMin)
                    .floor()
                    .clamp(1, cards.length.clamp(1, 6));
                return Column(
                  spacing: AppSpacing.md,
                  children: [
                    for (var i = 0; i < cards.length; i += fit)
                      EqualHeightRow(
                        flexes: List.filled(fit, 1),
                        gap: AppSpacing.md,
                        children: [
                          for (var j = i; j < i + fit; j++)
                            j < cards.length
                                ? cards[j]
                                : const SizedBox.shrink(),
                        ],
                      ),
                  ],
                );
              },
            ),
          if (priority > 0)
            PayrollTone.submitted.notice(
              l10n.payrollTbCarried(
                money(priority),
                money(section.forecast.netInCents + priority),
              ),
            ),
        ],
      ),
    );
  }
}

/// Une part du brut : liseré de sa couleur, montant, pourcentage. En ligne au
/// téléphone.
class _PartCard extends StatelessWidget {
  final PayrollCostShare share;
  final String currency;
  final bool row;

  const _PartCard({
    required this.share,
    required this.currency,
    required this.row,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final net = share.part == PayrollCostPart.net;
    final tone = PayrollCostPanel.toneOf(share.part);
    final name = PayrollDashboardLabels.part(l10n, share.part);
    final label = Text(
      net ? name : '− $name',
      style: AppTypography.labelMedium.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
    final amount = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: EtCountUp(
        value: share.cents,
        duration: AppMotion.dashFigure,
        format: (value) => PayrollLabels.money(value.toInt(), currency),
        style: AppTypography.titleMedium.copyWith(
          color: net ? AppColors.gestureOk : AppColors.financeInk,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
    final percent = Text(
      l10n.payrollTbOfPlanned(share.percent),
      style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
    );
    return MergeSemantics(
      child: PayrollEdgeCard(
        edge: tone,
        fill: net ? AppColors.gestureOkSoft : AppColors.finFeesDateSoft,
        child: row
            ? Row(
                spacing: AppSpacing.sm,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [label, percent],
                    ),
                  ),
                  amount,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs / 2,
                children: [label, amount, percent],
              ),
      ),
    );
  }
}

/// Une carte à liseré gauche. La bande se peint dans le contenu rogné : un
/// bord de couleurs différentes ne se combine pas avec un rayon.
class PayrollEdgeCard extends StatelessWidget {
  final Color edge;
  final Color fill;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const PayrollEdgeCard({
    super.key,
    required this.edge,
    required this.fill,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
  });

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brLg),
    foregroundDecoration: BoxDecoration(
      borderRadius: AppRadius.brLg,
      border: Border.all(color: AppColors.border),
    ),
    child: Stack(
      children: [
        Padding(padding: padding, child: child),
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: AppDimensions.hrPresRecapEdge,
          child: ColoredBox(color: edge),
        ),
      ],
    ),
  );
}

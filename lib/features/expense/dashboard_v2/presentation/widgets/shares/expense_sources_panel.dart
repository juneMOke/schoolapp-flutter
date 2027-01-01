import 'package:school_app_flutter/features/expense/presentation/helpers/expense_labels.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_labels.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/common/expense_overview_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// D'où l'argent est sorti : trois cartes, toujours présentes.
class ExpenseSourcesPanel extends StatelessWidget {
  final ExpenseOverview overview;
  final void Function(ExpenseFundingSource source, String label) onSource;

  const ExpenseSourcesPanel({
    super.key,
    required this.overview,
    required this.onSource,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ExpenseOverviewPanel(
      icon: Icons.account_balance_wallet_outlined,
      tone: AppColors.feeStatusPaid,
      toneSoft: AppColors.finDashPaidFill,
      title: l10n.depTdbSources,
      subtitle: l10n.depTdbSourcesHint,
      child: LayoutBuilder(
        builder: (context, box) {
          final cards = [
            for (final source in ExpenseFundingSource.values)
              _card(l10n, source),
          ];
          if (box.maxWidth < AppBreakpoints.phoneNarrowMax) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, card) in cards.indexed) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  card,
                ],
              ],
            );
          }
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, card) in cards.indexed) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.sm + 2),
                  Expanded(child: card),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _card(AppLocalizations l10n, ExpenseFundingSource source) {
    final (icon, ink, wash) = switch (source) {
      ExpenseFundingSource.cash => (
        Icons.payments_outlined,
        AppColors.terreCuite,
        AppColors.finDashPointRedSoft,
      ),
      ExpenseFundingSource.bank => (
        Icons.account_balance_outlined,
        AppColors.feeStatusPaid,
        AppColors.finDashPaidFill,
      ),
      ExpenseFundingSource.mobileMoney => (
        Icons.smartphone_rounded,
        AppColors.feeStatusPartialInk,
        AppColors.finDashPointOcreSoft,
      ),
    };
    final label = expenseFundingLabel(l10n, source);
    final tallies = {
      for (final c in overview.currencies)
        if (c.source(source) case final s?) c.currency: s.tally,
    };
    final count = tallies.values.fold(0, (sum, t) => sum + t.count);
    return EtPressable(
      onTap: count == 0 ? null : () => onSource(source, label),
      borderRadius: AppRadius.brMd,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [wash, AppColors.surfaceRaised],
            stops: const [0, 0.5],
          ),
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.depTdbCardPad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: AppDimensions.depTdbSourceIcon,
                    height: AppDimensions.depTdbSourceIcon,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceRaised,
                      borderRadius: AppRadius.brSm,
                    ),
                    child: Icon(
                      icon,
                      size: AppDimensions.depRowActionIcon,
                      color: ink,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.depTdbTitle.copyWith(
                        fontSize: 13,
                        color: AppColors.financeInk,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final (i, figure) in ExpenseOverviewLabels.figures(
                tallies,
              ).indexed)
                EtCountUp(
                  value: figure.value,
                  format: (v) => figure.format(v.round()),
                  style: AppTypography.depTdbFigure.copyWith(
                    fontSize: i == 0 ? 17 : 14.5,
                    color: AppColors.financeInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                [
                  l10n.depTdbTileOutDetail(count),
                  if (source == ExpenseFundingSource.mobileMoney)
                    l10n.depTdbSourceDistinct,
                ].join(' · '),
                style: AppTypography.depMicro.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

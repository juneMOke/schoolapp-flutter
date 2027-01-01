import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Frais réglés (R7, FRA-03) : pour chaque devise de frais, « Encaissé en … »
/// − « parti régler des frais en … » + « réglés avec des … » = « Frais en …
/// réglés ». Le serveur compte ; une ligne à 0 est masquée.
class FinDashSettledPanel extends StatelessWidget {
  final List<FinFeesSettled> settled;
  final bool sideBySide;

  const FinDashSettledPanel({
    super.key,
    required this.settled,
    required this.sideBySide,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cards = [
      for (final s in DashLabels.byCurrency(settled, (s) => s.currency))
        _Card(settled: s),
    ];
    return ResultsPanel(
      icon: Icons.sync_alt_rounded,
      tone: AppColors.finDashPartialInk,
      toneSoft: AppColors.finDashPartialFill,
      title: l10n.finDashSettledTitle,
      subtitle: l10n.finDashSettledSubtitle,
      child: sideBySide && cards.length > 1
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, c) in cards.indexed) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.md),
                    Expanded(child: c),
                  ],
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, c) in cards.indexed) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.md),
                  c,
                ],
              ],
            ),
    );
  }
}

class _Card extends StatelessWidget {
  final FinFeesSettled settled;

  const _Card({required this.settled});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = settled;
    final c = s.currency;
    final word = FinDashLabels.currencyWord(c, l10n);
    final other = FinDashLabels.currencyWord(c == 'USD' ? 'CDF' : 'USD', l10n);
    final ink = FinDashLook.ink(c);
    String money(int cents, String sign) =>
        '$sign${MoneyFormat.compact(Money(cents, c))}';
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    final figure = AppTypography.finance.copyWith(
      color: AppColors.financeInk,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget line(String label, String value, {bool total = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: total
                  ? AppTypography.finance.copyWith(
                      color: AppColors.financeInk,
                      fontWeight: FontWeight.w700,
                    )
                  : muted,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Un montant n'est jamais coupé : il se réduit plutôt, au besoin.
          Flexible(
            fit: FlexFit.tight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                value,
                style: total
                    ? AppTypography.titleMedium.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )
                    : figure,
              ),
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: FinDashLook.wash(c),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: FinDashLook.washBorder(c)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.finDashSettledFixedIn(word),
            style: AppTypography.finance.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          line(
            l10n.finDashSettledCollected(word),
            money(s.collectedInCents, ''),
          ),
          if (s.leftForOtherInCents != 0)
            line(
              l10n.finDashSettledLeft(other),
              money(s.leftForOtherInCents.abs(), '− '),
            ),
          if (s.settledWithOtherInCents != 0)
            line(
              l10n.finDashSettledWith(other),
              money(s.settledWithOtherInCents.abs(), '+ '),
            ),
          const Divider(color: AppColors.border, height: AppSpacing.sm),
          line(
            l10n.finDashSettledTotal(word),
            money(s.settledInCents, '= '),
            total: true,
          ),
        ],
      ),
    );
  }
}

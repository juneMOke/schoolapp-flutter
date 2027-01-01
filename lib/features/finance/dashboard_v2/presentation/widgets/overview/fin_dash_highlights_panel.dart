import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_split_bar.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Repères (R8) : meilleur jour par devise (I4 : il ouvre le journal de ce
/// jour), reçu moyen, part des dollars et des francs, espèces / mobile money.
class FinDashHighlightsPanel extends StatelessWidget {
  final FinHighlights highlights;
  final void Function(String currency, DateTime day) onBestDay;

  const FinDashHighlightsPanel({
    super.key,
    required this.highlights,
    required this.onBestDay,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final h = highlights;
    final usd = h.usdSharePercent;
    final cash = h.cashSharePercent;
    final caption = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return ResultsPanel(
      icon: Icons.auto_awesome_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finDashUsdWash,
      title: l10n.finDashHighlightsTitle,
      subtitle: l10n.finDashHighlightsSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final b in DashLabels.byCurrency(
            h.bestDays,
            (b) => b.amount.currency,
          ))
            _Line(
              icon: Icons.calendar_today_outlined,
              tone: FinDashLook.ink(b.amount.currency),
              soft: FinDashLook.wash(b.amount.currency),
              label: l10n.finDashBestDay(
                FinDashLabels.currencyWord(b.amount.currency, l10n),
              ),
              strong: FinDashLabels.weekdayLong(b.date, l10n),
              value: MoneyFormat.compact(b.amount),
              onTap: () => onBestDay(b.amount.currency, b.date),
            ),
          if (h.averageReceipt.isNotEmpty)
            _Line(
              icon: Icons.receipt_outlined,
              tone: AppColors.finDashPartialInk,
              soft: AppColors.finDashPartialFill,
              label: l10n.finDashAverageReceipt,
              strong: [
                for (final m in DashLabels.byCurrency(
                  h.averageReceipt,
                  (m) => m.currency,
                ))
                  FinDashLabels.rounded(m),
              ].join(' · '),
            ),
          if (usd != null) ...[
            const SizedBox(height: AppSpacing.md),
            _Split(
              from: l10n.finDashUsdShare,
              to: l10n.finDashCdfShare,
              percent: usd,
              fromColor: AppColors.finDashUsd,
              toColor: AppColors.finDashCdf,
              toValue: l10n.finDashPercent('${100 - usd}'),
            ),
            Text(l10n.finDashShareNote, style: caption),
          ],
          if (cash != null) ...[
            const SizedBox(height: AppSpacing.md),
            _Split(
              from: l10n.finDashCash,
              to: l10n.finDashMobileMoney,
              percent: cash,
              fromColor: AppColors.finDashCdf,
              toColor: AppColors.finDashMm,
              toValue:
                  '${l10n.finDashPercent('${100 - cash}')} · '
                  '${l10n.finDashPayments(h.mobileMoneyCount, formatCount(h.mobileMoneyCount))}',
            ),
          ],
        ],
      ),
    );
  }
}

/// Une part face à l'autre (maquette) : les deux noms au-dessus de la barre, les
/// deux pourcentages dessous.
class _Split extends StatelessWidget {
  final String from;
  final String to;
  final int percent;
  final Color fromColor;
  final Color toColor;
  final String toValue;

  const _Split({
    required this.from,
    required this.to,
    required this.percent,
    required this.fromColor,
    required this.toColor,
    required this.toValue,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    final figure = AppTypography.bodySmall.copyWith(
      color: AppColors.financeInk,
      fontWeight: FontWeight.w700,
    );
    final fromValue = l10n.finDashPercent('$percent');
    Widget pair(String a, String b, TextStyle style) => ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(a, style: style)),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(b, style: style, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pair(from, to, name),
        const SizedBox(height: AppSpacing.xs),
        EteeloSplitBar(
          semanticsLabel: '$from $fromValue, $to $toValue',
          height: AppDimensions.finDashSplitBarHeight,
          showLegend: false,
          segments: [
            EteeloSplitBarSegment(
              label: from,
              valueLabel: fromValue,
              value: percent,
              color: fromColor,
            ),
            EteeloSplitBarSegment(
              label: to,
              valueLabel: toValue,
              value: 100 - percent,
              color: toColor,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        pair(fromValue, toValue, figure),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  final IconData icon;
  final Color tone;
  final Color soft;
  final String label;
  final String strong;
  final String? value;
  final VoidCallback? onTap;

  const _Line({
    required this.icon,
    required this.tone,
    required this.soft,
    required this.label,
    required this.strong,
    this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final line = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.tight),
      child: Row(
        children: [
          Container(
            width: AppDimensions.minTouchTarget - AppSpacing.md,
            height: AppDimensions.minTouchTarget - AppSpacing.md,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: AppRadius.brSm,
            ),
            child: Icon(
              icon,
              size: AppDimensions.detailMiniIconSize,
              color: tone,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  strong,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.financeInk,
                  ),
                ),
              ],
            ),
          ),
          if (value case final v?)
            Text(
              v,
              style: AppTypography.titleSmall.copyWith(
                color: tone,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
    if (onTap == null) return line;
    return InkWell(onTap: onTap, borderRadius: AppRadius.brSm, child: line);
  }
}

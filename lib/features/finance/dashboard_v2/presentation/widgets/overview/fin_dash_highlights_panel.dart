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
              label: l10n.finDashAverageReceipt,
              strong: [
                for (final m in DashLabels.byCurrency(
                  h.averageReceipt,
                  (m) => m.currency,
                ))
                  MoneyFormat.compact(m),
              ].join(' · '),
            ),
          if (usd != null) ...[
            const SizedBox(height: AppSpacing.md),
            EteeloSplitBar(
              semanticsLabel:
                  '${l10n.finDashUsdShare} ${l10n.finDashPercent('$usd')}, '
                  '${l10n.finDashCdfShare} ${l10n.finDashPercent('${100 - usd}')}',
              segments: [
                EteeloSplitBarSegment(
                  label: l10n.finDashUsdShare,
                  valueLabel: l10n.finDashPercent('$usd'),
                  value: usd,
                  color: AppColors.finDashUsd,
                ),
                EteeloSplitBarSegment(
                  label: l10n.finDashCdfShare,
                  valueLabel: l10n.finDashPercent('${100 - usd}'),
                  value: 100 - usd,
                  color: AppColors.finDashCdf,
                ),
              ],
            ),
            Text(l10n.finDashShareNote, style: caption),
          ],
          if (cash != null) ...[
            const SizedBox(height: AppSpacing.md),
            EteeloSplitBar(
              semanticsLabel:
                  '${l10n.finDashCash} ${l10n.finDashPercent('$cash')}, '
                  '${l10n.finDashMobileMoney} ${l10n.finDashPercent('${100 - cash}')}',
              segments: [
                EteeloSplitBarSegment(
                  label: l10n.finDashCash,
                  valueLabel: l10n.finDashPercent('$cash'),
                  value: cash,
                  color: AppColors.finDashCdf,
                ),
                // Le compte va au libellé, qui s'abrège ; le pourcentage, lui,
                // n'est jamais coupé (EteeloSplitBar).
                EteeloSplitBarSegment(
                  label: l10n.finDashMobileMoneyCount(
                    h.mobileMoneyCount,
                    formatCount(h.mobileMoneyCount),
                  ),
                  valueLabel: l10n.finDashPercent('${100 - cash}'),
                  value: 100 - cash,
                  color: AppColors.finDashMm,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final IconData icon;
  final Color tone;
  final String label;
  final String strong;
  final String? value;
  final VoidCallback? onTap;

  const _Line({
    required this.icon,
    required this.tone,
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
            decoration: const BoxDecoration(
              color: AppColors.surfaceAlt,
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

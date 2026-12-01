import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_bar_rows.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/currency_tones.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_labels.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/till_fee_code_palette.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/finance_stats_empty_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Par rubrique » en dollars **et** en francs, côte à côte : ce qui est
/// entré dans chaque devise, réparti entre les frais réglés, **en devise
/// reçue**. Les deux cartes ne s'additionnent pas ; chacune retombe au centime
/// sur la tuile de sa devise. Empilées quand la largeur ne tient pas les deux.
class FeesFeeCodeCards extends StatelessWidget {
  final List<FeesCurrencyBlock> blocks;

  const FeesFeeCodeCards({super.key, required this.blocks});

  @override
  Widget build(BuildContext context) {
    final ordered = FeesLabels.inCurrencyOrder(blocks, (b) => b.currency);
    return LayoutBuilder(
      builder: (context, constraints) {
        const gutter = AppDimensions.spacingL;
        final sideBySide =
            ordered.length > 1 &&
            constraints.maxWidth >= AppBreakpoints.sideBySideMin;
        final width = sideBySide
            ? (constraints.maxWidth - gutter * (ordered.length - 1)) /
                  ordered.length
            : constraints.maxWidth;
        return Wrap(
          spacing: gutter,
          runSpacing: gutter,
          children: [
            for (final block in ordered)
              SizedBox(
                width: width,
                child: _FeeCodeCard(block: block),
              ),
          ],
        );
      },
    );
  }
}

class _FeeCodeCard extends StatelessWidget {
  final FeesCurrencyBlock block;

  const _FeeCodeCard({required this.block});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currency = block.currency;
    final name = FeesLabels.currencyName(currency, l10n);
    final lines = block.byFeeCode;

    return EteeloStatsCard(
      title: l10n.feesByFeeCodeTitle(name),
      subtitle: l10n.feesByFeeCodeSubtitle(name),
      icon: Icons.layers_outlined,
      tone: CurrencyTones.accent(currency),
      child: lines.isEmpty
          ? FinanceStatsEmptyState(
              message: l10n.feesByFeeCodeEmpty(name),
              hint: l10n.feesDailyEmptyHint,
              semanticLabel: l10n.feesByFeeCodeEmpty(name),
            )
          : Semantics(
              container: true,
              label: l10n.feesByFeeCodeA11y(name),
              child: EteeloBarRows(
                scale: EteeloBarRowsScale.byMax,
                minimumFraction: AppDimensions.feesFeeCodeMinBarFraction,
                rows: [
                  for (final line in lines)
                    EteeloBarRow(
                      label: line.label ?? l10n.feesUnallocated,
                      caption: l10n.feesShareOfTotal(line.sharePercent),
                      value: line.amount,
                      valueLabel: FeesLabels.money(line.amount, currency),
                      color: line.isUnallocated
                          ? AppColors.textMutedAa
                          : tillFeeCodeAccent(line.code!),
                      semanticsLabel: l10n.feesByFeeCodeRowA11y(
                        line.label ?? l10n.feesUnallocated,
                        FeesLabels.money(line.amount, currency),
                        line.sharePercent,
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

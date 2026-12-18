import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_share_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc D (R6) : ce qui est entré dans une caisse, réparti entre les frais
/// réglés. Toucher une rubrique ouvre le journal filtré (I5).
class FinDashFeeItemsPanel extends StatelessWidget {
  final String currency;
  final List<FinFeeItemShare> items;
  final ValueChanged<FinFeeItemShare> onItem;

  const FinDashFeeItemsPanel({
    super.key,
    required this.currency,
    required this.items,
    required this.onItem,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final word = FinDashLabels.currencyWord(currency, l10n);
    // Par montant décroissant, la part non ventilée toujours en dernier
    // (avenant C6) : c'est un reste, pas une rubrique.
    final sorted = [...items]
      ..sort((a, b) {
        if (a.isUnallocated != b.isUnallocated) {
          return a.isUnallocated ? 1 : -1;
        }
        return b.amount.amountInCents.compareTo(a.amount.amountInCents);
      });
    return ResultsPanel(
      icon: Icons.layers_outlined,
      tone: FinDashLook.ink(currency),
      toneSoft: FinDashLook.wash(currency),
      title: l10n.finDashByFeeItemTitle(word),
      subtitle: l10n.finDashByFeeItemSubtitle(word),
      child: sorted.isEmpty
          ? Text(
              l10n.finDashFeeItemEmpty,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, item) in sorted.indexed)
                  FinDashShareRow(
                    label: item.isUnallocated
                        ? l10n.finDashFeeItemUnallocated
                        : item.name ??
                              item.feeCode ??
                              l10n.finDashFeeItemUnnamed,
                    value: MoneyFormat.compact(item.amount),
                    caption: l10n.finDashFeeItemCaption(
                      formatCount(item.sharePercent),
                      formatCount(item.receiptCount),
                      formatCount(item.studentCount),
                    ),
                    fraction: item.sharePercent / 100,
                    color: FinDashLook.feeItem(i),
                    onTap: item.isUnallocated ? null : () => onItem(item),
                  ),
              ],
            ),
    );
  }
}

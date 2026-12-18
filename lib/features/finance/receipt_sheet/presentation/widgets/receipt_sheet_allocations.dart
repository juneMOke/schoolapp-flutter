import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Répartition par frais » d'**une** devise de frais réglée (avenant A7) :
/// la devise est dite dans le titre quand la fiche en a plusieurs, ou quand
/// elle diffère de celle reçue.
class ReceiptSheetAllocations extends StatelessWidget {
  final String currency;
  final List<ReceiptAllocation> allocations;
  final bool struck;
  final bool showCurrency;

  const ReceiptSheetAllocations({
    super.key,
    required this.currency,
    required this.allocations,
    this.struck = false,
    this.showCurrency = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ReceiptSheetCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            color: AppColors.finDashPartialFill,
            child: Row(
              children: [
                const Icon(
                  Icons.layers_outlined,
                  size: AppDimensions.detailMiniIconSize,
                  color: AppColors.finDashPartialInk,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    showCurrency
                        ? l10n.finDashAllocationsIn(
                            FinDashLabels.currencyWord(currency, l10n),
                          )
                        : l10n.finDashAllocations,
                    style: AppTypography.titleSmall,
                  ),
                ),
              ],
            ),
          ),
          for (final a in allocations)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: AppDimensions.finDashDot,
                    height: AppDimensions.finDashDot,
                    color: a.settled == false
                        ? AppColors.finDashPartialInk
                        : AppColors.finDashPaidInk,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.label, style: AppTypography.titleSmall),
                        if (_status(a, l10n) case final s?)
                          Text(
                            s,
                            style: AppTypography.labelSmall.copyWith(
                              color: a.settled == true
                                  ? AppColors.finDashPaidInk
                                  : AppColors.finDashPartialInk,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    MoneyFormat.compact(a.amount),
                    style: AppTypography.titleSmall.copyWith(
                      color: struck
                          ? AppColors.finDashCancel
                          : FinDashLook.ink(a.amount.currency),
                      decoration: struck ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static String? _status(ReceiptAllocation a, AppLocalizations l10n) {
    if (a.settled == true) return l10n.finDashSettled;
    if (a.settled == false) {
      final Money? total = a.total;
      return total == null
          ? l10n.finDashPartial
          : l10n.finDashPartialOn(MoneyFormat.compact(total));
    }
    return null;
  }
}

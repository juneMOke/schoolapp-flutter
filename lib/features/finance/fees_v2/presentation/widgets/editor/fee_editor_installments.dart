import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_draft.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_installment_row.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_section.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Échéances · n tranches » : « Répartir à parts égales » (R4, inactif
/// sans total), une ligne par échéance, « Ajouter une échéance » et
/// l'indicateur « Il reste » / « Dépassement » / « Échéances = total ».
class FeeEditorInstallments extends StatelessWidget {
  final FeeEditorState state;
  final TextEditingController Function(int uid) amountOf;
  final DateTime? yearStart;
  final DateTime? yearEnd;
  final VoidCallback onSplit;
  final VoidCallback onAdd;
  final void Function(int uid, DateTime day) onDay;
  final ValueChanged<int> onRemove;

  const FeeEditorInstallments({
    super.key,
    required this.state,
    required this.amountOf,
    required this.yearStart,
    required this.yearEnd,
    required this.onSplit,
    required this.onAdd,
    required this.onDay,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final symbol = MoneyFormat.symbolOf(state.currency);
    String money(int c) => MoneyFormat.compact(Money(c, state.currency));
    final (balanceText, balanceInk) = switch (state.balance) {
      BalanceNoTotal() => (l10n.finFeesEditorTotalFirst, AppColors.insOcre),
      BalanceRemaining(:final cents) => (
        l10n.finFeesEditorRemaining(money(cents)),
        AppColors.insOcre,
      ),
      BalanceExceeded(:final cents) => (
        l10n.finFeesEditorExceeded(money(cents)),
        AppColors.finFeesDueInk,
      ),
      BalanceEqual(:final cents) => (
        l10n.finFeesEditorBalanced(money(cents)),
        AppColors.vertSavane,
      ),
    };
    final canSplit = (state.totalCents ?? 0) > 0;
    return FeeEditorSection(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.finFeesRow,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: AppDimensions.finFeesMarkerIcon,
                  color: AppColors.bleuArdoise,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.finFeesEditorInstallments(state.rows.length),
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.bleuProfond,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                // Le libellé se replie plutôt que de déborder (360, ×1,3).
                Flexible(
                  child: TextButton(
                    onPressed: canSplit ? onSplit : null,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, AppDimensions.minTouchTarget),
                      foregroundColor: AppColors.bleuProfond,
                    ),
                    child: Text(
                      l10n.finFeesEditorSplit,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: LayoutBuilder(
              builder: (context, c) {
                final narrow = c.maxWidth < AppBreakpoints.dialogCompactMax;
                return Column(
                  children: [
                    for (final (i, r) in state.rows.indexed) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.md),
                      FeeEditorInstallmentRow(
                        key: ValueKey(r.uid),
                        index: i,
                        day: r.value.day,
                        amount: amountOf(r.uid),
                        amountLabel: l10n.finFeesEditorAmount(symbol),
                        firstDate: yearStart,
                        lastDate: yearEnd,
                        narrow: narrow,
                        showLabels: i == 0,
                        onDay: (d) => onDay(r.uid, d),
                        onRemove: state.rows.length > 1
                            ? () => onRemove(r.uid)
                            : null,
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                EteeloButton.secondary(
                  label: l10n.finFeesEditorAddInstallment,
                  icon: Icons.add_rounded,
                  fullWidth: false,
                  onPressed: onAdd,
                ),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    balanceText,
                    style: AppTypography.labelMedium.copyWith(
                      color: balanceInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

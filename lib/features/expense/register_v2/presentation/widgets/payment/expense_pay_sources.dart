import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « D'où sort l'argent ? » : trois cartes, une seule choisie. Le solde
/// n'existe que pour la caisse (contrat §2.3) ; ailleurs, aucun chiffre.
class ExpensePaySources extends StatelessWidget {
  final ExpenseFundingSource selected;
  final List<ExpenseFundingSource> sources;
  final Money amount;

  /// Le solde de la caisse dans la devise ; `null` : inconnu.
  final int? cashBalanceInCents;
  final ValueChanged<ExpenseFundingSource> onSelected;

  const ExpensePaySources({
    super.key,
    required this.selected,
    required this.amount,
    required this.cashBalanceInCents,
    required this.onSelected,
    this.sources = ExpenseFundingSource.values,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final stacked =
          constraints.maxWidth <
          MediaQuery.textScalerOf(
            context,
          ).scale(AppDimensions.depPaySourceStack);
      final cards = [
        for (final source in sources)
          _SourceCard(
            source: source,
            selected: source == selected,
            amount: amount,
            balanceInCents: source == ExpenseFundingSource.cash
                ? cashBalanceInCents
                : null,
            onTap: () => onSelected(source),
          ),
      ];
      if (stacked) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: cards,
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [for (final card in cards) Expanded(child: card)],
        ),
      );
    },
  );
}

class _SourceCard extends StatelessWidget {
  final ExpenseFundingSource source;
  final bool selected;
  final Money amount;
  final int? balanceInCents;
  final VoidCallback onTap;

  const _SourceCard({
    required this.source,
    required this.selected,
    required this.amount,
    required this.balanceInCents,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, tone) = switch (source) {
      ExpenseFundingSource.cash => (
        Icons.payments_outlined,
        AppColors.terreCuite,
      ),
      ExpenseFundingSource.bank => (
        Icons.account_balance_outlined,
        AppColors.success,
      ),
      ExpenseFundingSource.mobileMoney => (
        Icons.phone_android_outlined,
        AppColors.warning,
      ),
    };
    final balance = balanceInCents;
    final short = balance != null && balance < amount.amountInCents;
    final label = source == ExpenseFundingSource.cash
        ? l10n.depPaySourceCash
        : expenseFundingLabel(l10n, source);
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brMd,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.modeSwitch,
          curve: AppMotion.outCurve,
          constraints: const BoxConstraints(
            minHeight: AppDimensions.depFilterHeight,
          ),
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: selected
                ? tone.withValues(alpha: 0.10)
                : tone.withValues(alpha: 0),
            borderRadius: AppRadius.brMd,
            border: Border.all(color: selected ? tone : AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Icon(icon, size: AppDimensions.depRowActionIcon, color: tone),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: Text(label, style: AppTypography.labelLarge)),
                  if (selected)
                    Icon(
                      Icons.check_circle_outline,
                      size: AppDimensions.depRowActionIcon,
                      color: tone,
                    ),
                ],
              ),
              if (balance != null) ...[
                Text(
                  MoneyFormat.compact(Money(balance, amount.currency)),
                  style: AppTypography.labelLarge.copyWith(
                    color: short ? AppColors.error : AppColors.textPrimary,
                  ),
                ),
                Text(
                  short ? l10n.depPayInsufficient : l10n.depPayAvailable,
                  style: AppTypography.bodySmall.copyWith(
                    color: short ? AppColors.error : AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

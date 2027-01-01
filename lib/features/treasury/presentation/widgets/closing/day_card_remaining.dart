import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_motion.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le reste (B3) : attendu tant que la caisse n'est pas clôturée, déclaré
/// quand elle l'est avec un écart. À l'encre du texte ; en rouge s'il y a un
/// écart.
class DayCardRemaining extends StatelessWidget {
  final CashDaySummary summary;
  final bool isToday;

  const DayCardRemaining({
    super.key,
    required this.summary,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currency = summary.register.currency;
    final tone = TreasuryTones.currency(currency);
    final closure = summary.closure;
    final withGap = closure != null && closure.locksRegister && closure.hasGap;
    final title = withGap
        ? l10n.treasuryRemainingDeclared
        : summary.isClosed
        ? l10n.treasuryRemaining
        : l10n.treasuryRemainingExpected;
    final hint = withGap
        ? l10n.treasuryExpectedShort(
            TreasuryFormat.money(closure.expectedInCents, currency),
          )
        : l10n.treasuryRemainingHint;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md + 2,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: tone.soft,
        borderRadius: BorderRadius.circular(
          AppDimensions.treasuryRemainingRadius,
        ),
        border: Border.all(color: tone.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: AppTypography.labelCaps.copyWith(color: tone.ink),
                ),
                const SizedBox(height: AppSpacing.xs / 2),
                Text(
                  hint,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: TreasuryRollingAmount(
                cents: summary.closingBalanceInCents,
                currency: currency,
                style: AppTextStyles.moneyTabular.copyWith(
                  color: withGap
                      ? TreasuryTones.outflow.ink
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: AppDimensions.treasuryRemainingAmountSize,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

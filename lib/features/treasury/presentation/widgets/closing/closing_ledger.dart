import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Le point de la journée » (B5) : ouverture, entrées, sorties — une ligne
/// après l'autre —, puis le reste à vérifier. Le reste affiché est
/// [shownExpectedInCents] — celui qui part avec la réponse, et que le serveur
/// compare au sien.
class ClosingLedger extends StatelessWidget {
  final CashDaySummary summary;
  final int shownExpectedInCents;

  const ClosingLedger({
    super.key,
    required this.summary,
    required this.shownExpectedInCents,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currency = summary.register.currency;
    final tone = TreasuryTones.currency(currency);
    final lines = [
      _Line(
        icon: Icons.calendar_today_outlined,
        label: l10n.treasuryLedgerOpening,
        value: TreasuryFormat.money(summary.openingInCents, currency),
        tone: TreasuryTones.opening,
      ),
      _Line(
        icon: Icons.download,
        label: l10n.treasuryInflows,
        count: l10n.treasuryMovesCount(summary.inflowsCount),
        value: TreasuryFormat.signedMoney(summary.inflowsInCents, currency),
        tone: TreasuryTones.inflow,
      ),
      _Line(
        icon: Icons.upload,
        label: l10n.treasuryOutflows,
        count: l10n.treasuryMovesCount(summary.outflowsCount),
        value: TreasuryFormat.signedMoney(-summary.outflowsInCents, currency),
        tone: TreasuryTones.outflow,
      ),
    ];
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Text(
              l10n.treasuryDayPoint.toUpperCase(),
              style: AppTypography.labelCaps.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          for (final (i, line) in lines.indexed)
            EtRiseIn(delay: AppMotion.stagger * i, child: line),
          const SizedBox(height: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: tone.soft,
              border: const Border(
                top: BorderSide(color: AppColors.bleuProfond, width: 2),
              ),
            ),
            // Le reste ne se coupe jamais : sur un téléphone en gros texte, il
            // passe sous son libellé plutôt que de déborder — c'est le
            // chiffre que la caissière compare à ses billets.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.treasuryRemaining,
                      style: AppTypography.titleSmall,
                    ),
                    Text(
                      l10n.treasuryLedgerFormula,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Text(
                  TreasuryFormat.money(shownExpectedInCents, currency),
                  softWrap: false,
                  style: AppTextStyles.moneyTabular.copyWith(
                    color: tone.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: AppDimensions.treasuryRemainingAmountSize,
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

class _Line extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? count;
  final String value;
  final TreasuryTone tone;

  const _Line({
    required this.icon,
    required this.label,
    required this.value,
    required this.tone,
    this.count,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.sm,
    ),
    child: Row(
      children: [
        Container(
          width: AppSpacing.xxl,
          height: AppSpacing.xxl,
          decoration: BoxDecoration(
            color: tone.soft,
            border: Border.all(color: tone.border),
            borderRadius: AppRadius.brSm,
          ),
          child: Icon(icon, size: AppSpacing.lg, color: tone.ink),
        ),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: label,
              style: AppTypography.bodyMedium,
              children: [
                if (count != null)
                  TextSpan(
                    text: '  $count',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          value,
          softWrap: false,
          style: AppTextStyles.moneyTabular.copyWith(
            color: tone.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

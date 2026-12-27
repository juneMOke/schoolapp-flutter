import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_figure.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_period.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une caisse sur la semaine ou le mois (B7) : le reste en fin de période,
/// puis l'ouverture (veille du premier jour), les entrées, les sorties et, s'il
/// y en a, les écarts — ouverture + entrées − sorties + écarts = reste.
class PeriodTotalsCard extends StatelessWidget {
  final PeriodRegisterTotals totals;

  const PeriodTotalsCard({super.key, required this.totals});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final register = totals.register;
    final currency = register.currency;
    final s = totals.synthesis;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
        boxShadow: TreasuryTones.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.brLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: TreasuryTones.gradient(currency),
              ),
              child: Stack(
                children: [
                  const KubaPatternLayer(),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.payments_outlined,
                          color: DashboardTones.inkValeur,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                register.name.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.eyebrow.copyWith(
                                  color: AppColors.orDoux,
                                ),
                              ),
                              Text(
                                l10n.treasuryPeriodClosing,
                                style: AppTypography.labelSmall.copyWith(
                                  color: DashboardTones.inkSousLigne,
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
                            child: Text(
                              TreasuryFormat.money(s.closingInCents, currency),
                              softWrap: false,
                              style: AppTextStyles.moneyTabular.copyWith(
                                color: DashboardTones.inkValeur,
                                fontWeight: FontWeight.w800,
                                fontSize: AppDimensions.treasuryPeriodTotalSize,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TreasuryFigureGrid(
                children: [
                  TreasuryFigure(
                    icon: Icons.calendar_today_outlined,
                    label: l10n.treasuryOpening,
                    value: TreasuryFormat.money(s.openingInCents, currency),
                    tone: TreasuryTones.opening,
                  ),
                  TreasuryFigure(
                    icon: Icons.download_outlined,
                    label: l10n.treasuryInflows,
                    value: TreasuryFormat.signedMoney(
                      s.inflowsInCents,
                      currency,
                    ),
                    tone: TreasuryTones.inflow,
                  ),
                  TreasuryFigure(
                    icon: Icons.upload_outlined,
                    label: l10n.treasuryOutflows,
                    value: TreasuryFormat.signedMoney(
                      -s.outflowsInCents,
                      currency,
                    ),
                    tone: TreasuryTones.outflow,
                  ),
                  // R17 : les écarts sur leur propre ligne, jamais dans les
                  // entrées ni les sorties — sans eux la somme ne tombe pas.
                  if (s.gapsInCents != 0)
                    TreasuryFigure(
                      icon: Icons.error_outline,
                      label: l10n.treasuryGapTag,
                      value: TreasuryFormat.signedMoney(
                        s.gapsInCents,
                        currency,
                      ),
                      tone: TreasuryTones.outflow,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

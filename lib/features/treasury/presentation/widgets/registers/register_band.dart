import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_kpi_card.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le haut d'une carte de caisse, au dégradé de sa devise : le pavé « $ », le
/// nom, ce qu'elle détient. La carte et l'aperçu d'une caisse à créer.
class RegisterBand extends StatelessWidget {
  final String name;
  final TreasuryCurrency currency;
  final Widget amount;
  final String subline;

  /// À droite du nom (« Nouvelle », « Aperçu »).
  final Widget? pill;

  /// À droite du montant (la courbe des 8 jours).
  final Widget? chart;

  const RegisterBand({
    super.key,
    required this.name,
    required this.currency,
    required this.amount,
    required this.subline,
    this.pill,
    this.chart,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(gradient: TreasuryTones.gradient(currency)),
    child: Stack(
      children: [
        const KubaPatternLayer(),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg + 2,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _title(AppLocalizations.of(context)!),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Le montant ne passe jamais à la ligne et ne se
                        // tronque jamais : s'il manque de place, il rétrécit.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: amount,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          subline,
                          style: AppTypography.labelSmall.copyWith(
                            color: DashboardTones.inkSousLigne,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (chart case final chart?) ...[
                    const SizedBox(width: AppSpacing.md),
                    chart,
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _title(AppLocalizations l10n) => Row(
    children: [
      Container(
        width: AppDimensions.treasuryRegisterBadge,
        height: AppDimensions.treasuryRegisterBadge,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: DashboardTones.inkValeur.withValues(
            alpha: EteeloKpiCard.filledMedallionVeil,
          ),
          borderRadius: AppRadius.brMd,
        ),
        child: Text(
          TreasuryFormat.symbol(currency),
          style: AppTypography.labelMedium.copyWith(
            color: DashboardTones.inkValeur,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(width: AppSpacing.sm + 2),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.eyebrow.copyWith(color: AppColors.orDoux),
            ),
            Text(
              TreasuryFormat.currencyName(l10n, currency),
              style: AppTypography.labelSmall.copyWith(
                color: DashboardTones.inkSousLigne,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      if (pill case final pill?) ...[
        const SizedBox(width: AppSpacing.sm),
        pill,
      ],
    ],
  );
}

/// La pastille or d'une carte de caisse.
class RegisterPill extends StatelessWidget {
  final String label;

  const RegisterPill(this.label, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm + 2,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: const BoxDecoration(
      color: AppColors.orDoux,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(
      label,
      style: AppTypography.labelSmall.copyWith(
        color: AppColors.bleuProfond,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

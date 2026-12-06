import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Tête de classe » : les premiers du palmarès, sur fond bleu profond.
/// Les trois premiers portent l'or, l'argent et la terre cuite.
class PalmaresLeadersCard extends StatelessWidget {
  final List<PalmaresEleve> ranked;
  final String scope;

  const PalmaresLeadersCard({
    super.key,
    required this.ranked,
    required this.scope,
  });

  static const _medals = [
    AppColors.orDoux,
    AppColors.borderStrong,
    AppColors.terreCuite,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final leaders = ranked.take(AppDimensions.palmaresLeaders).toList();
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bleuProfond,
        borderRadius: AppRadius.brCard,
      ),
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              children: [
                Text(
                  l10n.palmaresLeadersTitle,
                  style: AppTypography.titleSmall.copyWith(
                    color: DashboardTones.inkValeur,
                  ),
                ),
                Text(
                  scope,
                  style: AppTypography.bodySmall.copyWith(
                    color: DashboardTones.inkSousLigne,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final eleve in leaders) _row(l10n, eleve),
          ],
        ),
      ),
    );
  }

  Widget _row(AppLocalizations l10n, PalmaresEleve eleve) {
    final place = eleve.place ?? 0;
    final medal = place >= 1 && place <= _medals.length
        ? _medals[place - 1]
        : null;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.stateFocusOnDark)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: AppDimensions.palmaresLeaderBadge,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: medal ?? AppColors.stateFocusOnDark,
                borderRadius: AppRadius.brPill,
              ),
              alignment: Alignment.center,
              child: Text(
                l10n.palmaresOrdinal(place),
                style: AppTypography.labelMedium.copyWith(
                  color: medal == null
                      ? DashboardTones.inkValeur
                      : AppColors.bleuProfond,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eleve.nom,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelLarge.copyWith(
                      color: DashboardTones.inkValeur,
                    ),
                  ),
                  Text(
                    [
                      eleve.postnom,
                      eleve.prenom,
                    ].where((p) => p != null && p.trim().isNotEmpty).join(' '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: DashboardTones.inkSousLigne,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              l10n.palmaresPercentValue(
                PalmaresFormat.percent(eleve.pourcentage ?? 0),
              ),
              style: AppTypography.titleSmall.copyWith(
                color: DashboardTones.inkValeur,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

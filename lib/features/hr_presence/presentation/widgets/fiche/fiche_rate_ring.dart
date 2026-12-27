import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'anneau d'assiduité d'une ligne ou d'une tuile, son taux au centre ;
/// « — » sans jour pointé.
class FicheRateRing extends StatelessWidget {
  final int? percent;
  final double size;

  const FicheRateRing({super.key, required this.percent, required this.size});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pct = percent;
    final color = pct == null ? AppColors.presenceMarkNone : colorOf(pct);
    return Semantics(
      label: pct == null
          ? l10n.hrPresFilePresenceNoneA11y
          : l10n.hrPresFilePresenceA11y(pct),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ResultsRing(
              fraction: (pct ?? 0) / 100,
              size: size,
              stroke: AppDimensions.hrPresFileRowRingStroke,
              color: color,
              completeColor: color,
            ),
            MediaQuery.withNoTextScaling(
              child: Text(
                pct == null ? '—' : '$pct',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Les mêmes seuils que les cases de l'année.
  static Color colorOf(int percent) => switch (HrPresenceBand.of(percent)) {
    HrPresenceBand.high || HrPresenceBand.good => AppColors.presenceMarkPresent,
    HrPresenceBand.fair => AppColors.presenceMarkLate,
    HrPresenceBand.low => AppColors.presenceMarkAbsent,
  };
}

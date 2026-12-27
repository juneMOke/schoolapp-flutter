import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'anneau de présence, en or sur la tête sombre ; « — » quand rien n'est
/// pointé.
class AgentWindowRing extends StatelessWidget {
  final int? percent;
  final Object replayKey;

  const AgentWindowRing({
    super.key,
    required this.percent,
    required this.replayKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pct = percent;
    return Semantics(
      label: pct == null
          ? l10n.hrPresFilePresenceNoneA11y
          : l10n.hrPresFilePresenceA11y(pct),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppDimensions.hrPresFileRing,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ResultsRing(
              fraction: (pct ?? 0) / 100,
              size: AppDimensions.hrPresFileRing,
              stroke: AppDimensions.hrPresFileRingStroke,
              color: AppColors.orDoux,
              completeColor: AppColors.orDoux,
              track: AppColors.kubaBannerOnFaint,
              replayKey: replayKey,
            ),
            MediaQuery.withNoTextScaling(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ResultsCount(
                    value: pct?.toDouble(),
                    format: (value) => '${value.round()}%',
                    empty: '—',
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.kubaBannerOn,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    l10n.hrPresFilePresence,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.kubaBannerOnMuted,
                      fontSize: AppDimensions.hrPresFileDayNote,
                      height: 1.1,
                    ),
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

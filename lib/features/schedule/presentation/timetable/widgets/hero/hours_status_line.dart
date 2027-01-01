import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_metrics.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « 30 h placées sur 30 h · volume hebdomadaire complet » et l'état à droite.
///
/// Un volume inconnu suffit à cacher l'anneau et le total prévu : on ne montre
/// que les heures placées, sans jamais parler de conformité.
class HoursStatusLine extends StatelessWidget {
  final List<CourseVolume> volumes;
  final bool draft;

  const HoursStatusLine({
    super.key,
    required this.volumes,
    required this.draft,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (placed, planned) = PlacedHours.totals(volumes);
    final known = planned != null && planned > 0;
    final headline = known
        ? l10n.agdTtHoursPlaced(placed, planned)
        : l10n.classTimetableHoursPlaced(placed);
    final detail = !known
        ? null
        : planned > placed
        ? l10n.classTimetableKpiRemaining(planned - placed)
        : planned < placed
        ? l10n.agdTtVolumeOver(placed - planned)
        : PlacedHours.nonConforming(volumes).isEmpty
        ? l10n.agdTtVolumeComplete
        : l10n.agdTtVolumeUneven;
    final percent = known ? (placed * 100 / planned).round().clamp(0, 100) : 0;
    return Row(
      children: [
        if (known) ...[
          AgendaRing(
            percent: percent,
            label: '$percent%',
            semantics: '$percent %',
          ),
          const SizedBox(width: AppSpacing.md),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                headline,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.kubaBannerOn,
                ),
              ),
              if (detail != null)
                Text(
                  detail,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        AgendaHeroPill(
          draft ? l10n.classTimetableDraft : l10n.classTimetablePublished,
          tone: draft ? AgendaPillTone.draft : AgendaPillTone.live,
        ),
      ],
    );
  }
}

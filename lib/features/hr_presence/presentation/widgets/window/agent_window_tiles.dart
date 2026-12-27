import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tile.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_kpis.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre chiffres de la portée : à l'heure (ou heures prestées d'un
/// vacataire à l'heure), retards, absences, non pointés.
class AgentWindowTiles extends StatelessWidget {
  final HrAttendanceKpis kpis;
  final bool hourly;

  const AgentWindowTiles({super.key, required this.kpis, required this.hourly});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onTime = kpis.presences - kpis.late;
    final scored = l10n.hrPresFileOnTimeDetail(kpis.scored);
    final tiles = [
      if (hourly)
        KubaBannerTile(
          compact: true,
          label: l10n.hrPresFileHours,
          values: [PresenceLabels.hours(l10n, kpis.workedMinutes)],
          detail: scored,
          valueColor: AppColors.finDashTileCdf,
        )
      else
        KubaBannerTile(
          compact: true,
          label: l10n.hrPresFileOnTime,
          values: [l10n.hrPresFileDays(onTime)],
          detail: scored,
          valueColor: AppColors.finDashTileCdf,
        ),
      KubaBannerTile(
        compact: true,
        label: l10n.hrPresFileLate,
        values: ['${kpis.late}'],
        detail: l10n.hrPresFileLateDetail(kpis.lateMinutes),
        valueColor: kpis.late > 0 ? AppColors.orDoux : AppColors.finDashTileCdf,
      ),
      KubaBannerTile(
        compact: true,
        label: l10n.hrPresFileAbsences,
        values: ['${kpis.absences}'],
        detail: l10n.hrPresFileAbsencesDetail(
          kpis.justifiedAbsences,
          kpis.unjustifiedAbsences,
        ),
        valueColor: kpis.absences > 0
            ? AppColors.finDashTrendDownInk
            : AppColors.finDashTileCdf,
      ),
      KubaBannerTile(
        compact: true,
        label: l10n.hrPresFileUnscored,
        values: ['${kpis.unscored}'],
        detail: kpis.unscored > 0
            ? l10n.hrPresFileUnscoredDetail(kpis.unscored)
            : l10n.hrPresFileUnscoredNone,
        valueColor: kpis.unscored > 0
            ? AppColors.orDoux
            : AppColors.finDashTileCdf,
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final perRow = box.maxWidth >= 4 * AppDimensions.hrPresFileTileMin
            ? 4
            : 2;
        return Column(
          children: [
            for (var i = 0; i < tiles.length; i += perRow) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    for (final tile in tiles.skip(i).take(perRow))
                      Expanded(child: MergeSemantics(child: tile)),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

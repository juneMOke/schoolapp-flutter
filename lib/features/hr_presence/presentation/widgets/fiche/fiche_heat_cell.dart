import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_year.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_file_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La case d'un mois : son taux, sa couleur ; en pointillé quand rien n'est
/// pointé. Un mois commencé s'ouvre, les autres non.
class FicheHeatCell extends StatelessWidget {
  final HrAttendanceProfileRow row;

  /// `AAAA-MM`.
  final String month;
  final HrAttendanceMonthSummary? summary;
  final VoidCallback onOpen;

  const FicheHeatCell({
    super.key,
    required this.row,
    required this.month,
    required this.summary,
    required this.onOpen,
  });

  static (Color fill, Color ink) colorsOf(
    HrPresenceBand band,
  ) => switch (band) {
    HrPresenceBand.high => (
      AppColors.presenceMarkPresent,
      AppColors.textOnDark,
    ),
    HrPresenceBand.good => (AppColors.hrPresFileHeatGood, AppColors.financeInk),
    HrPresenceBand.fair => (AppColors.hrPresFileHeatFair, AppColors.financeInk),
    HrPresenceBand.low => (AppColors.presenceMarkAbsent, AppColors.textOnDark),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final percent = summary?.presenceRatePct;
    final openable = summary?.isOpenable ?? false;
    final name = PresenceLabels.month(MaterialLocalizations.of(context), month);
    final label = percent == null
        ? l10n.hrPresFileYearBarEmpty(name)
        : l10n.hrPresFileHeatCell(
            HrPresenceFileLabels.fullName(row.agent),
            name,
            percent,
          );
    final colors = percent == null
        ? null
        : colorsOf(HrPresenceBand.of(percent));
    final cell = Center(
      child: CustomPaint(
        foregroundPainter: colors == null
            ? const DashedRRectPainter(
                color: AppColors.borderStrong,
                borderRadius: AppRadius.brSm,
              )
            : null,
        child: Container(
          height: AppDimensions.hrPresFileHeatHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors?.$1,
            borderRadius: AppRadius.brSm,
          ),
          child: percent == null
              ? null
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$percent',
                    style: AppTypography.labelSmall.copyWith(
                      color: colors!.$2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
        ),
      ),
    );
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: openable,
        label: label,
        onTap: openable ? onOpen : null,
        excludeSemantics: true,
        // Un mois à venir garde l'appui de la ligne : il ouvre l'année.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: openable ? onOpen : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
            child: SizedBox(height: AppDimensions.minTouchTarget, child: cell),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_focus_ring.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_rate_tone.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_dashboard.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une colonne : le taux, l'empilement des statuts, le jour. Sa hauteur suit
/// l'effectif attendu ce jour-là. Sous la souris, elle s'éclaircit et
/// s'élargit.
class DayColumn extends StatefulWidget {
  final HrAttendanceBar bar;

  /// L'effectif de la plus haute colonne.
  final int highest;

  /// La pousse à l'arrivée, de 0 à 1.
  final double growth;
  final String label;

  /// L'info-bulle, lue aussi par le lecteur d'écran.
  final String sentence;

  /// `null` : la colonne d'un mois n'ouvre rien.
  final VoidCallback? onTap;

  const DayColumn({
    super.key,
    required this.bar,
    required this.highest,
    required this.growth,
    required this.label,
    required this.sentence,
    required this.onTap,
  });

  static int totalOf(HrAttendanceBar bar) =>
      bar.onTime + bar.late + bar.absences + bar.notScored;

  @override
  State<DayColumn> createState() => _DayColumnState();
}

class _DayColumnState extends State<DayColumn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rate = widget.bar.presenceRatePct;
    final total = DayColumn.totalOf(widget.bar);
    final height = widget.highest == 0
        ? 0.0
        : AppDimensions.hrPresDashDaysHeight * total / widget.highest;
    return Tooltip(
      message: widget.sentence,
      excludeFromSemantics: true,
      child: Semantics(
        label: widget.sentence,
        button: widget.onTap != null,
        excludeSemantics: true,
        onTap: widget.onTap,
        child: EtFocusRing(
          borderRadius: AppRadius.brSm,
          child: InkWell(
            onTap: widget.onTap,
            focusColor: Colors.transparent,
            onHover: (hovered) => setState(() => _hovered = hovered),
            hoverColor: Colors.transparent,
            borderRadius: AppRadius.brSm,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  HrPresenceDashLabels.percent(rate, l10n),
                  maxLines: 1,
                  softWrap: false,
                  style: AppTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: rate == null
                        ? AppColors.textMutedAa
                        : PresenceRateTone.of(rate / 100).ink,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                SizedBox(
                  height: height * widget.growth,
                  width: double.infinity,
                  child: AnimatedPadding(
                    duration: etReduceMotion(context)
                        ? Duration.zero
                        : AppMotion.medium,
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          (AppDimensions.hrPresDashDayGap -
                              (_hovered
                                  ? AppDimensions.hrPresDashDayHoverGrow
                                  : 0)) /
                          2,
                    ),
                    child: _stack(),
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  widget.label,
                  maxLines: 1,
                  softWrap: false,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// De bas en haut : à l'heure, en retard, absents, non pointés.
  Widget _stack() {
    final bar = widget.bar;
    final parts = [
      (bar.notScored, null),
      (bar.absences, HrPresenceDashLabels.absent),
      (bar.late, HrPresenceDashLabels.late),
      (bar.onTime, HrPresenceDashLabels.onTime),
    ];
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: AppRadius.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (count, color) in parts)
            if (count > 0)
              Expanded(
                flex: count,
                child: color == null
                    ? const CustomPaint(painter: DashHatchPainter())
                    : ColoredBox(
                        color: _hovered
                            ? Color.lerp(
                                color,
                                AppColors.surfaceRaised,
                                _hoverLight,
                              )!
                            : color,
                      ),
              ),
        ],
      ),
    );
  }

  static const double _hoverLight = 0.1;
}

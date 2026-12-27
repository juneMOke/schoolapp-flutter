import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_month.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un jour du mois : sa couleur dit le statut, sa ligne l'heure d'arrivée ou
/// le retard. Hachuré : absence justifiée ; pointillé : à venir.
class AgentWindowDayCell extends StatelessWidget {
  final String date;

  /// `null` : pas un jour de classe.
  final HrAttendanceDay? day;
  final bool isToday;

  /// Ouvre le registre de ce jour ; `null` : rien à y voir.
  final VoidCallback? onOpen;

  const AgentWindowDayCell({
    super.key,
    required this.date,
    required this.day,
    required this.isToday,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = l10n.hrPresFileDayStatus(
      PresenceLabels.longDay(MaterialLocalizations.of(context), date),
      _status(l10n),
    );
    final day = this.day;
    final (fill, ink) = switch (day?.status) {
      PresenceStatus.present => (
        AppColors.presenceMarkPresent,
        AppColors.textOnDark,
      ),
      PresenceStatus.late => (AppColors.presenceMarkLate, AppColors.textOnDark),
      PresenceStatus.absent when !day!.isJustified => (
        AppColors.presenceMarkAbsent,
        AppColors.textOnDark,
      ),
      PresenceStatus.absent => (
        AppColors.presenceMarkAbsentSoft,
        AppColors.presenceMarkAbsentInk,
      ),
      PresenceStatus.none when !day!.future => (
        AppColors.finFeesDateSoft,
        AppColors.textSecondary,
      ),
      _ => (AppColors.surfaceRaised, AppColors.textMutedAa),
    };
    final note = _note(l10n);
    final striped = day?.status == PresenceStatus.absent && day!.isJustified;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        label: label,
        button: onOpen != null,
        hint: onOpen == null ? null : l10n.hrPresFileDayOpen,
        onTap: onOpen,
        excludeSemantics: true,
        child: InkWell(
          onTap: onOpen,
          borderRadius: AppRadius.brMd,
          child: CustomPaint(
            foregroundPainter: day != null && day.future
                ? const DashedRRectPainter(
                    color: AppColors.borderStrong,
                    borderRadius: AppRadius.brMd,
                  )
                : null,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: AppDimensions.hrPresFileDayHeight,
              ),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: AppRadius.brMd,
              ),
              foregroundDecoration: isToday
                  ? BoxDecoration(
                      borderRadius: AppRadius.brMd,
                      border: Border.all(color: AppColors.orDoux, width: 2),
                    )
                  : null,
              child: CustomPaint(
                painter: striped ? const AgentWindowStripes() : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _line(
                        '${int.parse(date.substring(8))}',
                        AppTypography.labelMedium.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      if (note != null)
                        _line(
                          note,
                          AppTypography.labelSmall.copyWith(
                            color: ink,
                            fontSize: AppDimensions.hrPresFileDayNote,
                            height: 1.2,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _line(String text, TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, style: style),
  );

  String? _note(AppLocalizations l10n) => switch (day?.status) {
    PresenceStatus.present => day?.arrival,
    PresenceStatus.late => l10n.hrPresFileDayLate(day!.lateMinutes),
    _ => null,
  };

  String _status(AppLocalizations l10n) {
    final day = this.day;
    if (day == null) return l10n.hrPresFileDayClosed;
    final arrival = day.arrival;
    final at = arrival == null ? null : l10n.hrPresFileArrivedAt(arrival);
    return [
      switch (day.status) {
        PresenceStatus.present => l10n.hrPresFileOnTime,
        PresenceStatus.late => l10n.hrPresFileLateLine(day.lateMinutes),
        PresenceStatus.absent when day.isJustified =>
          l10n.hrPresFileLegendJustified,
        PresenceStatus.absent => l10n.hrPresFileLegendUnjustified,
        PresenceStatus.none when day.future => l10n.hrPresFileDayFuture,
        PresenceStatus.none => l10n.hrPresFileLegendUnscored,
      },
      ?at,
    ].join(', ');
  }
}

/// Les hachures d'une absence justifiée.
class AgentWindowStripes extends CustomPainter {
  const AgentWindowStripes();

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = AppColors.presenceMarkAbsentBorder
      ..strokeWidth = AppDimensions.hrHatchStroke;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    for (var x = -size.height; x < size.width; x += AppDimensions.hrHatchStep) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), pen);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(AgentWindowStripes old) => false;
}

/// Ce que disent les couleurs du mois.
class AgentWindowDayLegend extends StatelessWidget {
  const AgentWindowDayLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget item(Color fill, String label, {bool striped = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(AppSpacing.xs)),
          child: SizedBox.square(
            dimension: AppDimensions.hrPresFileLegendDot,
            child: CustomPaint(
              foregroundPainter: striped ? const AgentWindowStripes() : null,
              child: ColoredBox(color: fill),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.tight),
        Flexible(
          child: Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
    return ExcludeSemantics(
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.tight,
        children: [
          item(AppColors.presenceMarkPresent, l10n.hrPresFileOnTime),
          item(AppColors.presenceMarkLate, l10n.hrPresFileLegendLate),
          item(AppColors.presenceMarkAbsent, l10n.hrPresFileLegendUnjustified),
          item(
            AppColors.presenceMarkAbsentSoft,
            l10n.hrPresFileLegendJustified,
            striped: true,
          ),
          item(AppColors.presenceMarkNoneBorder, l10n.hrPresFileLegendUnscored),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/color_mix.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_cell.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_row.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekly_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_class_palette.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_time_format.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_weekday_labels.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/class_session_chip.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/suspended_slot.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/timetable_draggable.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_grid_marks.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_session_chip.dart';

export 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_grid_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

part 'schedule_week_grid_cell.dart';
part 'schedule_week_grid_parts.dart';
part 'schedule_week_grid_break.dart';
part 'schedule_week_grid_class.dart';
part 'schedule_week_grid_class_cell.dart';
part 'schedule_week_grid_class_header.dart';
part 'schedule_week_grid_class_slots.dart';

/// Grille hebdomadaire (spec §3) : colonnes = jours (LUN→SAM), lignes =
/// créneaux ; la récréation s'insère en bande après son créneau. Colonne du jour
/// courant teintée. Scrollable horizontalement quand la grille dépasse ; sous
/// 760 dp un samedi **sans séance** est masqué.
class ScheduleWeekGrid extends StatelessWidget {
  static const double _gutter = 64;
  static const double _minColumn = 112;
  static const double _narrowBreakpoint = 760;
  static const double _minRowHeight = 54;

  final WeeklyTimetable timetable;
  final ScheduleClassPalette palette;
  final Weekday? today;
  final void Function(TimetableCell cell)? onOpenCell;

  /// Garde le samedi à toutes les largeurs : une classe a cours le samedi
  /// (EDT-R1), là où la vue enseignant le masque sous 760.
  final bool keepSaturday;

  /// Brouillon (EDT-I8) : toucher un créneau, libre ou occupé, l'ouvre — le
  /// geste principal au doigt, à toutes les largeurs. Un créneau libre se
  /// dessine alors en tirets « + ».
  /// Habillage classe seulement.
  final void Function(Weekday day, TimeSlot slot)? onTapSlot;

  /// Jours fermés, alertes, séance en cours, cours repéré (EDT §4.6 D).
  final ScheduleGridMarks marks;

  /// Le glisser-déposer du brouillon (≥ 976 dp reçus, R14) ; `null` : aucun.
  final ScheduleGridDrag? drag;

  /// L'habillage : celui de la vue enseignant (défaut), ou celui de
  /// l'emploi du temps d'une classe (EDT §4.6 D).
  final ScheduleGridLook look;

  /// Le quantième de chaque jour (semaine datée, habillage classe) ; `null` :
  /// semaine type.
  final Map<Weekday, DateTime>? dates;

  const ScheduleWeekGrid({
    super.key,
    required this.timetable,
    required this.palette,
    required this.today,
    this.onOpenCell,
    this.keepSaturday = false,
    this.onTapSlot,
    this.marks = ScheduleGridMarks.none,
    this.drag,
    this.look = ScheduleGridLook.plain,
    this.dates,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Lignes triées par heure (EDT-1) : l'entité documente cet invariant mais
    // ne le garantit pas (comme la vue Jour, on l'applique côté rendu).
    final rows = [...timetable.rows]
      ..sort((a, b) => TimeSlot.compareByTime(a.timeSlot, b.timeSlot));

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final days = _visibleDays(available);
        if (days.isEmpty) {
          return const SizedBox.shrink();
        }

        if (look == ScheduleGridLook.classTimetable) {
          return _classGrid(l10n, rows, days, available);
        }
        final columnWidth = ((available - 2 - _gutter) / days.length).clamp(
          _minColumn,
          double.infinity,
        );
        final totalWidth = _gutter + columnWidth * days.length;

        return Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brCard,
            border: Border.all(color: AppColors.border),
            boxShadow: AppElevation.shadowCard,
          ),
          clipBehavior: Clip.antiAlias,
          child: _SideScroll(
            child: SizedBox(
              width: totalWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GridHeader(
                    days: days,
                    columnWidth: columnWidth,
                    gutter: _gutter,
                    today: today,
                    dates: dates,
                    closedDays: marks.closedDays,
                    l10n: l10n,
                  ),
                  for (final (index, row) in rows.indexed)
                    isBreakRow(row)
                        ? _BreakBand(row: row, l10n: l10n)
                        : _SlotRow(
                            row: row,
                            days: days,
                            columnWidth: columnWidth,
                            gutter: _gutter,
                            minHeight: _minRowHeight,
                            today: today,
                            palette: palette,
                            l10n: l10n,
                            onOpenCell: onOpenCell,
                            onTapSlot: onTapSlot,
                            marks: marks,
                            drag: drag,
                            firstRow:
                                index == rows.indexWhere((r) => !isBreakRow(r)),
                          ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// L'habillage d'une classe (EDT §4.6 D) : en-tête sombre daté, libellés
  /// courts sous 760 reçus, heures figées quand la semaine défile de côté.
  Widget _classGrid(
    AppLocalizations l10n,
    List<TimetableRow> rows,
    List<Weekday> days,
    double outer,
  ) {
    // Le cadre a un bord d'un dp de chaque côté : la semaine tient dans ce
    // qui reste, sinon elle défilerait de deux pixels.
    final available = outer - 2;
    final short = outer < AppBreakpoints.detailCompactMax;
    final gutter = short
        ? AppDimensions.timetableGridGutterShort
        : AppDimensions.timetableGridGutter;
    final minColumn = short
        ? AppDimensions.timetableGridColumnMinShort
        : AppDimensions.timetableGridColumnMin;
    final columnWidth = ((available - gutter) / days.length).clamp(
      minColumn,
      double.infinity,
    );
    final hours = {
      for (final day in days)
        day: rows.where((r) => !isBreakRow(r) && r.cellFor(day) != null).length,
    };
    return _ClassGridFrame(
      width: gutter + columnWidth * days.length,
      builder: (frozen) => [
        _ClassHeader(
          days: days,
          columnWidth: columnWidth,
          gutter: gutter,
          today: today,
          short: short,
          dates: dates,
          hours: hours,
          closedDays: marks.closedDays,
          frozen: frozen,
          l10n: l10n,
        ),
        for (final (index, row) in rows.indexed)
          isBreakRow(row)
              ? _BreakBand(row: row, l10n: l10n, frozen: frozen)
              : _SlotRow(
                  row: row,
                  days: days,
                  columnWidth: columnWidth,
                  gutter: gutter,
                  minHeight: AppDimensions.timetableGridRowMinHeight,
                  today: today,
                  palette: palette,
                  l10n: l10n,
                  onOpenCell: onOpenCell,
                  onTapSlot: onTapSlot,
                  marks: marks,
                  drag: drag,
                  firstRow: index == rows.indexWhere((r) => !isBreakRow(r)),
                  frozen: frozen,
                  zebra: rows
                      .take(index)
                      .where((r) => !isBreakRow(r))
                      .length
                      .isOdd,
                ),
      ],
    );
  }

  List<Weekday> _visibleDays(double available) {
    // Une séance du samedi ne disparaît jamais faute de place.
    if (keepSaturday ||
        available >= _narrowBreakpoint ||
        timetable.rows.any((r) => r.cellFor(Weekday.sat) != null)) {
      return timetable.days;
    }
    final withoutSat = timetable.days
        .where((day) => day != Weekday.sat)
        .toList(growable: false);
    return withoutSat.isEmpty ? timetable.days : withoutSat;
  }

  /// Ligne « récréation » : un créneau étiqueté (`label`) sans aucune séance sur
  /// **toute** la semaine (propriété structurelle des données, indépendante des
  /// colonnes affichées — donc évaluée sur `row.cells`, pas sur les jours
  /// visibles).
  static bool isBreakRow(TimetableRow row) {
    if (row.timeSlot.isBreak) return true;
    final label = row.timeSlot.label?.trim();
    if (label == null || label.isEmpty) {
      return false;
    }
    return row.cells.values.every((cell) => cell == null);
  }
}

/// L'habillage de la grille et de sa journée.
enum ScheduleGridLook {
  /// Cours ▸ Emploi du temps (enseignant) : l'habillage historique.
  plain,

  /// Agenda ▸ Emploi du temps par classe (EDT §4.6 D).
  classTimetable,
}

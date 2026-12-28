import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';

/// Une semaine en miniature : un carré par case, à la teinte du domaine, beige
/// quand le créneau est libre. Décorative : les mots disent la même chose.
class TimetableMiniGrid extends StatelessWidget {
  final List<TimeSlot> slots;
  final List<ClassTimetableCell> cells;
  final Color Function(ClassTimetableCell cell) toneOf;

  const TimetableMiniGrid({
    super.key,
    required this.slots,
    required this.cells,
    required this.toneOf,
  });

  @override
  Widget build(BuildContext context) {
    final byKey = {
      for (final c in cells)
        if (!c.isEmpty) (c.slotId, c.day): c,
    };
    Color colorAt(TimeSlot slot, Weekday day) {
      final cell = byKey[(slot.id, day)];
      return cell == null ? AppColors.stateDisabled : toneOf(cell);
    }

    return ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppDimensions.agdTtMiniGap,
        children: [
          for (final slot in slots)
            if (!slot.isBreak)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppDimensions.agdTtMiniGap,
                children: [
                  for (final day in Weekday.values)
                    Container(
                      width: AppDimensions.agdTtMiniCell,
                      height: AppDimensions.agdTtMiniCell,
                      decoration: BoxDecoration(
                        color: colorAt(slot, day),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(AppDimensions.agdTtMiniGap),
                        ),
                      ),
                    ),
                ],
              ),
        ],
      ),
    );
  }
}

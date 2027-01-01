import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

extension TimetableClassStatusLook on TimetableClassStatus {
  Color get color => switch (this) {
    TimetableClassStatus.published => AppColors.vertSavane,
    TimetableClassStatus.draft => AppColors.orDoux,
    TimetableClassStatus.none => AppColors.agdTtNoneDot,
  };

  String label(AppLocalizations l10n) => switch (this) {
    TimetableClassStatus.published => l10n.classTimetablePublished,
    TimetableClassStatus.draft => l10n.classTimetableDraft,
    TimetableClassStatus.none => l10n.agdTtStatusNone,
  };
}

/// Le point d'état d'une classe : vert publié, ocre brouillon, gris aucun.
class ClassStatusDot extends StatelessWidget {
  final Color color;

  const ClassStatusDot({super.key, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimensions.agdTtDot,
    height: AppDimensions.agdTtDot,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

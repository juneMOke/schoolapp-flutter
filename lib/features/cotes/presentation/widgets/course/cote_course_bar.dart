import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';

/// La barre de la note sur ses points ; le trait marque la moitié.
class CoteCourseBar extends StatelessWidget {
  final CoteCourseEntry row;

  const CoteCourseBar({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final percent = row.percent;
    final color = row.status == CoteRowStatus.partial
        ? AppColors.warning
        : percent != null && percent * 2 < 100
        ? AppColors.terreCuite
        : AppColors.bleuArdoise;
    return SizedBox(
      height: AppDimensions.coteCourseBar,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.papier,
                borderRadius: AppRadius.brSm,
              ),
            ),
          ),
          if (percent != null)
            FractionallySizedBox(
              widthFactor: (percent / 100).clamp(0, 1),
              heightFactor: 1,
              alignment: Alignment.centerLeft,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: AppRadius.brSm,
                ),
              ),
            ),
          const Align(
            child: SizedBox(
              width: AppDimensions.palmaresGridRule,
              height: AppDimensions.coteCourseBar * 2,
              child: ColoredBox(color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

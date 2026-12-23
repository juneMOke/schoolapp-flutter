import 'package:school_app_flutter/features/class_results/presentation/widgets/courses/class_courses_panel.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/courses/class_heat_panel.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';

/// L'onglet Par cours (R12, R13) : les cours comparés au niveau, puis la
/// carte de chaleur élèves × cours.
class ClassCoursesTab extends StatelessWidget {
  final ClassResults results;
  final ValueChanged<String> onStudent;

  const ClassCoursesTab({
    super.key,
    required this.results,
    required this.onStudent,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      EtRiseIn(
        child: ClassCoursesPanel(results: results, onStudent: onStudent),
      ),
      const SizedBox(height: AppDimensions.rdHeroGap - 1),
      EtRiseIn(
        delay: AppMotion.panelStep,
        child: ClassHeatPanel(results: results, onStudent: onStudent),
      ),
    ],
  );
}

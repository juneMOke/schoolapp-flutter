import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/class_course_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cours rangés par domaine, comme sur le bulletin : un tableau, ou des
/// cartes faute de place.
class ClassCoursesList extends StatelessWidget {
  /// Ce qui est montré ; [all] donne à chaque domaine sa couleur.
  final List<CourseDomain> domains;
  final List<CourseDomain> all;
  final String? savedId;
  final ValueChanged<ClassCourse> onOpen;
  final ValueChanged<ClassCourse> onEdit;

  const ClassCoursesList({
    super.key,
    required this.domains,
    required this.all,
    required this.savedId,
    required this.onOpen,
    required this.onEdit,
  });

  static const _widths = [
    null,
    AppDimensions.occColTeacher,
    AppDimensions.occColWeek,
    AppDimensions.occColScale,
    AppDimensions.occColActions,
  ];
  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: AppSpacing.md,
  );

  Color _color(CourseDomain domain) =>
      ProgrammeLabels.domain(all.indexWhere((d) => d.id == domain.id));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = <(CourseDomain, ClassCourse?)>[
      for (final d in domains) ...[
        (d, null),
        for (final c in d.courses) (d, c),
      ],
    ];
    final minWidth = MediaQuery.textScalerOf(
      context,
    ).scale(AppDimensions.occTableMin);
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < minWidth
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                for (final (domain, course) in rows)
                  course == null
                      ? CourseDomainBand(domain, _color(domain), carded: true)
                      : _card(l10n, domain, course),
              ],
            )
          : EteeloColumnTable(
              minWidth: AppDimensions.occTableMin,
              tone: kCoursTableTone,
              headerPadding: _padding,
              widths: _widths,
              headers: [
                l10n.occColCourse,
                l10n.occColTeacher,
                l10n.occColWeek,
                l10n.occColScale,
                l10n.occColActions,
              ],
              endAligned: const {4},
              rowCount: rows.length,
              row: (context, i) {
                final (domain, course) = rows[i];
                return course == null
                    ? CourseDomainBand(domain, _color(domain))
                    : _row(l10n, domain, course);
              },
            ),
    );
  }

  Widget _flash(ClassCourse course, Widget child, {BorderRadius? radius}) =>
      EtFlash(
        key: ValueKey(course.id),
        tone: EtTone.ok,
        flashId: savedId == course.id ? course.version : null,
        borderRadius: radius ?? BorderRadius.zero,
        child: child,
      );

  Widget _lead(CourseDomain domain, ClassCourse course) => Row(
    spacing: AppSpacing.md,
    children: [
      ProgrammeTile(color: _color(domain)),
      Expanded(child: CourseTwoLines(course.branch, course.subject)),
    ],
  );

  Widget _row(AppLocalizations l10n, CourseDomain domain, ClassCourse course) =>
      _flash(
        course,
        EteeloColumnTableRow(
          widths: _widths,
          padding: _padding,
          hoverBackground: AppColors.crsStat,
          focusOutline: AppColors.orDoux,
          onTap: () => onOpen(course),
          cells: [
            _lead(domain, course),
            CourseTeacherCell(course),
            CourseHoursCell(course),
            CourseTwoLines(
              l10n.occScale(course.periodMax),
              course.examMax == 0
                  ? l10n.occNoExam
                  : l10n.occExam(course.examMax),
            ),
            _actions(l10n, course),
          ],
        ),
      );

  Widget _actions(AppLocalizations l10n, ClassCourse course) => Row(
    mainAxisAlignment: MainAxisAlignment.end,
    spacing: AppSpacing.sm,
    children: [
      CourseIconAction(
        icon: Icons.edit_outlined,
        tooltip: l10n.occEditOne(course.branch),
        onPressed: () => onEdit(course),
      ),
      CourseIconAction(
        icon: Icons.visibility_outlined,
        tooltip: l10n.occViewOne(course.branch),
        filled: true,
        onPressed: () => onOpen(course),
      ),
    ],
  );

  Widget _card(
    AppLocalizations l10n,
    CourseDomain domain,
    ClassCourse course,
  ) => _flash(
    course,
    radius: AppRadius.brLg,
    Material(
      color: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.brLg,
        side: BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onOpen(course),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Row(
                spacing: AppSpacing.sm,
                children: [
                  Expanded(child: _lead(domain, course)),
                  CourseIconAction(
                    icon: Icons.edit_outlined,
                    tooltip: l10n.occEditOne(course.branch),
                    onPressed: () => onEdit(course),
                  ),
                ],
              ),
              CourseTeacherCell(course),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [
                  Expanded(child: CourseHoursCell(course)),
                  Expanded(
                    child: CourseTwoLines(
                      l10n.occScale(course.periodMax),
                      course.examMax == 0
                          ? l10n.occNoExam
                          : l10n.occExam(course.examMax),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

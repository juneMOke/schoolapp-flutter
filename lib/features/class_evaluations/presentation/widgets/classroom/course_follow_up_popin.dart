import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_facts.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/evaluation_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'aperçu d'un cours : ses chiffres, ce qui vient, ses dernières notes.
class CourseFollowUpPopin extends StatefulWidget {
  final ClassEvaluations data;
  final int index;
  final DateTime today;
  final ValueChanged<String> onOpen;

  const CourseFollowUpPopin({
    super.key,
    required this.data,
    required this.index,
    required this.today,
    required this.onOpen,
  });

  @override
  State<CourseFollowUpPopin> createState() => _CourseFollowUpPopinState();
}

class _CourseFollowUpPopinState extends State<CourseFollowUpPopin> {
  late int _index = widget.index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final course = widget.data.courses[_index];
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: const ProgrammeTile(
        color: AppColors.terreCuite,
        size: AppDimensions.crsTileHero,
      ),
      overtitle: widget.data.name,
      title: course.branch,
      head: [
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            CoursHeroMeta(
              Icons.person_outline_rounded,
              course.teacher?.name ?? l10n.oevNoTeacher,
            ),
            CoursHeroMeta(
              Icons.assignment_outlined,
              l10n.crsEvEvaluations(course.total),
            ),
          ],
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (course.stopped) EteeloNotice.warning(l10n.crsEvStoppedShort),
          KubaPopinCard(
            child: FactGrid(
              facts: [
                (
                  l10n.crsEvColAverage,
                  ClassEvaluationLabels.percent(course.average),
                ),
                (
                  l10n.crsEvAboveHalf,
                  course.gradedStudents == 0
                      ? '—'
                      : l10n.crsEvAboveHalfValue(
                          course.above50,
                          course.gradedStudents,
                        ),
                ),
                (l10n.oevColFlagged, l10n.oevStudents(course.flagged)),
              ],
            ),
          ),
          _lines(l10n, Icons.calendar_today_outlined, l10n.crsEvComing, [
            for (final u in widget.data.upcomingOf(course.id)) u.evaluation,
          ], l10n.oevNoneComing),
          _lines(
            l10n,
            Icons.edit_outlined,
            l10n.oevLatest,
            course.latest,
            l10n.oevNoMarks,
          ),
        ],
      ),
      foot: PopinPager(
        index: _index,
        count: widget.data.courses.length,
        onIndex: (i) => setState(() => _index = i),
        label: l10n.crsEvOpenAll,
        onOpen: () {
          Navigator.of(context).pop();
          widget.onOpen(course.id);
        },
      ),
    );
  }

  Widget _lines(
    AppLocalizations l10n,
    IconData icon,
    String title,
    List<EvaluationLine> lines,
    String empty,
  ) => KubaPopinCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        PopinCardTitle(icon: icon, title: title),
        if (lines.isEmpty) MutedLine(empty),
        for (final line in lines)
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: SuiviLead(
                  tile: EvaluationTypeTile(type: line.type),
                  title: ClassEvaluationLabels.title(context, line),
                  subtitle: SuiviLabels.date(context, line.date),
                  pills: EvaluationStatePills(line: line, today: widget.today),
                ),
              ),
              if (line.average != null) PercentPill(percent: line.average),
            ],
          ),
      ],
    ),
  );
}

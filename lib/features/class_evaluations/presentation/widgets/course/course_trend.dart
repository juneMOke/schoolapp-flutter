import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/course_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/course/trend_chart.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/evaluation_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Évolution » : la moyenne de la classe à chaque évaluation, celle d'un
/// élève à côté, et l'évaluation du point touché.
class CourseTrend extends StatefulWidget {
  final CourseEvaluations data;
  final String? studentId;
  final ValueChanged<String?> onStudent;
  final ValueChanged<String> onOpen;
  final DateTime today;

  const CourseTrend({
    super.key,
    required this.data,
    required this.studentId,
    required this.onStudent,
    required this.onOpen,
    required this.today,
  });

  @override
  State<CourseTrend> createState() => _CourseTrendState();
}

class _CourseTrendState extends State<CourseTrend> {
  static const _nobody = '';

  String? _evaluationId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final curve = widget.data.curve;
    if (curve.isEmpty) return ProgrammeEmptyLine(l10n.oevNoMarks);
    final student = widget.data.students
        .where((s) => s.id == widget.studentId)
        .firstOrNull;
    final chosen = curve.indexWhere((e) => e.id == _evaluationId);
    final index = chosen < 0 ? curve.length - 1 : chosen;
    final line = curve[index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.oevCompareField,
            ),
            child: DropdownButtonFormField<String>(
              isExpanded: true,
              // Une valeur neuve venue de la liste des élèves remplace le champ.
              key: ValueKey(widget.studentId),
              initialValue: student?.id ?? _nobody,
              decoration: InputDecoration(labelText: l10n.oevCompare),
              items: [
                DropdownMenuItem(
                  value: _nobody,
                  child: Text(l10n.oevNobodyElse),
                ),
                for (final s in widget.data.students)
                  DropdownMenuItem(
                    value: s.id,
                    child: Text(s.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (id) => widget.onStudent(id == _nobody ? null : id),
            ),
          ),
        ),
        TrendChart(
          labels: [for (final e in curve) '${e.date.day}/${e.date.month}'],
          classroom: [for (final e in curve) e.average],
          student: student == null
              ? null
              : [for (final e in curve) student.marks[e.id]?.percent],
          selected: index,
          onSelected: (i) => setState(() => _evaluationId = curve[i].id),
          semantics: l10n.oevTrendSpoken(
            curve.length,
            ClassEvaluationLabels.percent(curve.last.average),
          ),
        ),
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.xs,
          children: [
            _Key(AppColors.bleuArdoise, l10n.oevLegendClass),
            if (student != null) _Key(AppColors.terreCuite, student.name),
            MutedLine(l10n.oevLegendHalf),
          ],
        ),
        _chosen(context, l10n, line, student),
      ],
    );
  }

  Widget _chosen(
    BuildContext context,
    AppLocalizations l10n,
    EvaluationLine line,
    CourseStudent? student,
  ) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.crsStat,
        borderRadius: AppRadius.brLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: SuiviLead(
                  tile: EvaluationTypeTile(type: line.type),
                  title: ClassEvaluationLabels.title(context, line),
                  subtitle: SuiviLabels.date(context, line.date),
                ),
              ),
              PercentPill(percent: line.average),
            ],
          ),
          if (student != null)
            MutedLine(
              '${student.name} : '
              '${ClassEvaluationLabels.percent(student.marks[line.id]?.percent)}',
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: KubaButton(
              label: l10n.crsEvOpenOne,
              icon: Icons.assignment_outlined,
              tone: KubaButtonTone.secondary,
              squared: true,
              dense: true,
              onPressed: () => widget.onOpen(line.id),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Key extends StatelessWidget {
  final Color color;
  final String label;

  const _Key(this.color, this.label);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.tight,
    children: [
      Container(
        width: AppSpacing.md,
        height: AppSpacing.xs,
        decoration: BoxDecoration(color: color, borderRadius: AppRadius.brPill),
      ),
      Flexible(child: Text(label, style: AppTypography.bodySmall)),
    ],
  );
}

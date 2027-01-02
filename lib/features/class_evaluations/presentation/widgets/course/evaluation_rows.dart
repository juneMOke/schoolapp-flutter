import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/evaluation_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les évaluations d'une période : barème, notes saisies, moyenne.
class EvaluationRows extends StatelessWidget {
  final List<EvaluationLine> lines;
  final int students;
  final DateTime today;
  final ValueChanged<String> onOpen;

  const EvaluationRows({
    super.key,
    required this.lines,
    required this.students,
    required this.today,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SuiviTable(
      widths: const [
        null,
        AppDimensions.crsColActions,
        AppDimensions.crsColMarks,
        AppDimensions.crsColAverage,
      ],
      headers: [
        l10n.crsEvColEvaluation,
        l10n.crsEvColScale,
        l10n.crsEvColMarks,
        l10n.crsEvColAverage,
      ],
      count: lines.length,
      onOpen: (i) => onOpen(lines[i].id),
      cells: (context, i) => [
        _lead(context, lines[i]),
        Text(ClassEvaluationLabels.scale(context, lines[i])),
        _marks(l10n, lines[i]),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: PercentPill(percent: lines[i].average),
        ),
      ],
      card: (context, i) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          _lead(context, lines[i]),
          MutedLine(ClassEvaluationLabels.scale(context, lines[i])),
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(child: _marks(l10n, lines[i])),
              PercentPill(percent: lines[i].average),
            ],
          ),
        ],
      ),
    );
  }

  Widget _lead(BuildContext context, EvaluationLine line) => SuiviLead(
    tile: EvaluationTypeTile(type: line.type),
    title: ClassEvaluationLabels.title(context, line),
    subtitle: SuiviLabels.date(context, line.date),
    pills: EvaluationStatePills(line: line, today: today),
  );

  Widget _marks(AppLocalizations l10n, EvaluationLine line) =>
      line.marks == 0 && ClassEvaluationLabels.daysFrom(today, line.date) >= 0
      ? MutedLine(l10n.crsEvExpected(students))
      : MarksGauge(entered: line.marks, expected: students);
}

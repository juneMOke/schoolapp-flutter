import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/evaluation_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les prochaines épreuves de tous les cours, la plus proche en premier.
class UpcomingEvaluations extends StatelessWidget {
  final List<UpcomingEvaluation> items;
  final int students;
  final DateTime today;
  final ValueChanged<UpcomingEvaluation> onOpen;

  const UpcomingEvaluations({
    super.key,
    required this.items,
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
      ],
      headers: [
        l10n.crsEvColEvaluation,
        l10n.crsEvColScale,
        l10n.crsEvColMarks,
      ],
      count: items.length,
      onOpen: (i) => onOpen(items[i]),
      cells: (context, i) => [
        _lead(context, l10n, items[i]),
        Text(ClassEvaluationLabels.scale(context, items[i].evaluation)),
        MutedLine(l10n.crsEvExpected(students)),
      ],
      card: (context, i) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          _lead(context, l10n, items[i]),
          MutedLine(
            '${ClassEvaluationLabels.scale(context, items[i].evaluation)} · '
            '${l10n.crsEvExpected(students)}',
          ),
        ],
      ),
    );
  }

  Widget _lead(
    BuildContext context,
    AppLocalizations l10n,
    UpcomingEvaluation item,
  ) => SuiviLead(
    tile: EvaluationTypeTile(type: item.evaluation.type),
    title: ClassEvaluationLabels.title(context, item.evaluation),
    subtitle: l10n.crsEvCourseDate(
      item.branch,
      SuiviLabels.date(context, item.evaluation.date),
    ),
    pills: EvaluationStatePills(line: item.evaluation, today: today),
  );
}

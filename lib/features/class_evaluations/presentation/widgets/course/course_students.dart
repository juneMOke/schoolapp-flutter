import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_rank_badge.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/course_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/list_choice.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

enum _Sort { flagged, ranking, name }

/// « Élèves » : les signalés, le classement, ou l'ordre alphabétique.
class CourseStudents extends StatefulWidget {
  final CourseEvaluations data;

  /// Montre la courbe de l'élève.
  final ValueChanged<String> onFollow;

  const CourseStudents({super.key, required this.data, required this.onFollow});

  @override
  State<CourseStudents> createState() => _CourseStudentsState();
}

class _CourseStudentsState extends State<CourseStudents> {
  late _Sort _sort = widget.data.students.any((s) => s.flagged)
      ? _Sort.flagged
      : _Sort.ranking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ranking = widget.data.ranking;
    final flagged = [
      for (final s in ranking)
        if (s.flagged) s,
    ];
    final shown = switch (_sort) {
      _Sort.flagged => flagged,
      _Sort.ranking => ranking,
      _Sort.name => widget.data.students,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        ListChoice<_Sort>(
          value: _sort,

          options: [
            (_Sort.flagged, l10n.oevSortFlagged(flagged.length)),
            (_Sort.ranking, l10n.crsEvRanking),
            (_Sort.name, l10n.crsEvAlphabetical),
          ],
          onChanged: (sort) => setState(() => _sort = sort),
        ),
        if (shown.isEmpty) ProgrammeEmptyLine(l10n.oevNobody),
        for (final (i, s) in shown.indexed) ...[
          if (i > 0) const Divider(height: 1, color: AppColors.border),
          _row(l10n, s),
        ],
      ],
    );
  }

  Widget _row(AppLocalizations l10n, CourseStudent s) => Row(
    spacing: AppSpacing.md,
    children: [
      SizedBox(
        width: AppDimensions.crsColNumber,
        child: Center(child: ResultsRankBadge(place: s.rank)),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.name, style: AppTypography.titleSmall),
            if (s.flagged)
              Text(
                ClassEvaluationLabels.reasons(
                  l10n,
                  reasons: s.reasons,
                  drop: s.drop,
                  absences: s.absences,
                ),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.warningInk,
                ),
              ),
          ],
        ),
      ),
      PercentPill(percent: s.percent),
      IconButton(
        tooltip: l10n.oevFollow(s.name),
        onPressed: () => widget.onFollow(s.id),
        icon: const Icon(Icons.show_chart_rounded),
        color: AppColors.bleuArdoise,
        constraints: const BoxConstraints.tightFor(
          width: AppDimensions.minTouchTarget,
          height: AppDimensions.minTouchTarget,
        ),
      ),
    ],
  );
}

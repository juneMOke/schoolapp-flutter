import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_state.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Des évaluations, une par ligne : barème, notes, moyenne, et le geste
/// attendu (« Noter », « Publier »).
class EvaluationsTable extends StatelessWidget {
  final List<CourseEvaluation> items;
  final DateTime today;

  /// Le cours à côté de la date ; inutile dans un cours ouvert.
  final bool withCourse;

  /// Ouvre l'évaluation, sur le geste attendu.
  final ValueChanged<CourseEvaluation> onOpen;
  final ValueChanged<int> onPreview;

  const EvaluationsTable({
    super.key,
    required this.items,
    required this.today,
    required this.onOpen,
    required this.onPreview,
    this.withCourse = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SuiviTable(
      widths: const [
        null,
        AppDimensions.crsColScale,
        AppDimensions.crsColMarks,
        AppDimensions.crsColAverage,
        AppDimensions.crsColActions,
      ],
      headers: [
        l10n.crsEvColEvaluation,
        l10n.crsEvColScale,
        l10n.crsEvColMarks,
        l10n.crsEvColAverage,
        l10n.crsEvColActions,
      ],
      count: items.length,
      onOpen: (i) => onOpen(items[i]),
      cells: (context, i) {
        final eval = items[i].eval;
        final gesture = _gesture(l10n, items[i]);
        return [
          _lead(context, l10n, items[i], scale: false),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.crsEvOutOf(SuiviLabels.points(context, eval.maxPoints)),
                style: AppTypography.bodyMedium,
              ),
              Text(
                l10n.crsEvWeight(eval.poids),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
          EvaluationMarksCell(eval: eval, today: today),
          EvaluationAverage(eval: eval),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: AppSpacing.xs,
            children: [
              if (gesture != null) Flexible(child: gesture),
              _eye(context, l10n, i),
            ],
          ),
        ];
      },
      card: (context, i) {
        final eval = items[i].eval;
        final gesture = _gesture(l10n, items[i]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            _lead(context, l10n, items[i], scale: true),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: EvaluationMarksCell(eval: eval, today: today),
                ),
                const SizedBox(width: AppSpacing.md),
                EvaluationAverage(eval: eval),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: AppSpacing.sm,
              children: [
                if (gesture != null) Expanded(child: gesture),
                _eye(context, l10n, i),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _lead(
    BuildContext context,
    AppLocalizations l10n,
    CourseEvaluation item, {
    required bool scale,
  }) {
    final eval = item.eval;
    var subtitle = SuiviLabels.date(context, eval.date);
    if (withCourse) {
      subtitle = l10n.crsEvCourseDate(
        SuiviLabels.course(l10n, item.course),
        subtitle,
      );
    }
    if (scale) {
      final max = SuiviLabels.points(context, eval.maxPoints);
      subtitle =
          '$subtitle · ${l10n.crsEvOutOf(max)} · '
          '${l10n.crsEvWeight(eval.poids)}';
    }
    return SuiviLead(
      tile: EvaluationTypeTile(type: eval.type),
      title: SuiviLabels.title(context, eval),
      subtitle: subtitle,
      pills: EvaluationStagePills(eval: eval, today: today),
    );
  }

  Widget? _gesture(AppLocalizations l10n, CourseEvaluation item) {
    if (!item.eval.isTodoOn(today)) return null;
    final publish = item.eval.stageOn(today) == EvaluationStage.toPublish;
    return KubaButton(
      label: publish ? l10n.crsEvPublish : l10n.crsEvGrade,
      icon: publish ? Icons.send_outlined : Icons.edit_outlined,
      tone: publish ? KubaButtonTone.primary : KubaButtonTone.secondary,
      squared: true,
      dense: true,
      onPressed: () => onOpen(item),
    );
  }

  Widget _eye(BuildContext context, AppLocalizations l10n, int i) =>
      EteeloRowEyeButton(
        tooltip: l10n.crsEvSee(SuiviLabels.title(context, items[i].eval)),
        onPressed: () => onPreview(i),
      );
}

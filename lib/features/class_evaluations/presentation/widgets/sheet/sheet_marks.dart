import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_sheet.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/evaluation_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/list_choice.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Notes » : tous les élèves ou ceux sous 50 %, et l'écart avec
/// l'évaluation notée précédente. Rien ne s'y modifie.
class SheetMarks extends StatefulWidget {
  final EvaluationSheet data;
  final DateTime today;

  const SheetMarks({super.key, required this.data, required this.today});

  @override
  State<SheetMarks> createState() => _SheetMarksState();
}

class _SheetMarksState extends State<SheetMarks> {
  bool _below = false;
  bool _byMark = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = widget.data;
    final low = [
      for (final s in data.students)
        if (s.percent case final p? when p < 50) s,
    ];
    final shown = [..._below ? low : data.students];
    if (_byMark) {
      shown.sort((a, b) => (b.percent ?? -1).compareTo(a.percent ?? -1));
    }
    final compared = data.comparedTo;
    return ResultsPanel(
      icon: Icons.edit_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: l10n.oevMarksTitle,
      subtitle: compared == null ? null : l10n.oevCompared(compared),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          ListChoice<bool>(
            value: _below,

            options: [
              (false, l10n.oevAll(data.students.length)),
              (true, l10n.oevBelow(low.length)),
            ],
            onChanged: (v) => setState(() => _below = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.oevByMark, style: AppTypography.bodyMedium),
            value: _byMark,
            onChanged: (v) => setState(() => _byMark = v),
          ),
          if (shown.isEmpty)
            ProgrammeEmptyLine(
              _below ? l10n.oevNobodyBelow : l10n.oevNoStudentTitle,
            ),
          for (final (i, s) in shown.indexed) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            _row(context, l10n, s),
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, AppLocalizations l10n, SheetStudent s) {
    final small = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    final points = s.points;
    final max = widget.data.line.maxPoints;
    final state = switch (s.status) {
      StatutNote.absentJustifie => l10n.oevExcused,
      StatutNote.absentNonJustifie => l10n.oevUnexcused,
      StatutNote.enAttente => l10n.oevPending,
      StatutNote.notee when points != null && max != null =>
        '${SuiviLabels.points(context, points)} / '
            '${SuiviLabels.points(context, max)}',
      _ => l10n.crsEvNotYet,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          NamedAvatar(id: s.id, name: s.name),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.name, style: AppTypography.titleSmall),
                Text(state, style: small),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: AppSpacing.xs,
            children: [
              PercentPill(percent: s.percent),
              if (s.delta case final delta?)
                Text(ClassEvaluationLabels.delta(l10n, delta), style: small),
            ],
          ),
        ],
      ),
    );
  }
}

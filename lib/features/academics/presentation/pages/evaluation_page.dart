import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_state.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_notation_view_model.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/eval_detail_args.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/pages/eval_flow_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une évaluation ouverte depuis Mes évaluations.
class EvaluationPage extends StatelessWidget {
  final CourseEvaluation item;
  final VoidCallback onBack;

  const EvaluationPage({super.key, required this.item, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (:course, :eval) = item;
    final vm = CoursNotationViewModel.fromDetail(
      course.detail,
      now: DateTime.now(),
    );
    final row = [
      for (final p in vm.periodes)
        for (final b in p.buckets) ...b.evaluations,
    ].where((e) => e.id == eval.id).firstOrNull;
    final period = course.periods
        .where((p) => p.evaluations.any((e) => e.id == eval.id))
        .firstOrNull;
    if (row == null) return const SizedBox.shrink();
    return EvalFlowPage(
      args: EvalDetailArgs(
        eval: row,
        brancheNom: course.branche,
        classroomName: course.className,
        rattachementLabel: period == null
            ? ''
            : SuiviLabels.period(l10n, period),
      ),
      onBack: onBack,
    );
  }
}

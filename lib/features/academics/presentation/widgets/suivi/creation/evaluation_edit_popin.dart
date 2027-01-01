import 'dart:async';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/update_evaluation_usecase.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_state.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/classes_choice.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/evaluation_wizard.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Date et barème » : l'épreuve déjà créée, reprise dans le même assistant.
/// Rend `true` une fois enregistrée.
class EvaluationEditPopin extends StatefulWidget {
  final CourseEvaluation item;
  final EvaluationSujet sujet;
  final DateTime today;
  final UpdateEvaluationUseCase update;
  final CourseDays days;
  final String Function() newId;

  const EvaluationEditPopin({
    super.key,
    required this.item,
    required this.sujet,
    required this.today,
    required this.update,
    required this.days,
    required this.newId,
  });

  @override
  State<EvaluationEditPopin> createState() => _EvaluationEditPopinState();
}

class _EvaluationEditPopinState extends State<EvaluationEditPopin> {
  late final EvaluationPlan _plan = EvaluationPlan.from(
    course: widget.item.course,
    eval: widget.item.eval,
    sujet: widget.sujet,
    today: widget.today,
    newId: widget.newId,
  );
  bool _busy = false;

  @override
  void dispose() {
    _plan.dispose();
    super.dispose();
  }

  /// Le sujet ne repart que s'il a changé.
  SujetChange? get _sujetChange {
    final maxPoints = _plan.maxPoints == widget.item.eval.maxPoints
        ? null
        : _plan.maxPoints;
    final changed =
        maxPoints != null ||
        _plan.sujet.isDirty ||
        _plan.cadre != widget.sujet.cadre.normalized();
    return changed
        ? (
            cadre: _plan.cadre,
            questions: _plan.sujet.questionValues,
            maxPoints: maxPoints,
          )
        : null;
  }

  Future<void> _save() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final failure = await widget.update.save(
      widget.item.eval.id,
      fiche: _plan.ficheOf(l10n),
      sujet: _sujetChange,
    );
    if (!mounted) return;
    if (failure != null) {
      setState(() => _busy = false);
      AppSnackBar.showError(context, l10n.crsEdGestureError);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EvaluationWizard(
      plan: _plan,
      title: l10n.crsEdEditTitle,
      days: widget.days,
      busy: _busy,
      actions: [
        KubaButton(
          label: l10n.crsEdSave,
          icon: Icons.check_rounded,
          busy: _busy,
          onPressed: () => unawaited(_save()),
        ),
      ],
    );
  }
}

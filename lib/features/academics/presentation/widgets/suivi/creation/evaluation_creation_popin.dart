import 'dart:async';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/create_evaluations_usecase.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/classes_choice.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/evaluation_wizard.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'assistant a créé : l'évaluation de chaque cours.
typedef CreatedEvaluations = ({
  List<CourseTracking> courses,
  List<String> ids,
  bool draft,
});

/// « Nouvelle évaluation », pour une ou plusieurs classes.
class EvaluationCreationPopin extends StatefulWidget {
  final CourseTracking course;
  final List<CourseTracking> all;
  final CoursePeriod? period;
  final DateTime today;
  final CreateEvaluationsUseCase create;
  final CourseDays days;
  final String Function() newId;

  const EvaluationCreationPopin({
    super.key,
    required this.course,
    required this.all,
    required this.today,
    required this.create,
    required this.days,
    required this.newId,
    this.period,
  });

  @override
  State<EvaluationCreationPopin> createState() =>
      _EvaluationCreationPopinState();
}

class _EvaluationCreationPopinState extends State<EvaluationCreationPopin> {
  late final EvaluationPlan _plan = EvaluationPlan(
    course: widget.course,
    all: widget.all,
    today: widget.today,
    newId: widget.newId,
    period: widget.period,
  );
  final Map<String, String> _created = {};
  final Set<String> _written = {};
  bool _busy = false;

  @override
  void dispose() {
    _plan.dispose();
    super.dispose();
  }

  Future<void> _create({required bool draft}) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final courses = _plan.chosen;
    setState(() => _busy = true);
    final failure = await widget.create(
      _plan.plan(l10n, draft: draft),
      cadre: _plan.cadre,
      questions: _plan.sujet.questionValues,
      created: _created,
      written: _written,
    );
    if (!mounted) return;
    if (failure != null) {
      setState(() => _busy = false);
      AppSnackBar.showError(context, l10n.evalCreateErrorToast);
      return;
    }
    Navigator.of(context).pop<CreatedEvaluations>((
      courses: courses,
      ids: [for (final c in courses) _created[c.coursId]!],
      draft: draft,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EvaluationWizard(
      plan: _plan,
      title: l10n.crsEvNew,
      days: widget.days,
      busy: _busy,
      actions: [
        KubaButton(
          label: l10n.crsNwKeepDraft,
          tone: KubaButtonTone.outline,
          onPressed: _busy ? null : () => unawaited(_create(draft: true)),
        ),
        KubaButton(
          label: l10n.crsNwAnnounce,
          icon: Icons.campaign_outlined,
          busy: _busy,
          onPressed: () => unawaited(_create(draft: false)),
        ),
      ],
    );
  }
}

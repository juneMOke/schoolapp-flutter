import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/create_evaluations_usecase.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/classes_choice.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/content_steps.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/creation_steps.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/review_step.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/test_step.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'assistant a créé : l'évaluation de chaque cours.
typedef CreatedEvaluations = ({
  List<CourseTracking> courses,
  List<String> ids,
  bool draft,
});

/// « Nouvelle évaluation » : Épreuve, Programme, Sujet, Vérification.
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
  int _step = 0;
  bool _forward = true;
  bool _showIssues = false;
  bool _busy = false;

  static const _last = 3;

  @override
  void dispose() {
    _plan.dispose();
    super.dispose();
  }

  void _go(int step) => setState(() {
    _forward = step > _step;
    _step = step;
  });

  void _next() {
    if (_step == 0 && !_plan.testReady) {
      setState(() => _showIssues = true);
      return;
    }
    _go(_step + 1);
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
    return ListenableBuilder(
      listenable: _plan,
      builder: (context, _) => KubaPopin(
        width: AppDimensions.crsCreationPopin,
        leading: EvaluationTypeTile(
          type: _plan.type,
          size: AppDimensions.crsTileHero,
        ),
        overtitle: l10n.crsEvCourseDate(
          widget.course.branche,
          widget.course.className,
        ),
        title: l10n.crsEvNew,
        head: [
          Text(
            _plan.titleOf(l10n, widget.course),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        ],
        locked: _busy,
        unsaved: _plan.isDirty && !_busy,
        bar: CreationSteps(
          labels: [
            l10n.crsEvTest,
            l10n.crsNwStepProgramme,
            l10n.crsEvSubject,
            l10n.crsNwStepReview,
          ],
          step: _step,
          onStep: _busy ? null : _go,
        ),
        // Une création commencée ne change plus : on la termine.
        body: AbsorbPointer(
          absorbing: _busy,
          child: EtStepSwitcher(
            stepKey: _step,
            forward: _forward,
            child: switch (_step) {
              0 => TestStep(
                plan: _plan,
                days: widget.days,
                showIssues: _showIssues,
              ),
              1 => ProgrammeStep(plan: _plan),
              2 => SubjectStep(plan: _plan),
              _ => ReviewStep(plan: _plan),
            },
          ),
        ),
        foot: _foot(context, l10n),
      ),
    );
  }

  Widget _foot(BuildContext context, AppLocalizations l10n) {
    final back = KubaButton(
      label: _step == 0 ? l10n.cancel : l10n.crsNwBack,
      tone: KubaButtonTone.outline,
      onPressed: _busy
          ? null
          : _step == 0
          ? () => unawaited(Navigator.of(context).maybePop())
          : () => _go(_step - 1),
    );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        back,
        if (_step < _last)
          KubaButton(label: l10n.crsNwContinue, onPressed: _next)
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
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
          ),
      ],
    );
  }
}

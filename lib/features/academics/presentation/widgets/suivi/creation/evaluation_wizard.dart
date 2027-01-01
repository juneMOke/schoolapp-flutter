import 'dart:async';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/classes_choice.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/content_steps.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/creation_steps.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/review_step.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/test_step.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre étapes d'une épreuve : Épreuve, Programme, Sujet, Vérification.
/// Les gestes de la dernière viennent de l'appelant.
class EvaluationWizard extends StatefulWidget {
  final EvaluationPlan plan;
  final String title;
  final CourseDays days;
  final bool busy;

  /// Un envoi resté sans réponse : on le renvoie tel quel, ou on ferme.
  final bool frozen;
  final List<Widget> actions;

  const EvaluationWizard({
    super.key,
    required this.plan,
    required this.title,
    required this.days,
    required this.busy,
    required this.actions,
    this.frozen = false,
  });

  @override
  State<EvaluationWizard> createState() => _EvaluationWizardState();
}

class _EvaluationWizardState extends State<EvaluationWizard> {
  int _step = 0;
  bool _forward = true;
  bool _showIssues = false;

  static const _last = 3;

  EvaluationPlan get _plan => widget.plan;

  void _go(int step) {
    // On ne quitte pas l'épreuve tant qu'il lui manque quelque chose.
    if (_step == 0 && step > 0 && !_plan.testReady) {
      setState(() => _showIssues = true);
      return;
    }
    setState(() {
      _forward = step > _step;
      _step = step;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final course = _plan.course;
    return ListenableBuilder(
      listenable: _plan,
      builder: (context, _) => KubaPopin(
        width: AppDimensions.crsCreationPopin,
        leading: EvaluationTypeTile(
          type: _plan.type,
          size: AppDimensions.crsTileHero,
        ),
        overtitle: l10n.crsEvCourseDate(course.branche, course.className),
        title: widget.title,
        head: [
          Text(
            _plan.titleOf(l10n, course),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        ],
        locked: widget.busy,
        unsaved: _plan.isDirty && !widget.busy,
        bar: CreationSteps(
          labels: [
            l10n.crsEvTest,
            l10n.crsNwStepProgramme,
            l10n.crsEvSubject,
            l10n.crsNwStepReview,
          ],
          step: _step,
          onStep: widget.busy ? null : _go,
          filled: {
            if (_plan.isEditing) ...[
              if (_plan.testReady) 0,
              if (_plan.chapters.isNotEmpty || _plan.cadre.programme.isNotEmpty)
                1,
              if (_plan.sujet.questions.isNotEmpty) 2,
            ],
          },
        ),
        // Un enregistrement commencé ne change plus : on le termine.
        body: AbsorbPointer(
          absorbing: widget.busy || widget.frozen,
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

  Widget _foot(BuildContext context, AppLocalizations l10n) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      KubaButton(
        label: _step == 0 ? l10n.cancel : l10n.crsNwBack,
        tone: KubaButtonTone.outline,
        onPressed: widget.busy
            ? null
            : _step == 0
            ? () => unawaited(Navigator.of(context).maybePop())
            : () => _go(_step - 1),
      ),
      if (_step < _last)
        KubaButton(label: l10n.crsNwContinue, onPressed: () => _go(_step + 1))
      else
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: widget.actions,
        ),
    ],
  );
}

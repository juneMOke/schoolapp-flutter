import 'dart:async';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/create_evaluations_usecase.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_state.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/classes_choice.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/creation_steps.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une évaluation donnée à une autre classe : son cours et son identifiant.
typedef GivenEvaluation = ({CourseTracking course, String id});

/// « Donner à une autre classe » : la même épreuve, avec sa propre copie du
/// sujet, créée en brouillon.
class GiveToClassPopin extends StatefulWidget {
  final CourseEvaluation item;

  /// Les classes qui peuvent la recevoir.
  final List<CourseTracking> targets;
  final EvaluationSujet sujet;
  final DateTime today;
  final CreateEvaluationsUseCase create;
  final CourseDays days;
  final String Function() newId;

  const GiveToClassPopin({
    super.key,
    required this.item,
    required this.targets,
    required this.sujet,
    required this.today,
    required this.create,
    required this.days,
    required this.newId,
  });

  @override
  State<GiveToClassPopin> createState() => _GiveToClassPopinState();
}

class _GiveToClassPopinState extends State<GiveToClassPopin> {
  /// Une épreuve en préparation par classe : en changer garde sa date.
  final Map<String, EvaluationPlan> _plans = {};
  final Map<String, String> _created = {};
  final Set<String> _written = {};
  late CourseTracking _target = widget.targets.first;
  bool _variant = false;
  bool _showIssues = false;
  bool _busy = false;

  EvaluationPlan get _plan => _plans.putIfAbsent(
    _target.coursId,
    () => EvaluationPlan.from(
      course: widget.item.course,
      eval: widget.item.eval,
      sujet: widget.sujet,
      today: widget.today,
      newId: widget.newId,
      target: _target,
    ),
  );

  @override
  void dispose() {
    for (final plan in _plans.values) {
      plan.dispose();
    }
    super.dispose();
  }

  bool get _canVary => widget.sujet.questions.length > 1;

  Future<void> _create() async {
    final plan = _plan;
    if (_busy) return;
    if (plan.issueOf(_target) != null || !plan.periodReady) {
      setState(() => _showIssues = true);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final source = widget.item.eval;
    final from = widget.item.course.coursId;
    final questions = widget.sujet.questions;
    setState(() => _busy = true);
    plan.variante = _variant;
    final failure = await widget.create(
      plan.plan(l10n, draft: true),
      cadre: plan.cadre,
      // Les questions tournent d'un cran : la deuxième ouvre la variante.
      questions: _variant ? [...questions.skip(1), questions.first] : questions,
      created: _created..[from] = source.id,
      written: _written..add(from),
    );
    if (!mounted) return;
    if (failure != null) {
      setState(() => _busy = false);
      AppSnackBar.showError(context, l10n.evalCreateErrorToast);
      return;
    }
    Navigator.of(
      context,
    ).pop<GivenEvaluation>((course: _target, id: _created[_target.coursId]!));
  }

  /// Une épreuve de cette classe vient déjà d'ici, ou porte le même nom.
  String? _twice(BuildContext context) {
    final source = widget.item.eval;
    final root = source.sourceEvaluationId ?? source.id;
    final title = SuiviLabels.title(context, source);
    for (final e in _target.evaluations) {
      final name = SuiviLabels.title(context, e);
      if (e.sourceEvaluationId == source.id ||
          e.sourceEvaluationId == root ||
          e.id == root ||
          name == title) {
        return name;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plan = _plan;
    return ListenableBuilder(
      listenable: plan,
      builder: (context, _) => KubaPopin(
        width: AppDimensions.crsGivePopin,
        leading: EvaluationTypeTile(
          type: widget.item.eval.type,
          size: AppDimensions.crsTileHero,
        ),
        overtitle: SuiviLabels.title(context, widget.item.eval),
        title: l10n.crsEdGive,
        locked: _busy,
        unsaved: plan.dateOf(_target) != null && !_busy,
        body: AbsorbPointer(absorbing: _busy, child: _body(l10n, plan)),
        foot: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            KubaButton(
              label: l10n.cancel,
              tone: KubaButtonTone.outline,
              onPressed: _busy
                  ? null
                  : () => unawaited(Navigator.of(context).maybePop()),
            ),
            KubaButton(
              label: l10n.crsEdGiveCreate,
              icon: Icons.check_rounded,
              busy: _busy,
              onPressed: () => unawaited(_create()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l10n, EvaluationPlan plan) {
    final twice = _twice(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        KubaPopinCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              CreationCardTitle(l10n.crsEdGiveClass),
              ClassPick(
                courses: widget.targets,
                selected: _target,
                plan: plan,
                days: widget.days,
                showIssues: _showIssues,
                onSelected: (c) => setState(() => _target = c),
              ),
              if (_showIssues && !plan.periodReady)
                CreationIssue(l10n.crsNwPeriodMissing),
            ],
          ),
        ),
        if (_canVary)
          KubaPopinCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.crsEdGiveVariant,
                style: AppTypography.titleSmall,
              ),
              subtitle: Text(
                l10n.crsEdGiveVariantHint,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              activeTrackColor: AppColors.vertSavane,
              value: _variant,
              onChanged: (v) => setState(() => _variant = v),
            ),
          ),
        if (twice != null)
          EteeloNotice.warning(l10n.crsEdGiveTwice(_target.className, twice)),
        Text(
          l10n.crsEdGiveDraft,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

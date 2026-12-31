import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_state.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_notation_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_facts.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Lit le sujet d'une évaluation sur la tablette.
typedef SujetReader =
    Future<Either<Failure, EvaluationSujet>> Function(String evaluationId);

/// L'aperçu d'une évaluation : ce qui reste à saisir, ses résultats, l'épreuve,
/// son sujet et ce que voient les parents.
class EvaluationPreviewPopin extends StatefulWidget {
  final List<CourseEvaluation> items;
  final int index;
  final DateTime today;
  final SujetReader readSujet;
  final ValueChanged<CourseEvaluation> onOpen;

  const EvaluationPreviewPopin({
    super.key,
    required this.items,
    required this.index,
    required this.today,
    required this.readSujet,
    required this.onOpen,
  });

  @override
  State<EvaluationPreviewPopin> createState() => _EvaluationPreviewPopinState();
}

class _EvaluationPreviewPopinState extends State<EvaluationPreviewPopin> {
  late int _index = widget.index;
  EvaluationSujet? _sujet;

  CourseEvaluation get _item => widget.items[_index];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _show(int index) {
    setState(() {
      _index = index;
      _sujet = null;
    });
    _load();
  }

  Future<void> _load() async {
    final id = _item.eval.id;
    final result = await widget.readSujet(id);
    if (!mounted || id != _item.eval.id) return;
    // Un sujet illisible se tait : l'évaluation ouverte dira l'erreur.
    result.fold((_) {}, (sujet) => setState(() => _sujet = sujet));
  }

  void _open() {
    final item = _item;
    Navigator.of(context).pop();
    widget.onOpen(item);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final eval = _item.eval;
    final duree = _sujet?.cadre.dureeMinutes ?? eval.dureeMinutes;
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: EvaluationTypeTile(
        type: eval.type,
        size: AppDimensions.crsTileHero,
      ),
      overtitle: l10n.crsEvCourseDate(
        typeEvaluationLabel(l10n, eval.type),
        SuiviLabels.course(l10n, _item.course),
      ),
      title: SuiviLabels.title(context, eval),
      head: [
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            EvaluationStagePills(eval: eval, today: widget.today),
            CoursHeroMeta(
              Icons.calendar_today_outlined,
              SuiviLabels.date(context, eval.date),
            ),
            if (duree != null)
              CoursHeroMeta(
                Icons.schedule_rounded,
                SuiviLabels.duration(l10n, duree),
              ),
          ],
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (eval.isTodoOn(widget.today)) _todo(l10n, eval),
          if (eval.marks.average != null)
            KubaPopinCard(
              child: EvaluationResults(
                marks: eval.marks,
                maxPoints: eval.maxPoints,
              ),
            ),
          KubaPopinCard(child: EvaluationFacts(item: _item)),
          KubaPopinCard(child: _subject(l10n)),
          KubaPopinCard(child: EvaluationVisibility(eval: eval)),
        ],
      ),
      foot: PopinPager(
        index: _index,
        count: widget.items.length,
        onIndex: _show,
        label: l10n.crsEvOpenOne,
        onOpen: _open,
      ),
    );
  }

  Widget _todo(AppLocalizations l10n, TrackedEvaluation eval) {
    final publish = eval.stageOn(widget.today) == EvaluationStage.toPublish;
    return PopinNotice(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  publish
                      ? l10n.crsEvAllEntered
                      : l10n.crsEvMissing(eval.marks.missing),
                  style: AppTypography.titleSmall,
                ),
                Text(
                  publish
                      ? l10n.crsEvAllEnteredHint
                      : l10n.crsEvAlready(
                          eval.marks.entered,
                          eval.marks.expected,
                        ),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.warningInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          KubaButton(
            label: publish ? l10n.crsEvPublish : l10n.crsEvGrade,
            icon: publish ? Icons.send_outlined : Icons.edit_outlined,
            tone: publish ? KubaButtonTone.primary : KubaButtonTone.secondary,
            squared: true,
            onPressed: _open,
          ),
        ],
      ),
    );
  }

  Widget _subject(AppLocalizations l10n) {
    final questions = _sujet?.questions ?? const [];
    final muted = AppTypography.bodyMedium.copyWith(
      color: AppColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        PopinCardTitle(
          icon: Icons.description_outlined,
          title: l10n.crsEvSubject,
          detail: _sujet == null ? null : l10n.crsEvQuestions(questions.length),
        ),
        if (_sujet != null && questions.isEmpty)
          Text(l10n.crsEvSubjectEmpty, style: muted),
        for (final (i, q) in questions.indexed)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Text(
                '${i + 1}.',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.bleuArdoise,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Expanded(child: Text(q.enonce, style: AppTypography.bodyMedium)),
              if (q.points case final points?)
                Text(
                  l10n.crsEvPoints(SuiviLabels.points(context, points)),
                  style: muted,
                ),
            ],
          ),
      ],
    );
  }
}

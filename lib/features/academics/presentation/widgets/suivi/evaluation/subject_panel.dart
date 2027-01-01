import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/sujet_question.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/remise_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_facts.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/sujet/sujet_question_tile.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le sujet en lecture : ses questions, et la réponse attendue sous l'œil de
/// chacune, cachée tant qu'on ne la demande pas.
class SubjectPanel extends StatefulWidget {
  final EvaluationSujet sujet;
  final double maxPoints;

  /// Les chapitres choisis : le programme tant que le sujet n'en écrit pas.
  final List<String> chapters;

  /// Nuls : le compte ne peut pas écrire.
  final VoidCallback? onEdit;
  final VoidCallback? onGive;

  const SubjectPanel({
    super.key,
    required this.sujet,
    required this.maxPoints,
    required this.chapters,
    required this.onEdit,
    required this.onGive,
  });

  @override
  State<SubjectPanel> createState() => _SubjectPanelState();
}

class _SubjectPanelState extends State<SubjectPanel> {
  final Set<String> _revealed = {};

  Iterable<String> get _answered => widget.sujet.questions
      .where((q) => q.reponseAttendue != null)
      .map((q) => q.id);

  bool get _allShown =>
      _answered.isNotEmpty && _answered.every(_revealed.contains);

  void _toggleAll() => setState(
    () => _allShown ? _revealed.clear() : _revealed.addAll(_answered),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sujet = widget.sujet;
    final empty = sujet.questions.isEmpty;
    return LayoutBuilder(
      builder: (context, box) {
        final beside = box.maxWidth >= AppDimensions.crsPanelActionsMin;
        final actions = _actions(l10n);
        return ResultsPanel(
          icon: Icons.description_outlined,
          tone: AppColors.bleuArdoise,
          toneSoft: AppColors.bleuArdoiseSoft,
          title: l10n.crsEvSubject,
          subtitle: empty
              ? l10n.crsEdToWrite
              : l10n.crsEdSubjectSummary(
                  l10n.crsEvQuestions(sujet.questions.length),
                  SuiviLabels.points(context, sujet.totalPoints),
                  SuiviLabels.points(context, widget.maxPoints),
                ),
          action: beside ? actions : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              if (!beside) actions,
              _cadre(l10n),
              if (empty) _empty(l10n) else _questions(context, l10n),
            ],
          ),
        );
      },
    );
  }

  Widget _actions(AppLocalizations l10n) {
    KubaButton button(String label, IconData icon, VoidCallback onPressed) =>
        KubaButton(
          label: label,
          icon: icon,
          tone: KubaButtonTone.outline,
          squared: true,
          dense: true,
          onPressed: onPressed,
        );
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (_answered.isNotEmpty)
          button(
            _allShown ? l10n.crsEdHideAnswers : l10n.crsEdShowAnswers,
            _allShown
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            _toggleAll,
          ),
        if (widget.onGive case final onGive?)
          button(l10n.crsEdGive, Icons.copy_rounded, onGive),
        if (widget.onEdit case final onEdit?)
          if (widget.sujet.questions.isNotEmpty)
            button(l10n.sujetEdit, Icons.edit_outlined, onEdit),
      ],
    );
  }

  Widget _cadre(AppLocalizations l10n) {
    final cadre = widget.sujet.cadre;
    final duree = cadre.dureeMinutes;
    final programme = cadre.programme.isEmpty
        ? widget.chapters
        : cadre.programme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.crsStat,
        borderRadius: AppRadius.brLg,
      ),
      child: FactGrid(
        facts: [
          (
            l10n.sujetDureeLabel,
            duree == null
                ? l10n.dureeUndefined
                : SuiviLabels.duration(l10n, duree),
          ),
          (
            l10n.crsEvFactProgramme,
            programme.isEmpty ? l10n.crsEvNoProgramme : programme.join(', '),
          ),
          if (cadre.consignes case final consignes?)
            (l10n.sujetConsignesLabel, consignes),
          if (cadre.remise case final remise?)
            (l10n.remiseSectionLabel, remiseSummary(l10n, remise)),
        ],
      ),
    );
  }

  Widget _empty(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
    child: Column(
      spacing: AppSpacing.lg,
      children: [
        Text(
          widget.onEdit == null
              ? l10n.crsEdNotWritten
              : l10n.sujetEmptyDescription,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (widget.onEdit != null)
          KubaButton(
            label: l10n.crsEdWriteSubject,
            icon: Icons.edit_outlined,
            onPressed: widget.onEdit,
          ),
      ],
    ),
  );

  Widget _questions(BuildContext context, AppLocalizations l10n) =>
      DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.brLg,
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, q) in widget.sujet.questions.indexed) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.border),
              _question(context, l10n, i + 1, q),
            ],
          ],
        ),
      );

  Widget _question(
    BuildContext context,
    AppLocalizations l10n,
    int number,
    SujetQuestion q,
  ) {
    final shown = _revealed.contains(q.id);
    final points = q.points;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Container(
            width: AppDimensions.crsStepDot,
            height: AppDimensions.crsStepDot,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.bleuProfond,
              borderRadius: AppRadius.brMd,
            ),
            child: Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.orDoux,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text(q.enonce, style: AppTypography.bodyLarge),
                if (points != null)
                  Text(
                    l10n.crsEdPoints(SuiviLabels.points(context, points)),
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (shown)
                  SujetAnswerBox(
                    child: Text(
                      q.reponseAttendue ?? l10n.crsEdNoAnswer,
                      style: AppTypography.bodyMedium,
                    ),
                  ),
              ],
            ),
          ),
          if (q.reponseAttendue != null)
            IconButton.outlined(
              tooltip: shown ? l10n.sujetHideAnswer : l10n.sujetRevealAnswer,
              isSelected: shown,
              onPressed: () => setState(
                () => shown ? _revealed.remove(q.id) : _revealed.add(q.id),
              ),
              style: IconButton.styleFrom(
                foregroundColor: AppColors.bleuArdoise,
                backgroundColor: AppColors.bleuArdoiseSoft,
                minimumSize: const Size.square(AppDimensions.minTouchTarget),
                side: const BorderSide(color: AppColors.border),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.brMd,
                ),
              ),
              icon: Icon(
                shown
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: AppDimensions.agendaActionIcon,
              ),
            ),
        ],
      ),
    );
  }
}

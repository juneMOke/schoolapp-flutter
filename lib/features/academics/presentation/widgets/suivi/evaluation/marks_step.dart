import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/helpers/support_contact.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_marks.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/saisie_notes_state.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/saisie_draft_controller.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/note_commentaire_action.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/depot/depots_section.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/states/eval_saisie_results_error_state.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/marks_panel.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_facts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'étape Notes : les résultats en direct, la saisie, les copies déposées.
class MarksStep extends StatelessWidget {
  final TrackedEvaluation eval;
  final DateTime today;
  final SaisieNotesState state;
  final SaisieDraftController draft;

  /// La grille est nominative : sans ce droit, elle reste fermée.
  final bool canRead;

  /// Le compte peut noter, et rien n'est en vol.
  final bool canWrite;
  final bool onlineHomework;
  final VoidCallback onRetry;
  final VoidCallback onReconnect;

  const MarksStep({
    super.key,
    required this.eval,
    required this.today,
    required this.state,
    required this.draft,
    required this.canRead,
    required this.canWrite,
    required this.onlineHomework,
    required this.onRetry,
    required this.onReconnect,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      switch (state.gridStatus) {
        _ when !canRead => EvalSaisieResultsErrorState(
          type: SaisieNotesErrorType.forbidden,
          onRetry: onRetry,
          onReconnect: onReconnect,
          onContactAdmin: contactSupport,
        ),
        SaisieNotesGridStatus.initial ||
        SaisieNotesGridStatus.loading => const EteeloListSkeleton(rowCount: 6),
        SaisieNotesGridStatus.loadError => EvalSaisieResultsErrorState(
          type: state.gridErrorType,
          onRetry: onRetry,
          onReconnect: onReconnect,
          onContactAdmin: contactSupport,
        ),
        SaisieNotesGridStatus.loaded => _grid(context),
      },
      if (canRead && onlineHomework) DepotsSection(evaluationId: eval.id),
    ],
  );

  Widget _grid(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (state.rows.isEmpty) {
      return EteeloEmptyResult(
        label: l10n.crsEdNoStudentTitle,
        description: l10n.crsEdNoStudentHint,
        medallionIcon: Icons.groups_outlined,
      );
    }
    final published = eval.publications.notes;
    final open = eval.canGradeOn(today);
    final toRetype = state.rows.where((row) => row.note.toRetype).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        if (!open && eval.rejectionCode == null)
          EteeloNotice.warning(
            l10n.crsEdNotYet(SuiviLabels.date(context, eval.date)),
          ),
        if (toRetype > 0) EteeloNotice.error(l10n.crsEdMarksToRetype(toRetype)),
        ListenableBuilder(
          listenable: draft,
          builder: (context, _) {
            final live = _live();
            if (live.average == null) return const SizedBox.shrink();
            return Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: AppRadius.brCard,
                border: Border.all(color: AppColors.border),
              ),
              child: EvaluationResults(marks: live, maxPoints: draft.maxPoints),
            );
          },
        ),
        MarksPanel(
          students: [for (final row in state.rows) row.note],
          draft: draft,
          subtitle: published == null
              ? l10n.crsNwReviewStudents(state.rows.length)
              : l10n.crsEdMarksPublished(
                  SuiviLabels.date(context, published.publishedAt.toLocal()),
                ),
          enabled: open && canWrite,
          onComment: canWrite && open
              ? (student) => openNoteCommentaire(
                  context,
                  evaluationId: eval.id,
                  student: student,
                )
              : null,
        ),
      ],
    );
  }

  /// Les résultats de ce qui est à l'écran, enregistré ou non.
  EvaluationMarks _live() => EvaluationMarks.of(
    [
      for (final id in draft.order)
        (
          studentId: id,
          statut: draft.statutFor(id),
          points: draft.pointsFor(id),
        ),
    ],
    students: draft.order.toSet(),
    maxPoints: draft.maxPoints,
  );
}

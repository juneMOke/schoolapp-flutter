import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_step.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_publication.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/publication/publication_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/publication_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/evaluation_gestures.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/publication_panel.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le geste que l'évaluation attend, et « Date et barème » tant qu'elle peut
/// changer.
class EvaluationActions extends StatelessWidget {
  final EvaluationGestures gestures;
  final EvaluationStep step;
  final EvaluationSujet sujet;

  /// Le sujet est en cours de rédaction.
  final bool writing;
  final bool canWrite;
  final ValueChanged<EvaluationStep> onStep;
  final VoidCallback onWrite;

  const EvaluationActions({
    super.key,
    required this.gestures,
    required this.step,
    required this.sujet,
    required this.writing,
    required this.canWrite,
    required this.onStep,
    required this.onWrite,
  });

  TrackedEvaluation get eval => gestures.item.eval;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stage = eval.stageOn(gestures.today);
    final main = _mainAction(context, l10n, stage);
    // Le sujet en rédaction porte la durée, le barème et le programme : les
    // changer ailleurs serait défait par son enregistrement.
    final editable =
        canWrite &&
        !writing &&
        !eval.isLocked &&
        stage != EvaluationStage.refused &&
        (stage == EvaluationStage.draft || eval.daysFrom(gestures.today) >= 0);
    if (main == null && !editable) return const SizedBox.shrink();
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (editable)
          SessionWriteGate(
            child: KubaButton(
              label: l10n.crsEdDateScale,
              icon: Icons.event_outlined,
              tone: KubaButtonTone.secondary,
              onPressed: () => unawaited(gestures.edit(context, sujet)),
            ),
          ),
        ?main,
      ],
    );
  }

  Widget? _mainAction(
    BuildContext context,
    AppLocalizations l10n,
    EvaluationStage stage,
  ) {
    Widget button(String label, IconData icon, VoidCallback onPressed) =>
        SessionWriteGate(
          child: KubaButton(label: label, icon: icon, onPressed: onPressed),
        );
    if (stage == EvaluationStage.toPublish) {
      if (!PermissionGate.allowsAccess(context, kEvaluationPublishAccess)) {
        return null;
      }
      return button(l10n.publicationPublishNotes, Icons.send_rounded, () {
        // Une note encore en route : l'étape Publication dit ce qu'on attend.
        final waiting =
            publicationPendingReason(
              l10n,
              context.read<PublicationBloc>().state.context,
            ) !=
            null;
        waiting
            ? onStep(EvaluationStep.publication)
            : unawaited(
                publishToParents(context, gestures.item, PublicationKind.notes),
              );
      });
    }
    if (!canWrite) return null;
    if (step != EvaluationStep.notes &&
        !eval.marks.isComplete &&
        eval.canGradeOn(gestures.today)) {
      return button(
        l10n.crsEdEnterMarks,
        Icons.edit_outlined,
        () => onStep(EvaluationStep.notes),
      );
    }
    if (sujet.questions.isEmpty && eval.marks.entered == 0) {
      return writing
          ? null
          : button(l10n.crsEdWriteSubject, Icons.edit_note_rounded, onWrite);
    }
    return stage == EvaluationStage.draft
        ? button(
            l10n.crsNwAnnounce,
            Icons.campaign_outlined,
            () => unawaited(gestures.announce(context)),
          )
        : null;
  }
}

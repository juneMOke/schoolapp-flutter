import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/navigation/discard_changes_confirmation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/eval_detail/eval_detail_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/eval_detail/eval_detail_event.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/eval_detail/eval_detail_state.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/publication/publication_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/sujet_draft_controller.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/sujet_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La rédaction du sujet : le brouillon, son enregistrement et son issue.
mixin SubjectWriting<T extends StatefulWidget> on State<T> {
  /// Le sujet en cours de rédaction ; nul en lecture. Changer d'étape le
  /// garde.
  SujetDraftController? subject;

  TrackedEvaluation get evaluation;
  String Function() get newId;

  /// Le sujet vient de s'écrire sur la tablette.
  void onSubjectSaved();

  @override
  void dispose() {
    subject?.dispose();
    super.dispose();
  }

  void startSubject(EvaluationSujet sujet) {
    if (subject != null) return;
    setState(
      () => subject = SujetDraftController(
        initial: sujet,
        maxPoints: evaluation.maxPoints,
        newId: newId,
      ),
    );
  }

  Future<void> closeSubject() async {
    if (subject?.isDirty ?? false) {
      if (!await confirmDiscardChanges(context) || !mounted) return;
    }
    _dropSubject();
  }

  void _dropSubject() {
    final draft = subject;
    setState(() => subject = null);
    WidgetsBinding.instance.addPostFrameCallback((_) => draft?.dispose());
  }

  void saveSubject() {
    final draft = subject;
    if (draft == null) return;
    // Le serveur refuse de vider un sujet publié : on le dit avant.
    final published = context
        .read<PublicationBloc>()
        .state
        .context
        .publications;
    if (draft.questions.isEmpty &&
        (published.sujet != null || published.corrige != null)) {
      AppSnackBar.showError(
        context,
        AppLocalizations.of(context)!.sujetRejectedEmptyPublished,
      );
      return;
    }
    context.read<EvalDetailBloc>().add(
      EvalDetailSujetSaveRequested(
        evaluationId: evaluation.id,
        cadre: draft.cadre,
        questions: draft.questionValues,
        maxPoints: draft.adjustedMax,
      ),
    );
  }

  void onSubjectState(BuildContext context, EvalDetailState state) {
    final l10n = AppLocalizations.of(context)!;
    switch (state.sujetSave) {
      case SujetSaveStatus.saved:
        final draft = subject;
        if (draft == null) return;
        AppSnackBar.showSuccess(
          context,
          l10n.sujetSavedToast(
            sujetSummary(
              l10n,
              questionCount: state.sujet.questions.length,
              bareme: draft.bareme,
            ),
          ),
        );
        _dropSubject();
        onSubjectSaved();
      case SujetSaveStatus.resent:
        AppSnackBar.showSuccess(context, l10n.sujetResentToast);
        onSubjectSaved();
      case SujetSaveStatus.failed:
        AppSnackBar.showError(context, l10n.sujetSaveError);
      case SujetSaveStatus.idle || SujetSaveStatus.saving:
        break;
    }
  }
}

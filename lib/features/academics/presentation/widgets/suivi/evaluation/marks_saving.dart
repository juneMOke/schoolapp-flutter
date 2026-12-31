import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_reason_dialog.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/saisie_notes_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/saisie_notes_event.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/saisie_notes_state.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/saisie_draft_controller.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'enregistrement des notes d'une évaluation : le brouillon de l'écran, le
/// lot en vol, et le motif quand on corrige ce que les parents ont déjà vu.
mixin MarksSaving<T extends StatefulWidget> on State<T> {
  final SaisieDraftController marks = SaisieDraftController();
  bool marksSaving = false;
  Set<String> _batch = {};

  TrackedEvaluation get evaluation;

  /// Les notes viennent de s'écrire sur la tablette.
  void onMarksSaved();

  @override
  void dispose() {
    marks.dispose();
    super.dispose();
  }

  void loadMarks() => context.read<SaisieNotesBloc>().add(
    NotesElevesLoaded(
      evaluationId: evaluation.id,
      maxPoints: evaluation.maxPoints,
    ),
  );

  Future<void> saveMarks() async {
    final ids = marks.savableDirtyIds.where((id) => id.isNotEmpty).toList();
    if (ids.isEmpty || marksSaving) return;
    String? reason;
    if (evaluation.publications.notes != null) {
      final corrected = ids.where(marks.isCorrectionFor).length;
      if (corrected > 0) {
        reason = await _askReason(corrected);
        if (reason == null || !mounted) return;
      }
    }
    setState(() {
      marksSaving = true;
      _batch = ids.toSet();
    });
    final bloc = context.read<SaisieNotesBloc>();
    for (final id in ids) {
      bloc.add(
        NoteSaisie(
          evaluationId: evaluation.id,
          studentId: id,
          statut: marks.statutFor(id),
          pointsObtenus: marks.pointsFor(id),
          motif: marks.isCorrectionFor(id) ? reason : null,
        ),
      );
    }
  }

  static const _reasonMaxLength = 500;

  Future<String?> _askReason(int count) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloReasonDialog.show(
      context,
      EteeloReasonDialog(
        title: l10n.crsEdReasonTitle(count),
        confirmLabel: l10n.crsEdCorrect,
        cancelLabel: l10n.cancel,
        fieldLabel: l10n.crsEdReasonLabel,
        requiredError: l10n.crsEdReasonError,
        hint: l10n.crsEdReasonHint,
        helper: l10n.crsEdReasonHelper,
        maxLength: _reasonMaxLength,
      ),
    );
  }

  void onMarksState(BuildContext context, SaisieNotesState state) {
    if (state.gridStatus != SaisieNotesGridStatus.loaded) return;
    // Une relecture (maximum changé) garde ce qui est en train d'être saisi.
    if (!marksSaving) {
      marks.dirty
          ? marks.setMaxPoints(state.maxPoints)
          : marks.initialize(state.rows, state.maxPoints);
      return;
    }
    // Le lot est fini quand CHAQUE ligne a son issue : une ligne encore au
    // repos n'a pas commencé.
    final done = _batch.every((id) {
      final status = state.rowFor(id)?.saveStatus;
      return status == RowSaveStatus.saved || status == RowSaveStatus.error;
    });
    if (done) _finish(state);
  }

  void _finish(SaisieNotesState state) {
    final l10n = AppLocalizations.of(context)!;
    final saved = _batch
        .where((id) => state.rowFor(id)?.saveStatus == RowSaveStatus.saved)
        .toList();
    final failed = saved.length < _batch.length;
    marks.commitSaved(saved, state.rows);
    setState(() {
      marksSaving = false;
      _batch = {};
    });
    failed
        ? AppSnackBar.showError(context, l10n.evalSaveErrorToast)
        : AppSnackBar.showSuccess(
            context,
            l10n.evalSaveSuccessToast(
              marks.countOf(StatutNote.notee),
              marks.enAttenteCount,
            ),
          );
    if (saved.isNotEmpty) onMarksSaved();
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_selection_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/documents/first_enrollment_documents.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_highlight.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_rights.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_row_text.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/fe_discard_draft_dialog.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_row_actions.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/selection/first_enrollment_selection_bar.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_candidate.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_target.dart';
import 'package:school_app_flutter/features/enrollment_suspension/presentation/suspension_flow.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes de la liste (I10-I12) selon les droits (U7) et le réseau :
/// ceux d'une ligne et ceux de la sélection. L'impression et les exports
/// n'existent qu'en ligne ; la désactivation passe par l'outbox (U5).
class FirstEnrollmentGestures {
  final BuildContext context;
  final FirstEnrollmentRights rights;
  final bool online;
  final ValueChanged<FirstEnrollmentRow> onOpen;
  final FirstEnrollmentHighlight highlight;

  /// Efface un brouillon (R15) : `EnrollmentDraftDiscarder.discard`.
  final FeDiscardDraft discardDraft;

  const FirstEnrollmentGestures(
    this.context, {
    required this.rights,
    required this.online,
    required this.onOpen,
    required this.highlight,
    required this.discardDraft,
  });

  String? get _yearId =>
      context.read<AcademicYearContextBloc>().state.context?.academicYear.id;

  FeRowCallbacks get row => FeRowCallbacks(
    onOpen: onOpen,
    onPrint: rights.canPrint ? _printOne : null,
    onDeactivate: rights.canSuspend ? (r) => deactivate([r]) : null,
    // Supprimer un brouillon : le même droit que le reprendre (R15, U7).
    onDiscard: rights.canEnroll ? discard : null,
    canResume: rights.canEnroll,
    online: online,
  );

  /// R15 · I16 : la fenêtre efface le brouillon ; puis la ligne glisse hors
  /// de la liste relue (Q16), les compteurs suivent, et le message tombe en
  /// bas (M9).
  Future<void> discard(FirstEnrollmentRow row) async {
    if (!row.isDiscardable) return;
    final l10n = AppLocalizations.of(context)!;
    final list = context.read<FirstEnrollmentListCubit>();
    final done = await FeDiscardDraftDialog.show(
      context,
      row: row,
      discard: discardDraft,
    );
    if (done == FeDiscardResult.kept || !context.mounted) return;
    final animate = resultsMotion(context);
    await list.refresh(
      beforeSwap: (next) {
        final shown = list.state.view?.shownIds ?? const <String>{};
        final left = {
          row.enrollmentId,
        }.intersection(shown).difference(next.shownIds);
        return highlight.leave(left, animate: animate);
      },
    );
    if (!context.mounted) return;
    if (done == FeDiscardResult.gone) {
      AppSnackBar.showInfo(context, l10n.feDiscardDraftGone);
      return;
    }
    AppSnackBar.showSuccess(
      context,
      l10n.feDiscardDraftDone(feStudentName(row)),
    );
  }

  void _printOne(FirstEnrollmentRow row) {
    final year = _yearId;
    if (year != null) FirstEnrollmentDocuments(context).printOne(row, year);
  }

  /// La barre de la sélection, ses gestes grisés avec leur raison.
  FirstEnrollmentSelectionBar bar(List<FirstEnrollmentRow> selected) {
    final l10n = AppLocalizations.of(context)!;
    final docs = FirstEnrollmentDocuments(context);
    final printable = selected.where((r) => r.isPrintable).length;
    final sort = context.read<FirstEnrollmentListCubit>().state.query.sort;
    String? reason(int count, int max, String tooMany) => !online
        ? l10n.feNeedsNetwork
        : count > max
        ? tooMany
        : null;
    final printReason = reason(
      printable,
      AppConstants.enrollmentSheetsMax,
      l10n.feSheetsTooMany,
    );
    final excelReason = reason(
      selected.length,
      AppConstants.firstEnrollmentSelectionExportMax,
      l10n.feSelectionExportTooMany,
    );
    return FirstEnrollmentSelectionBar(
      count: selected.length,
      deactivatable: selected.where((r) => r.isSuspendable).length,
      print: rights.canPrint
          ? FeSelectionGesture(
              () => docs.printSheets(selected, sort),
              enabled: printReason == null,
              reason: printReason,
            )
          : null,
      excel: FeSelectionGesture(
        () => docs.exportSelection(selected, sort),
        enabled: excelReason == null,
        reason: excelReason,
      ),
      deactivate: rights.canSuspend
          ? FeSelectionGesture(() => deactivate(selected))
          : null,
      onCancel: context.read<FirstEnrollmentSelectionCubit>().clear,
    );
  }

  /// Désactive ceux qui ne le sont pas déjà (A7), à la date de la tablette ;
  /// puis la sélection se vide, la liste se relit : les lignes qui en
  /// sortent glissent d'abord hors d'elle, les autres s'éclairent en rouge
  /// (M7, Q12).
  Future<void> deactivate(List<FirstEnrollmentRow> rows) async {
    final year = _yearId;
    final l10n = AppLocalizations.of(context)!;
    final targets = [
      for (final r in rows)
        if (r.isSuspendable) r,
    ];
    if (year == null || targets.isEmpty) return;
    final selection = context.read<FirstEnrollmentSelectionCubit>();
    final list = context.read<FirstEnrollmentListCubit>();
    final done = await SuspensionFlow.suspend(context, [
      for (final r in targets)
        SuspensionCandidate(
          target: SuspensionTarget(
            enrollmentId: r.enrollmentId,
            studentId: r.studentId,
            academicYearId: year,
          ),
          lastName: r.lastName,
          middleName: r.surname,
          firstName: r.firstName,
          classLabel: FirstEnrollmentRowText.classroom(r, l10n),
        ),
    ], doneDuration: AppMotion.noticeHold);
    // La page a pu se fermer pendant la boîte ou la relecture.
    if (done == 0 || !context.mounted) return;
    selection.clear();
    final ids = {for (final r in targets) r.enrollmentId};
    final animate = resultsMotion(context);
    var left = <String>{};
    await list.refresh(
      beforeSwap: (next) {
        final shown = list.state.view?.shownIds ?? const <String>{};
        left = ids.intersection(shown).difference(next.shownIds);
        return highlight.leave(left, animate: animate);
      },
    );
    if (!context.mounted) return;
    highlight.light(ids.difference(left), color: AppColors.error);
  }
}

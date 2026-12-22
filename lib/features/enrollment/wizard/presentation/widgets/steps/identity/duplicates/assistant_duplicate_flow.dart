import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/navigation/assistant_dossier_entry.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_source.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_identity_key.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_duplicate_port.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_launch.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/pages/assistant_exit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_step_hooks.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/duplicates/assistant_duplicate_decision.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/duplicates/assistant_duplicate_dialog.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// En quittant l'écran 1 (R5, R6) : la sonde locale, la fenêtre, puis le
/// geste choisi. Rend `true` pour passer à l'écran 2. Hors ligne ou en
/// échec, la sonde ne trouve rien et la saisie passe (Q21).
abstract final class AssistantDuplicateFlow {
  static Future<bool> run(
    BuildContext context,
    AssistantCubit cubit,
    AssistantStepHooks hooks,
  ) async {
    final s = cubit.state;
    final id = s.form.identity;
    final signature = _signatureOf(id);
    if (hooks.notDuplicates.contains(signature)) {
      // L'identité a pu changer puis revenir : le drapeau est reposé.
      await cubit.confirmNotDuplicate();
      return true;
    }
    final port = hooks.duplicatePort();
    final dismissed = s.returning.dismissed;
    final all = await port.find(
      typed: assistantTypedIdentity(id),
      studentId: s.studentId,
      enrollmentId: s.enrollmentId,
      academicYearId: s.academicYearId,
    );
    // L'élève écarté dans l'encadré en ligne ne revient pas dans la fenêtre.
    final found = [
      for (final c in all)
        if (!dismissed.contains(c.studentId)) c,
    ];
    if (found.isEmpty) return true;
    if (!context.mounted) return false;
    final decision = await AssistantDuplicateDialog.show(
      context,
      candidates: found,
      typed: id,
      typedName: [
        id.lastName,
        id.surname,
        id.firstName,
      ].where((p) => p.trim().isNotEmpty).join(' '),
      onCorrect: (c, fixed) async {
        final enrollmentId = c.enrollmentId;
        if (enrollmentId == null) return false;
        return port.correct(
          enrollmentId: enrollmentId,
          lastName: fixed.lastName,
          surname: fixed.surname,
          firstName: fixed.firstName,
          dateOfBirth: fixed.dateOfBirth,
          gender: fixed.gender,
        );
      },
    );
    if (!context.mounted) return false;
    switch (decision) {
      case DuplicateBack():
        return false;
      case DuplicateNotSame():
        hooks.notDuplicates.add(signature);
        await cubit.confirmNotDuplicate();
        return true;
      case DuplicateItsThem(:final candidate):
        return _itsThem(context, cubit, hooks, candidate);
    }
  }

  static Future<bool> _itsThem(
    BuildContext context,
    AssistantCubit cubit,
    AssistantStepHooks hooks,
    EnrollmentDuplicateCandidate c,
  ) async {
    final enrollmentId = c.enrollmentId;
    // L'an dernier : la voie de « Déjà chez nous ».
    if (c.source == EnrollmentDuplicateSource.previousYearCohort ||
        enrollmentId == null) {
      return cubit.attachCohortStudent(c.studentId);
    }
    // Désactivé cette année : « Rattacher à son dossier » (R7).
    if (c.suspendedAt != null) {
      return cubit.attachSuspendedStudent(
        studentId: c.studentId,
        enrollmentId: enrollmentId,
        lastName: c.identity.lastName,
        surname: c.identity.surname,
        firstName: c.identity.firstName,
      );
    }
    // Inscrit ou brouillon : la saisie en cours est le même élève, elle part
    // — et on le dit, elle ne disparaît pas en silence.
    await cubit.flush();
    await hooks.discarder().discard(cubit.state.enrollmentId);
    if (!context.mounted) return false;
    final l10n = AppLocalizations.of(context)!;
    AppSnackBar.showInfo(
      context,
      (c.details?.isDraft ?? false)
          ? l10n.asstDupTypedDroppedDraft
          : l10n.asstDupTypedDroppedEnrolled,
    );
    final isDraft = c.details?.isDraft ?? false;
    AssistantExit(context).goTo(
      isDraft
          ? AssistantLaunch(
              resumeEnrollmentId: enrollmentId,
            ).toLocation(AppRoutesNames.premiereInscriptionAssistant)
          : AssistantDossierEntry.location(enrollmentId),
    );
    return false;
  }

  static String _signatureOf(AssistantIdentity id) => [
    EnrollmentIdentityKey.of(id.lastName),
    EnrollmentIdentityKey.of(id.surname),
    EnrollmentIdentityKey.of(id.firstName),
    id.dateOfBirth ?? '',
  ].join('|');
}

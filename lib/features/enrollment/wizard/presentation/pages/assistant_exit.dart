import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_draft_discarder.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_discard_dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_preview.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_preview_texts.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_save_text.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_step_meta.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';
import 'package:school_app_flutter/core/components/status/save_state_indicator.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_leave_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_address.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_list_launch.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// La sortie de l'assistant (R16, I11) : rien saisi ou déjà confirmé →
/// fermeture directe ; sinon la fenêtre dit si le brouillon est gardé, en
/// cours d'enregistrement ou perdu.
class AssistantExit {
  final BuildContext context;
  bool _leaving = false;

  /// R18 : l'abandon du brouillon, résolu au premier usage.
  final EnrollmentDraftDiscarder Function() discarder;

  AssistantExit(this.context, {EnrollmentDraftDiscarder Function()? discarder})
    : discarder = discarder ?? (() => getIt<EnrollmentDraftDiscarder>());

  bool hasWork(AssistantState s) =>
      !_leaving && s.phase != AssistantPhase.confirmed && !s.form.isBlank;

  /// ←, ×, « Annuler », Échap.
  Future<void> request(AssistantCubit cubit) async {
    if (cubit.state.phase == AssistantPhase.confirming) return;
    if (hasWork(cubit.state) && !await confirm(cubit)) return;
    if (cubit.state.phase == AssistantPhase.confirmed) {
      leaveConfirmed(cubit.state);
      return;
    }
    leave();
  }

  /// La question, posée aussi par la garde de route (Précédent du
  /// navigateur). Rend `true` pour quitter.
  Future<bool> confirm(AssistantCubit cubit) async {
    final s = cubit.state;
    final tone = s.saveState == SaveState.saving
        ? AssistantLeaveTone.saving
        : s.draftExists && !s.saveFailed
        ? AssistantLeaveTone.kept
        : AssistantLeaveTone.lost;
    final choice = await AssistantLeaveDialog.show(
      context,
      tone: tone,
      summary: _summary(s),
      saveFailed: s.saveFailed,
      lost: tone == AssistantLeaveTone.lost
          ? _lost(AppLocalizations.of(context)!, s.form)
          : const [],
    );
    if (choice == AssistantLeaveChoice.discard) {
      if (!context.mounted) return false;
      return _discard(cubit);
    }
    final leave = choice == AssistantLeaveChoice.leave;
    if (leave && tone != AssistantLeaveTone.lost) {
      // Ce qui attendait la pause part maintenant : rien ne se perd.
      await cubit.flush();
    }
    return leave;
  }

  /// I12 · corbeille, ou « Supprimer la saisie » de la fenêtre de sortie
  /// (R17, R18) : la confirmation, puis l'effacement et le retour à la liste.
  Future<void> discard(AssistantCubit cubit) async {
    if (cubit.state.phase != AssistantPhase.editing) return;
    if (await _discard(cubit)) leave();
  }

  /// La carte du dossier quitté ou supprimé : initiales, nom, l'écran où
  /// l'on s'est arrêté (« 1 sur 6 »).
  AssistantLeaveSummary _summary(AssistantState s) {
    final l10n = AppLocalizations.of(context)!;
    final texts = AssistantPreviewTexts(
      l10n,
      s,
      AssistantPreview.of(
        form: s.form,
        guardians: s.guardians,
        guardiansValid: s.guardiansValid,
      ),
    );
    return AssistantLeaveSummary(
      initials: texts.initials,
      name: texts.displayName,
      detail: l10n.asstLeaveSummary(
        texts.levelName ?? l10n.asstPreviewClassToChoose,
        s.current.number,
        AssistantScreen.values.length,
        s.current.label(l10n).toLowerCase(),
      ),
      savedAt: assistantHhmm(s.savedAt),
    );
  }

  Future<bool> _discard(AssistantCubit cubit) async {
    final l10n = AppLocalizations.of(context)!;
    if (!await AssistantDiscardDialog.show(
      context,
      eyebrow: l10n.asstModeNew,
      summary: _summary(cubit.state),
    )) {
      return false;
    }
    final ok = await cubit.discardWith(
      (id) async =>
          (await discarder().discard(id)).fold((_) => false, (_) => true),
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(l10n.asstDiscardFailed)));
    }
    return ok;
  }

  /// Ferme l'assistant sans question (après confirmation, ou décidé).
  void leave() => goTo(AppRoutesNames.premiereInscription);

  /// I19 · R17 (liste v2.2, Q19) : après une inscription **confirmée**, la
  /// liste s'ouvre sur « Tous les élèves », filtrée sur la classe (niveau)
  /// de l'élève, triée par nom, et le dit une fois. Sans classe connue : la
  /// liste nue, comme avant.
  void leaveConfirmed(AssistantState s) {
    final target = s.form.target;
    final levelId = target.levelId;
    String? levelName;
    for (final group in s.structure) {
      for (final level in group.levels) {
        if (level.id == levelId) levelName = level.name;
      }
    }
    if (levelId == null || levelId.isEmpty || levelName == null) {
      leave();
      return;
    }
    EnrollmentListLaunch.maybe?.requestFirstEnrollmentArrival(
      FirstEnrollmentArrival(
        levelName: levelName,
        enrollmentId: s.enrollmentId.isEmpty ? null : s.enrollmentId,
      ),
    );
    goTo(
      FirstEnrollmentAddress.afterConfirmation(
        levelId: levelId,
        cycleId: target.levelGroupId,
      ),
    );
  }

  /// Quitte vers [location] (gestes de l'écran de fin), sans question.
  void goTo(String location, {Object? extra}) {
    if (!context.mounted) return;
    _leaving = true;
    RouteExitGuard.release(context);
    context.go(location, extra: extra);
  }

  static List<String> _lost(AppLocalizations l10n, AssistantForm form) {
    final id = form.identity;
    return [
      for (final (word, value) in [
        (l10n.asstMissingLastName, id.lastName),
        (l10n.asstMissingSurname, id.surname),
        (l10n.asstMissingFirstName, id.firstName),
        (l10n.asstMissingBirthPlace, id.birthPlace),
      ])
        if (value.trim().isNotEmpty) '$word ${value.trim()}',
      if (id.dateOfBirth != null) l10n.asstMissingDateOfBirth,
      if (!form.address.isBlank) l10n.asstStepAddress.toLowerCase(),
      if (!form.previousYear.isBlank) l10n.asstMissingPreviousYear,
    ];
  }
}

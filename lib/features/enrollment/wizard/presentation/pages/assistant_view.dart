import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/success/assistant_same_class_banner.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/components/status/save_state_indicator.dart';
import 'package:school_app_flutter/core/components/wizard/wizard_icon_stepper.dart';
import 'package:school_app_flutter/core/components/wizard/wizard_step_progression.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/enrollment_journey_app_bar.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_preview.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/enrollment_fee_summary.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_launch.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/pages/assistant_exit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/pages/assistant_success_view.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_preview_panel.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_preview_texts.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_footer.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_issue_banner.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_layout.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_save_text.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_step_meta.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_step_body.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_step_hooks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'assistant monté : barre sombre, disposition, sortie gardée (R16).
class AssistantView extends StatefulWidget {
  final AssistantLaunch launch;

  const AssistantView({super.key, required this.launch});

  @override
  State<AssistantView> createState() => _AssistantViewState();
}

class _AssistantViewState extends State<AssistantView> {
  late final AssistantExit _exit = AssistantExit(context);
  final _hooks = AssistantStepHooks();
  bool _advancing = false;

  /// « Continuer » / « Passer » : l'étape montée a le premier mot (fiche
  /// tuteur à enregistrer, sonde de doublon) ; son refus garde l'étape.
  Future<void> _next(AssistantCubit cubit) async {
    // Un seul passage à la fois : un double tap pendant la sonde de doublon
    // ouvrirait deux fenêtres et sauterait une étape.
    if (_advancing) return;
    _advancing = true;
    try {
      final ok = await _hooks.beforeNext();
      if (!mounted) return;
      if (ok) cubit.next();
    } finally {
      _advancing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AssistantCubit>();
    return RouteExitGuard(
      isBusy: () => cubit.state.phase == AssistantPhase.confirming,
      hasUnsavedWork: () => _exit.hasWork(cubit.state),
      confirmExit: () => _exit.confirm(cubit),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              _exit.request(cubit),
        },
        child: Focus(
          autofocus: true,
          child: BlocBuilder<AssistantCubit, AssistantState>(
            builder: (context, state) => state.phase == AssistantPhase.confirmed
                ? AssistantSuccessView(
                    onExit: () => _exit.leaveConfirmed(state),
                    onGo: _exit.goTo,
                  )
                : _scaffold(context, state),
          ),
        ),
      ),
    );
  }

  Widget _scaffold(BuildContext context, AssistantState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<AssistantCubit>();
    final mode = AssistantLayoutMode.of(MediaQuery.sizeOf(context));
    final summary = state.form.target.isComplete && state.tariffs != null
        ? EnrollmentFeeSummary.of(
            tariffs: state.tariffs!,
            schoolLevelId: state.form.target.levelId!,
          )
        : null;
    final texts = AssistantPreviewTexts(
      l10n,
      state,
      AssistantPreview.of(
        form: state.form,
        guardians: state.guardians,
        guardiansValid: state.guardiansValid,
        yearTotal: summary?.yearTotal ?? const [],
      ),
    );
    final long = assistantSaveText(l10n, state, short: false);
    final short = assistantSaveText(l10n, state, short: true);
    bool canOpen(AssistantStep s) =>
        AssistantScreen.of(s).index <= state.maxReached;
    final primary = state.current == AssistantScreen.review
        ? AssistantPrimary.confirm
        : cubit.isSkippable
        ? AssistantPrimary.skip
        : AssistantPrimary.next;
    final issue = state.confirmFailed
        ? l10n.asstErrorConfirm
        : state.issues.isEmpty && !state.blockedByConfirm
        ? null
        : assistantIssueMessage(
            l10n,
            state.issues,
            blockedByConfirm: state.blockedByConfirm,
          );
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: EnrollmentJourneyAppBar(
        modeLabel: state.resumed || state.draftExists && widget.launch.isResume
            ? l10n.asstModeDraft
            : l10n.asstModeNew,
        studentDisplayName: texts.displayName,
        currentStep: state.current.index,
        totalSteps: AssistantScreen.values.length,
        showStepIndicator: false,
        patterned: true,
        onExitRequested: () => _exit.request(cubit),
        action: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!mode.compact)
              SaveStateIndicator(
                state: long.state,
                text: long.text,
                onDark: true,
              ),
            // I12 (R18) : la corbeille ; inactive pendant la confirmation
            // (Q17).
            if (_exit.hasWork(state))
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.md),
                child: JourneyBarAction(
                  tooltip: l10n.asstDiscard,
                  onPressed: state.phase == AssistantPhase.editing
                      ? () => _exit.discard(cubit)
                      : null,
                  icon: Icons.delete_outline_rounded,
                ),
              ),
          ],
        ),
      ),
      body: state.phase == AssistantPhase.loading
          ? const SizedBox.shrink()
          : state.phase == AssistantPhase.loadFailed
          ? EteeloErrorResult(
              type: EteeloErrorType.server,
              fullWidthCard: false,
              title: l10n.asstLoadFailed,
              message: l10n.asstLoadFailedHint,
              primaryAction: EteeloButton.primary(
                label: l10n.asstClose,
                onPressed: () => _exit.leave(),
                fullWidth: false,
              ),
            )
          : AssistantLayout(
              mode: mode,
              step: state.current,
              stepper: WizardIconStepper(
                compact: mode.compact || mode.low,
                progression: WizardStepProgression(
                  stepCount: AssistantScreen.values.length,
                  currentStep: state.current.index,
                  maxStep: state.maxReached,
                  doneSteps: state.passed,
                ),
                // Q17 : pendant « Confirmation… », la frise ne mène nulle
                // part (× et Précédent sont déjà retenus).
                onStepTap: (i) => state.phase == AssistantPhase.confirming
                    ? null
                    : cubit.goTo(AssistantScreen.values[i]),
                items: [
                  for (final s in AssistantScreen.values)
                    WizardIconStepItem(
                      label: s.label(l10n),
                      icon: s.icon,
                      tone: s.tone,
                      hint: s.optional ? l10n.asstOptional : null,
                      semanticsLabel: l10n.asstStepSemantics(
                        s.number,
                        s.label(l10n),
                        s == state.current
                            ? l10n.asstStepStatusCurrent
                            : state.passed.contains(s.index)
                            ? l10n.asstStepStatusDone
                            : s.index <= state.maxReached
                            ? l10n.asstStepStatusOpen
                            : l10n.asstStepStatusLocked,
                      ),
                    ),
                ],
              ),
              stepBody: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // I12 : « Inscrire un élève dans la même classe ».
                  if (widget.launch.sameAsName case final name?
                      when state.current == AssistantScreen.identity)
                    AssistantSameClassBanner(
                      text: l10n.asstSameClassBanner(
                        name,
                        widget.launch.sameAsLevel ?? '',
                      ),
                      bold: [name, widget.launch.sameAsLevel ?? ''],
                    ),
                  AssistantStepBody(screen: state.current, hooks: _hooks),
                ],
              ),
              issueBanner: issue == null
                  ? null
                  : AssistantIssueBanner(
                      message: issue,
                      attempt: state.attempt,
                    ),
              sidePreview: AssistantPreviewPanel(
                texts: texts,
                canOpen: canOpen,
                onOpen: cubit.goToSection,
                saveState: SaveStateIndicator(
                  state: long.state,
                  text: long.text,
                  onDark: true,
                  maxLines: 3,
                ),
              ),
              bannerPreview: AssistantPreviewBanner(
                texts: texts,
                canOpen: canOpen,
                onOpen: cubit.goToSection,
              ),
              footer: AssistantFooter(
                compact: mode.compact,
                isFirst: state.current.index == 0,
                primary: primary,
                confirming: state.phase == AssistantPhase.confirming,
                onBack: () => state.current.index == 0
                    ? _exit.request(cubit)
                    : cubit.previous(),
                onPrimary: () => primary == AssistantPrimary.confirm
                    ? cubit.confirm()
                    : _next(cubit),
                saveState: mode.compact
                    ? SaveStateIndicator(state: short.state, text: short.text)
                    : null,
              ),
            ),
    );
  }
}

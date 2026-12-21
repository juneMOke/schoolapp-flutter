import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/success/assistant_done_leave.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_launch.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/navigation/assistant_dossier_entry.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/success/assistant_class_dialog.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/pages/assistant_success_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/documents/first_enrollment_documents.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/enrollment_journey_app_bar.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_preview.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/pages/assistant_success_parts.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/success/assistant_done_action.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_preview_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// L'écran de fin (R15, D6) : nom, matricule, classe, phrase de statut, les
/// quatre gestes et « Retour à la liste ». Quitter n'y pose plus de question.
class AssistantSuccessView extends StatelessWidget {
  final VoidCallback onExit;
  final void Function(String location, {Object? extra}) onGo;

  const AssistantSuccessView({
    super.key,
    required this.onExit,
    required this.onGo,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<AssistantCubit, AssistantState>(
      builder: (context, state) {
        final preview = AssistantPreview.of(
          form: state.form,
          guardians: state.guardians,
          guardiansValid: state.guardiansValid,
        );
        final texts = AssistantPreviewTexts(l10n, state, preview);
        final synced = state.matriculeStatus == MatriculeStatus.assigned;
        final levelId = state.form.target.levelId;
        final yearId = state.academicYearId;
        final levelGroupId = state.form.target.levelGroupId;
        String fresh(AssistantLaunch l) =>
            l.toLocation(AppRoutesNames.premiereInscriptionAssistant);
        String session() => '${DateTime.now().millisecondsSinceEpoch}';
        // M13 : l'écran de fin part, puis l'assistant vierge s'ouvre.
        Future<void> restart(AssistantLaunch launch) async {
          await AssistantDoneLeave.play(context);
          if (context.mounted) onGo(fresh(launch));
        }

        // v2.2 : la carte « Encaisser » revient en vague 2 (Finances v2),
        // en tête de cette liste.
        final actions = [
          AssistantDoneAction(
            icon: Icons.description_outlined,
            title: l10n.asstDoneOpen,
            hint: preview.gaps.isEmpty
                ? l10n.asstDoneOpenHint
                : l10n.asstDoneOpenHintToComplete,
            primary: true,
            window: true,
            onTap: () =>
                AssistantDossierEntry.openOver(context, state.enrollmentId),
          ),
          AssistantDoneAction(
            icon: Icons.print_outlined,
            title: l10n.asstDonePrint,
            hint: synced ? l10n.asstDonePrintHint : l10n.asstDonePrintWaiting,
            window: true,
            // La fiche est composée par le serveur : il doit connaître le
            // dossier (matricule reçu).
            onTap: !synced || yearId == null
                ? null
                : () => FirstEnrollmentDocuments(context).printSheet(
                    enrollmentId: state.enrollmentId,
                    studentId: state.studentId,
                    academicYearId: yearId,
                  ),
          ),
          AssistantDoneAction(
            icon: Icons.groups_outlined,
            title: l10n.asstDoneSeeClass,
            hint: [
              texts.levelName,
              state.academicYearName,
            ].whereType<String>().join(' · '),
            window: true,
            onTap: levelId == null
                ? null
                : () => AssistantClassDialog.show(
                    context,
                    title: [
                      texts.levelName,
                      state.academicYearName,
                    ].whereType<String>().join(' · '),
                    newStudentId: state.studentId,
                    newStudentName: texts.displayName,
                    load: context.read<AssistantCubit>().classmates,
                  ),
          ),
        ];
        final after = [
          AssistantDoneAction(
            icon: Icons.group_add_outlined,
            title: l10n.asstDoneSameClass,
            hint: texts.levelName == null
                ? l10n.asstDoneSameClassHint
                : l10n.asstDoneSameClassChosen(texts.levelName!),
            onward: true,
            onTap: levelId == null
                ? null
                : () => restart(
                    AssistantLaunch(
                      sameLevelGroupId: levelGroupId,
                      sameLevelId: levelId,
                      sameAsName: texts.displayName,
                      sameAsLevel: texts.levelName,
                      session: session(),
                    ),
                  ),
          ),
          AssistantDoneAction(
            icon: Icons.person_add_alt_outlined,
            title: l10n.asstDoneNew,
            hint: l10n.asstDoneNewHint,
            onward: true,
            onTap: () => restart(AssistantLaunch(session: session())),
          ),
        ];
        return Scaffold(
          backgroundColor: AppColors.surfaceAlt,
          appBar: EnrollmentJourneyAppBar(
            modeLabel: l10n.asstModeConfirmed,
            studentDisplayName: texts.displayName,
            currentStep: AssistantScreen.review.index,
            totalSteps: AssistantScreen.values.length,
            showStepIndicator: false,
            onExitRequested: onExit,
          ),
          body: AssistantDoneAnnouncer(
            message: l10n.asstDoneAnnounce(
              texts.displayName,
              state.matricule ?? l10n.asstDoneMatriculeAtSync,
            ),
            child: AssistantDoneLeave(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Center(
                  child: WizardFieldsGridScope(
                    threeColumnMin: AppBreakpoints.asstDoneThreeColMin,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppDimensions.asstCardMaxWidth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AssistantDoneHero(
                            name: texts.displayName,
                            matricule: state.matricule,
                            matriculeStatus: state.matriculeStatus,
                            level: [
                              texts.levelName,
                              state.academicYearName,
                            ].whereType<String>().join(' · '),
                            status: [
                              preview.gaps.isEmpty
                                  ? l10n.asstDoneComplete
                                  : l10n.asstDoneToComplete(texts.gapList()),
                              // R5 : un geste de réactivation qui n'a pas pu
                              // s'écrire se refait depuis le dossier.
                              if (state.returning.attached != null &&
                                  state.returning.failure != null)
                                l10n.asstReturningReactivationFailed,
                            ].join(' '),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          WizardFieldsGrid(
                            maxColumns: 3,
                            fields: [
                              for (final (i, a) in actions.indexed)
                                WizardGridField(
                                  AssistantRise(
                                    delay:
                                        AppMotion.doneActions +
                                        AppMotion.stagger * i,
                                    child: a,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AssistantRise(
                            delay:
                                AppMotion.doneActions +
                                AppMotion.stagger * actions.length,
                            child: AssistantDoneAfterHeading(
                              label: l10n.asstDoneAfter,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          WizardFieldsGrid(
                            maxColumns: 3,
                            fields: [
                              for (final (i, a) in after.indexed)
                                WizardGridField(
                                  AssistantRise(
                                    delay:
                                        AppMotion.doneActions +
                                        AppMotion.stagger *
                                            (actions.length + 1 + i),
                                    child: a,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Center(
                            child: TextButton(
                              onPressed: onExit,
                              style: TextButton.styleFrom(
                                minimumSize: const Size(
                                  0,
                                  AppDimensions.minTouchTarget,
                                ),
                              ),
                              child: Text(
                                l10n.asstDoneBack,
                                style: AppTypography.labelLarge.copyWith(
                                  color: AppColors.bleuProfond,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

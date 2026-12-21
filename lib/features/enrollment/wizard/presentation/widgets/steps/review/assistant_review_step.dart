import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_hover_card.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_summary/summary_utils.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_preview.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_preview_texts.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_step_meta.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_date_field.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/review/assistant_review_card.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/review/assistant_review_fees_strip.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/review/assistant_review_grid.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 8 · Vérifier (R14) : le bandeau « à compléter », une carte par
/// étape (« Modifier » / « Compléter »), le rappel des frais.
class AssistantReviewStep extends StatelessWidget {
  const AssistantReviewStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<AssistantCubit>();
    return BlocBuilder<AssistantCubit, AssistantState>(
      builder: (context, state) {
        final preview = AssistantPreview.of(
          form: state.form,
          guardians: state.guardians,
          guardiansValid: state.guardiansValid,
        );
        final texts = AssistantPreviewTexts(l10n, state, preview);
        final gaps = preview.gaps;
        final f = state.form;
        final id = f.identity;
        final group = state.structure
            .where((g) => g.group.id == f.target.levelGroupId)
            .firstOrNull;
        AssistantReviewCard card(
          AssistantStep step,
          List<String> lines, {
          bool toComplete = false,
          bool strong = false,
          String? title,
          List<String?> leads = const [],
        }) => AssistantReviewCard(
          leads: leads,
          step: step,
          title: title ?? step.label(l10n),
          lines: lines.isEmpty ? [_capitalized(l10n.asstPreviewLater)] : lines,
          toComplete: toComplete,
          strongFirst: strong,
          onEdit: () => cubit.goToSection(step),
        );
        final cards = [
          card(
            AssistantStep.identity,
            [
              texts.displayName,
              l10n.asstReviewBornGender(
                id.gender ?? '',
                id.dateOfBirth == null
                    ? l10n.asstReviewNone
                    : AssistantDateField.display(id.dateOfBirth!),
                id.birthPlace,
                id.nationality ?? '',
              ),
              // R5 : le dossier rattaché, et ce que la confirmation en fera.
              if (state.returning.attached case final a?)
                a.path == ReturnPath.reactivate
                    ? l10n.asstReviewAttachedReactivate
                    : l10n.asstReviewAttachedReenroll,
            ],
            toComplete: gaps.contains(DossierGap.firstName),
            strong: true,
          ),
          card(
            AssistantStep.address,
            [
              [
                f.address.municipality,
                f.address.neighborhood,
                f.address.city,
              ].whereType<String>().where((p) => p.isNotEmpty).join(' · '),
            ].where((l) => l.isNotEmpty).toList(),
            toComplete: gaps.contains(DossierGap.address),
          ),
          card(
            AssistantStep.previousYear,
            switch (f.previousYear.schooling) {
              PreviousSchooling.firstSchool => [l10n.asstPreviewFirstSchool],
              PreviousSchooling.elsewhere || PreviousSchooling.ourSchool => [
                [
                  f.previousYear.schoolName,
                  f.previousYear.levelName,
                  f.previousYear.academicYear,
                ].whereType<String>().where((p) => p.isNotEmpty).join(' · '),
              ].where((l) => l.isNotEmpty).toList(),
              PreviousSchooling.unknown => const [],
            },
            toComplete: gaps.contains(DossierGap.previousYear),
          ),
          card(
            AssistantStep.target,
            [
              [
                '',
                group?.group.name,
                state.academicYearName,
              ].whereType<String>().join(' · '),
            ],
            leads: [texts.levelName],
          ),
          // Q20 : Pièces jointes puis Tuteurs, l'ordre des écrans.
          card(AssistantStep.attachments, switch (state.docsTally) {
            null => [l10n.asstReviewDocuments(state.attachmentCount)],
            final t => [
              l10n.asstReviewBirthLine(
                t.birthCertificate
                    ? l10n.asstReviewBirthReceived
                    : l10n.asstDocsToBring.toLowerCase(),
              ),
              if (t.reportsTotal > 0)
                l10n.asstReviewReportsLine(t.reportsFilled, t.reportsTotal),
            ],
          }, title: l10n.asstReviewAttachmentsTitle),
          card(
            AssistantStep.guardians,
            state.guardians.isEmpty
                ? [l10n.asstReviewNoGuardian]
                : [
                    for (final g in state.guardians)
                      [
                        '',
                        EnrollmentSummaryUtils.relationshipLabel(
                          RelationshipType.fromString(
                            g.relationshipType.apiValue,
                          ),
                          l10n,
                        ),
                        if (g.phoneNumber?.isNotEmpty ?? false) g.phoneNumber!,
                      ].join(' · '),
                  ],
            leads: [
              for (final g in state.guardians)
                [
                  g.lastName,
                  g.surname,
                  g.firstName,
                ].whereType<String>().where((p) => p.isNotEmpty).join(' '),
            ],
            toComplete: gaps.contains(DossierGap.guardian),
          ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (gaps.isNotEmpty) ...[
              _ToComplete(list: texts.gapList()),
              const SizedBox(height: AppSpacing.md),
            ],
            AssistantReviewGrid(
              cards: [
                // M7 : les cartes montent en cascade (0, 50, 100 … ms).
                for (final (i, c) in cards.indexed)
                  AssistantRise(
                    delay: AppMotion.reviewStagger * i,
                    child: AssistantHoverCard(child: c),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AssistantReviewFeesStrip(
              state: state,
              onDetail: () => cubit.goToSection(AssistantStep.fees),
            ),
          ],
        );
      },
    );
  }
}

class _ToComplete extends StatelessWidget {
  final String list;

  const _ToComplete({required this.list});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.orDoux.withValues(alpha: 0.14),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.orDoux.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: AppDimensions.asstStepGlyph,
            color: AppColors.asstStepTarget,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${l10n.asstReviewToCompleteLabel} ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: l10n.asstReviewToCompleteRest(list)),
                ],
              ),
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// « à compléter plus tard » en tête de carte : « À compléter plus tard ».
String _capitalized(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

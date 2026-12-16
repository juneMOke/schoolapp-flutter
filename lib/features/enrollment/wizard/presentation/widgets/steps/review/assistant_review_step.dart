import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_preview.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/enrollment_fee_summary.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_preview_texts.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_step_meta.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_date_field.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/fees/assistant_fee_cards.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/review/assistant_review_card.dart';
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
        }) => AssistantReviewCard(
          step: step,
          title: title ?? step.label(l10n),
          lines: lines.isEmpty ? [l10n.asstPreviewLater] : lines,
          toComplete: toComplete,
          strongFirst: strong,
          onEdit: () => cubit.goTo(step),
        );
        final cards = [
          card(
            AssistantStep.identity,
            [
              texts.displayName,
              l10n.asstReviewBorn(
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
              PreviousSchooling.elsewhere => [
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
          card(AssistantStep.target, [
            [
              texts.levelName,
              group?.group.name,
              state.academicYearName,
            ].whereType<String>().join(' · '),
          ], strong: true),
          card(
            AssistantStep.guardians,
            state.guardians.isEmpty
                ? [l10n.asstReviewNoGuardian]
                : [
                    for (final g in state.guardians)
                      [g.lastName, g.firstName, g.phoneNumber]
                          .whereType<String>()
                          .where((p) => p.isNotEmpty)
                          .join(' · '),
                  ],
            toComplete: gaps.contains(DossierGap.guardian),
          ),
          card(AssistantStep.attachments, [
            l10n.asstReviewDocuments(state.attachmentCount),
          ], title: l10n.asstReviewAttachmentsTitle),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (gaps.isNotEmpty) ...[
              _ToComplete(list: texts.gapList()),
              const SizedBox(height: AppSpacing.md),
            ],
            WizardFieldsGrid(
              maxColumns: 2,
              fields: [for (final c in cards) WizardGridField(c)],
            ),
            const SizedBox(height: AppSpacing.md),
            _FeesStrip(
              state: state,
              onDetail: () => cubit.goTo(AssistantStep.fees),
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

class _FeesStrip extends StatelessWidget {
  final AssistantState state;
  final VoidCallback onDetail;

  const _FeesStrip({required this.state, required this.onDetail});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final levelId = state.form.target.levelId;
    if (levelId == null || state.tariffs == null) {
      return const SizedBox.shrink();
    }
    final summary = EnrollmentFeeSummary.of(
      tariffs: state.tariffs!,
      schoolLevelId: levelId,
    );
    if (summary.isEmpty) return const SizedBox.shrink();
    final cycle = state.structure
        .where((g) => g.group.id == state.form.target.levelGroupId)
        .firstOrNull
        ?.group
        .name;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.orDoux.withValues(alpha: 0.10),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.orDoux.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.payments_outlined,
            size: AppDimensions.asstStepGlyph,
            color: AppColors.asstStepFees,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.asstReviewFees(
                summary.dueAtEnrollment.isEmpty
                    ? l10n.asstReviewNone
                    : formatMoneys(summary.dueAtEnrollment),
                formatMoneys(summary.yearTotal),
                (cycle ?? '').toLowerCase(),
              ),
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          TextButton(onPressed: onDetail, child: Text(l10n.asstFeesDetail)),
        ],
      ),
    );
  }
}

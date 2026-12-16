import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/enrollment_fee_summary.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 4 · Classe demandée (obligatoire, R9) : la proposition d'après
/// l'an dernier, l'année (fixée par le contexte), le cycle et la classe, et
/// le rappel du barème de la classe choisie.
class AssistantTargetStep extends StatelessWidget {
  /// Réactivation (R5) : l'élève reprend sa classe de cette année.
  final bool frozen;

  const AssistantTargetStep({super.key, this.frozen = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<AssistantCubit>();
    return BlocBuilder<AssistantCubit, AssistantState>(
      buildWhen: (a, b) =>
          a.form.target != b.form.target ||
          a.form.previousYear != b.form.previousYear ||
          a.tariffs != b.tariffs ||
          a.issues != b.issues ||
          a.attempt != b.attempt,
      builder: (context, state) {
        final t = state.form.target;
        final proposal = state.proposal;
        final group = state.structure
            .where((g) => g.group.id == t.levelGroupId)
            .firstOrNull;
        final level = group?.levels.where((l) => l.id == t.levelId).firstOrNull;
        final yearName = state.academicYearName ?? '';
        final missing = state.issues.contains(AssistantIssue.target);
        void set(AssistantTarget next) => cubit.updateTarget(next);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (frozen)
              _Note(icon: Icons.lock_outline, text: l10n.asstTargetFrozen)
            else if (proposal != null) ...[
              _Note(
                icon: Icons.auto_awesome_outlined,
                text: l10n.asstTargetProposal(
                  state.form.previousYear.levelName ?? '',
                  proposal.level.name,
                ),
                action: t.levelId == proposal.level.id
                    ? null
                    : TextButton(
                        onPressed: cubit.restoreProposal,
                        child: Text(l10n.asstTargetRestore),
                      ),
              ),
            ],
            if (frozen || proposal != null)
              const SizedBox(height: AppSpacing.lg),
            // M6 : la carte de la classe tremble avec le bandeau.
            AssistantShake(
              trigger: missing ? state.attempt : null,
              child: WizardFieldsGrid(
                fields: [
                  WizardGridField(
                    EteeloSelectInput<String>(
                      label: l10n.asstTargetYear,
                      value: state.academicYearId,
                      enabled: false,
                      items: [
                        if (state.academicYearId != null)
                          EteeloSelectItem(
                            value: state.academicYearId!,
                            label: yearName,
                          ),
                      ],
                      onChanged: (_) {},
                    ),
                  ),
                  WizardGridField(
                    EteeloSelectInput<String>(
                      label: l10n.asstTargetCycle,
                      required: true,
                      enabled: !frozen,
                      value: group?.group.id,
                      errorText: missing && group == null
                          ? l10n.asstErrorTarget
                          : null,
                      items: [
                        for (final g in state.structure)
                          EteeloSelectItem(
                            value: g.group.id,
                            label: g.group.name,
                          ),
                      ],
                      onChanged: (id) => set(
                        AssistantTarget(
                          academicYearId: t.academicYearId,
                          levelGroupId: id,
                          manual: true,
                        ),
                      ),
                    ),
                  ),
                  WizardGridField(
                    EteeloSelectInput<String>(
                      label: l10n.asstTargetLevel,
                      required: true,
                      enabled: !frozen && group != null,
                      placeholder: group == null
                          ? l10n.asstTargetChooseCycleFirst
                          : null,
                      value: level?.id,
                      errorText: missing && group != null && level == null
                          ? l10n.asstErrorTarget
                          : null,
                      items: [
                        for (final l in group?.levels ?? const [])
                          EteeloSelectItem(value: l.id, label: l.name),
                      ],
                      onChanged: (id) => set(
                        AssistantTarget(
                          academicYearId: t.academicYearId,
                          levelGroupId: t.levelGroupId,
                          levelId: id,
                          manual: true,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (group != null && level != null) ...[
              const SizedBox(height: AppSpacing.lg),
              // M7 : le résumé remonte à chaque changement de classe.
              AssistantRise(
                key: ValueKey(level.id),
                child: _Recap(
                  title: '${level.name} · ${group.group.name}',
                  subtitle: _recapLine(l10n, state, yearName, group.group.name),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  static String _recapLine(
    AppLocalizations l10n,
    AssistantState state,
    String year,
    String cycle,
  ) {
    final tariffs = state.tariffs;
    final levelId = state.form.target.levelId;
    if (tariffs == null || levelId == null) return year;
    final total = EnrollmentFeeSummary.of(
      tariffs: tariffs,
      schoolLevelId: levelId,
    ).yearTotal;
    return total.isEmpty
        ? l10n.asstTargetRecapNoFees(year)
        : l10n.asstTargetRecap(
            year,
            cycle.toLowerCase(),
            total.map(MoneyFormat.format).join(' + '),
          );
  }
}

class _Note extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;

  const _Note({required this.icon, required this.text, this.action});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      color: AppColors.orDoux.withValues(alpha: 0.14),
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.orDoux.withValues(alpha: 0.5)),
    ),
    child: Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        Icon(
          icon,
          size: AppDimensions.asstStepGlyph,
          color: AppColors.asstStepTarget,
        ),
        Text(
          text,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        ?action,
      ],
    ),
  );
}

class _Recap extends StatelessWidget {
  final String title;
  final String subtitle;

  const _Recap({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.bleuArdoise.withValues(alpha: 0.08),
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.bleuArdoise.withValues(alpha: 0.3)),
    ),
    child: Row(
      children: [
        Container(
          width: AppDimensions.asstStepDotCompact,
          height: AppDimensions.asstStepDotCompact,
          decoration: const BoxDecoration(
            color: AppColors.bleuArdoise,
            borderRadius: AppRadius.brMd,
          ),
          child: const Icon(
            Icons.school_outlined,
            size: AppDimensions.asstStepGlyphCompact,
            color: AppColors.textOnDark,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

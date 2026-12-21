import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/reenrollment_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/cohort_search.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_date_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Un nouveau clic sur le choix retenu l'annule. » · « Effacer ce choix ».
class AssistantClearChoice extends StatelessWidget {
  final VoidCallback onClear;

  const AssistantClearChoice({super.key, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        Text(
          l10n.asstSchoolingToggleNote,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        TextButton.icon(
          onPressed: onClear,
          icon: const Icon(
            Icons.restart_alt_rounded,
            size: AppDimensions.asstStepGlyphCompact,
          ),
          label: Text(l10n.asstSchoolingClear),
        ),
      ],
    );
  }
}

/// « Déjà chez nous » : la recherche dans la cohorte de l'an dernier, puis
/// « Rattacher » (R8).
class AssistantCohortSearch extends StatefulWidget {
  const AssistantCohortSearch({super.key});

  @override
  State<AssistantCohortSearch> createState() => _AssistantCohortSearchState();
}

class _AssistantCohortSearchState extends State<AssistantCohortSearch> {
  final _query = TextEditingController();
  List<ReenrollmentCandidate>? _pool;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final pool = await context.read<AssistantCubit>().cohort();
    if (!mounted) return;
    setState(() => _pool = pool);
  }

  Future<void> _attach(ReenrollmentCandidate c) async {
    if (_busy) return;
    setState(() => _busy = true);
    await context.read<AssistantCubit>().attachFromCohort(c);
    if (!mounted) return;
    setState(() => _busy = false);
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = _query.text;
    final found = CohortSearch.filter(_pool ?? const [], query);
    final String? note = _pool == null
        ? null
        : query.trim().length < CohortSearch.minQuery
        ? l10n.asstCohortTypeMore
        : found.isEmpty
        ? l10n.asstCohortNone
        : null;
    return _Panel(
      children: [
        Text(
          l10n.asstCohortTitle,
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          l10n.asstCohortHelp,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        EteeloTextInput(
          label: l10n.search,
          controller: _query,
          placeholder: l10n.asstCohortSearchHint,
          capitalization: EteeloTextCapitalization.none,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (note != null)
          Text(
            note,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        for (final (i, c) in found.indexed)
          AssistantRise(
            key: ValueKey(c.studentId),
            delay: AppMotion.resultStagger * i,
            child: _CohortRow(
              candidate: c,
              onAttach: _busy ? null : () => _attach(c),
            ),
          ),
      ],
    );
  }
}

class _CohortRow extends StatelessWidget {
  final ReenrollmentCandidate candidate;
  final VoidCallback? onAttach;

  const _CohortRow({required this.candidate, required this.onAttach});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = candidate;
    final name = CohortSearch.nameOf(c);
    final initials = [c.lastName, c.firstName]
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase())
        .join();
    final line = [
      c.matriculationNumber,
      ?c.previousSchoolLevelName,
      l10n.asstCohortBorn(AssistantDateField.display(c.dateOfBirth)),
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: AppDimensions.asstSectionTile / 2,
            backgroundColor: AppColors.bleuArdoise,
            child: Text(
              initials,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.textOnDark,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  line,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilledButton.icon(
            onPressed: onAttach,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.bleuArdoise,
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
            ),
            icon: const Icon(
              Icons.link_rounded,
              size: AppDimensions.asstStepGlyphCompact,
            ),
            label: Text(l10n.asstCohortAttach),
          ),
        ],
      ),
    );
  }
}

/// Rattaché : le rappel de son dossier et de son année précédente.
class AssistantCohortAttached extends StatelessWidget {
  final AssistantState state;

  const AssistantCohortAttached({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final a = state.returning.attached!;
    final p = state.form.previousYear;
    final summary = [
      p.schoolName,
      p.levelName,
      p.academicYear,
      switch (p.validated) {
        true => l10n.asstPreviousPassedYes,
        false => l10n.asstPreviousPassedNo,
        null => null,
      },
    ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' · ');
    return _Panel(
      children: [
        Row(
          children: [
            const Icon(
              Icons.link_rounded,
              size: AppDimensions.asstStepGlyph,
              color: AppColors.vertSavane,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                l10n.asstCohortAttached,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          [a.displayName, ?a.matricule].join(' · '),
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        if (summary.isNotEmpty)
          Text(
            summary,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          [
            l10n.asstCohortAttachedHint,
            if (a.filesDropped) l10n.asstAttachFilesDropped,
          ].join(' '),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  final List<Widget> children;

  const _Panel({required this.children});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surfaceAlt,
      borderRadius: AppRadius.brLg,
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_local_list_bloc.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Raccourcis du filtre « Dossier » dans la barre de résultats (R17) :
/// « Dossiers incomplets (N) », « Désactivés seulement » et « Brouillons à
/// terminer (N) ». Chacun bascule
/// entre son filtre et « Tous » ; un raccourci à 0 disparaît (§5, partiel).
class FirstRegistrationDossierShortcuts extends StatelessWidget {
  const FirstRegistrationDossierShortcuts({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (filter, incomplete, suspended, drafts) = context.select(
      (EnrollmentLocalListBloc b) => (
        b.state.dossierFilter,
        b.state.incompleteCount,
        b.state.suspendedCount,
        b.state.draftCount,
      ),
    );
    void toggle(DossierFilter target) =>
        context.read<EnrollmentLocalListBloc>().add(
          LocalListDossierFilterChanged(
            filter == target ? DossierFilter.all : target,
          ),
        );
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (incomplete > 0 || filter == DossierFilter.incomplete)
          EteeloFilterChip(
            label: l10n.listIncompleteShortcut,
            count: incomplete,
            icon: Icons.error_outline,
            selected: filter == DossierFilter.incomplete,
            color: AppColors.warning,
            soft: AppColors.feeStatusPartialSoft,
            ink: AppColors.warningInk,
            onTap: () => toggle(DossierFilter.incomplete),
          ),
        if (suspended > 0 || filter == DossierFilter.deactivated)
          EteeloFilterChip(
            label: l10n.listDeactivatedOnly,
            count: suspended,
            icon: Icons.person_off_outlined,
            selected: filter == DossierFilter.deactivated,
            color: AppColors.textSecondary,
            soft: AppColors.surfaceAlt,
            ink: AppColors.textPrimary,
            onTap: () => toggle(DossierFilter.deactivated),
          ),
        if (drafts > 0 || filter == DossierFilter.drafts)
          EteeloFilterChip(
            label: l10n.listDraftsShortcut,
            count: drafts,
            icon: Icons.edit_outlined,
            selected: filter == DossierFilter.drafts,
            color: AppColors.warning,
            soft: AppColors.feeStatusPartialSoft,
            ink: AppColors.warningInk,
            onTap: () => toggle(DossierFilter.drafts),
          ),
      ],
    );
  }
}

/// Barre « Par classe » du filtre « Incomplets » (R17, I3) : « Toutes N »,
/// puis chaque classe et son nombre de dossiers ; toucher une classe filtre.
class FirstRegistrationClassroomBar extends StatelessWidget {
  const FirstRegistrationClassroomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (filter, classroom, counts) = context.select(
      (EnrollmentLocalListBloc b) => (
        b.state.dossierFilter,
        b.state.classroomFilter,
        b.state.classroomCounts,
      ),
    );
    if (filter != DossierFilter.incomplete || counts.isEmpty) {
      return const SizedBox.shrink();
    }
    final total = counts.fold<int>(0, (sum, c) => sum + c.count);
    void pick(String? id) => context.read<EnrollmentLocalListBloc>().add(
      LocalListClassroomFilterChanged(id),
    );
    Widget chip(String label, int count, String? id) => EteeloFilterChip(
      label: label,
      count: count,
      selected: classroom == id,
      color: AppColors.terreCuite,
      soft: AppColors.surface,
      ink: AppColors.textPrimary,
      onTap: () => pick(id),
    );
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.feeStatusPartialSoft,
        borderRadius: AppRadius.brMd,
      ),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            l10n.listByClassroom,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.warningInk,
              fontWeight: FontWeight.w600,
            ),
          ),
          chip(l10n.listAllClassrooms, total, null),
          for (final c in counts)
            chip(
              c.classroomId == EnrollmentListFilters.unassigned
                  ? l10n.listUnassignedClassroom
                  : c.name ?? l10n.listUnassignedClassroom,
              c.count,
              c.classroomId,
            ),
          Text(
            l10n.listIncompleteBilledNote,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.warningInk,
            ),
          ),
        ],
      ),
    );
  }
}

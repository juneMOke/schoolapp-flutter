import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_units_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un cours et ses lignes complètes à l'étape choisie.
typedef CoteCourseCount = ({CoteCours cours, int done});

/// La liste des branches, à gauche de la fiche : chacune dit combien
/// d'élèves sont complets à l'étape choisie.
class CoteCourseRail extends StatelessWidget {
  final List<CoteCourseCount> counts;
  final int students;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const CoteCourseRail({
    super.key,
    required this.counts,
    required this.students,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final done = counts.where((c) => c.done == students).length;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.sm,
                children: [
                  Text(
                    l10n.coteCourseBranches,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.bleuProfond,
                    ),
                  ),
                  Text(
                    l10n.coteCourseBranchesDone(done, counts.length),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            for (final count in counts)
              _RailItem(
                count: count,
                students: students,
                selected: count.cours.coursId == selectedId,
                onTap: () => onSelected(count.cours.coursId),
              ),
          ],
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  final CoteCourseCount count;
  final int students;
  final bool selected;
  final VoidCallback onTap;

  const _RailItem({
    required this.count,
    required this.students,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final complete = count.done == students;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.statePressed : Colors.transparent,
        borderRadius: AppRadius.brMd,
        child: InkWell(
          borderRadius: AppRadius.brMd,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        count.cours.branche,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelLarge.copyWith(
                          color: selected
                              ? AppColors.bleuProfond
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      l10n.coteCourseCount(count.done, students),
                      style: AppTypography.labelMedium.copyWith(
                        color: complete
                            ? AppColors.vertSavane
                            : AppColors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.tight),
                CoteProgressBar(
                  value: students == 0 ? 0 : count.done / students,
                  color: complete
                      ? AppColors.vertSavane
                      : AppColors.bleuArdoise,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sur un écran étroit, la liste devient un sélecteur au-dessus de la fiche.
class CoteCourseSelect extends StatelessWidget {
  final List<CoteCourseCount> counts;
  final int students;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const CoteCourseSelect({
    super.key,
    required this.counts,
    required this.students,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloSelectInput<String>(
      label: l10n.coteCourseBranches,
      value: selectedId,
      onChanged: (id) {
        if (id != null) onSelected(id);
      },
      items: [
        for (final count in counts)
          EteeloSelectItem(
            value: count.cours.coursId,
            label: count.cours.branche,
            subtitle: l10n.coteCourseCount(count.done, students),
          ),
      ],
    );
  }
}

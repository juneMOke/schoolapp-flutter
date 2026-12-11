import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le côté droit de « Avant de sceller » (spec B8) : les cours où il manque
/// des notes, les élèves sans aucune note, puis les élèves incomplets (12 au
/// plus) — pas pour un examen, qui manque pour toute la classe.
class BulletinsPrepMissing extends StatelessWidget {
  final BulletinsPreparation preparation;

  static const maxEleves = 12;

  const BulletinsPrepMissing({super.key, required this.preparation});

  static String coursLabel(AppLocalizations l10n, PreparationCours c) =>
      c.colonne == PreparationColonne.examen
      ? l10n.bulletinsPrepCourseExam(c.libelle, c.eleves)
      : c.colonne == PreparationColonne.evalEtape
      ? l10n.bulletinsPrepCourseStageEval(c.libelle, c.eleves)
      : l10n.bulletinsPrepCourse(c.libelle, c.eleves);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = preparation;
    final eleves = p.parEleve.where((e) => !e.sansNote).toList();
    final caption = AppTextStyles.caption.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w600,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.bulletinsPrepByCourse, style: caption),
        const SizedBox(height: AppDimensions.spacingXS),
        Wrap(
          spacing: AppDimensions.spacingXS,
          runSpacing: AppDimensions.spacingXS,
          children: [
            for (final c in p.parCours)
              ResultsPop(
                child: _Chip(
                  label: coursLabel(l10n, c),
                  soft: AppColors.rtbCurrentSoft,
                  ink: AppColors.rtbCurrentText,
                ),
              ),
            if (p.elevesSansNote > 0)
              ResultsPop(
                child: _Chip(
                  label: l10n.bulletinsPrepNoGrade(p.elevesSansNote),
                  soft: AppColors.rtbDownSoft,
                  ink: AppColors.rtbDownInk,
                ),
              ),
          ],
        ),
        if (p.examen) ...[
          const SizedBox(height: AppDimensions.spacingS),
          Text(
            l10n.bulletinsPrepExamNote,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ] else if (eleves.isNotEmpty) ...[
          const SizedBox(height: AppDimensions.spacingM),
          Text(l10n.bulletinsPrepByStudent, style: caption),
          const SizedBox(height: AppDimensions.spacingXS),
          for (final e in eleves.take(maxEleves))
            _StudentLine(
              nom: e.nom,
              cours: e.cours
                  .map((id) => p.libelleDe(id))
                  .whereType<String>()
                  .join(', '),
            ),
          if (eleves.length > maxEleves)
            Padding(
              padding: const EdgeInsets.only(top: AppDimensions.spacingXS),
              child: Text(
                l10n.bulletinsPrepMoreStudents(eleves.length - maxEleves),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color soft;
  final Color ink;

  const _Chip({required this.label, required this.soft, required this.ink});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.chipPaddingH,
      vertical: AppDimensions.spacingXS,
    ),
    decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
    child: Text(
      label,
      style: AppTextStyles.caption.copyWith(
        color: ink,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _StudentLine extends StatelessWidget {
  final String nom;
  final String cours;

  const _StudentLine({required this.nom, required this.cours});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      vertical: AppDimensions.bulletinsChipPaddingV,
    ),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Wrap(
      spacing: AppDimensions.spacingM,
      runSpacing: AppDimensions.spacingXS,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth:
                AppDimensions.rclStudentColumnMin - AppDimensions.spacingL,
          ),
          child: Text(
            nom,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Text(
          cours,
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        ),
      ],
    ),
  );
}

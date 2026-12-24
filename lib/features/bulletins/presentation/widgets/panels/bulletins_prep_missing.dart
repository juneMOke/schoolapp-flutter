import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/common/bulletins_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qui manque avant de sceller (R8) : par cours, puis par élève — pas pour
/// un examen, qui manque à toute la classe.
class BulletinsPrepMissing extends StatelessWidget {
  final BulletinsPreparation preparation;

  static const maxEleves = 12;

  const BulletinsPrepMissing({super.key, required this.preparation});

  static String coursLabel(AppLocalizations l10n, PreparationCours c) =>
      switch (c.colonne) {
        PreparationColonne.examen => l10n.bulletinsPrepCourseExam(
          c.libelle,
          c.eleves,
        ),
        PreparationColonne.evalEtape => l10n.bulletinsPrepCourseStageEval(
          c.libelle,
          c.eleves,
        ),
        PreparationColonne.journalier => l10n.bulletinsPrepCourse(
          c.libelle,
          c.eleves,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = preparation;
    final eleves = p.parEleve.where((e) => !e.sansNote).toList();
    final note = AppTypography.rdCardNote.copyWith(
      color: AppColors.textSecondary,
    );
    final head = note.copyWith(fontWeight: FontWeight.w600);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.bulletinsPrepByCourse, style: head),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.tight,
          runSpacing: AppSpacing.sm,
          children: [
            for (final c in p.parCours)
              BulletinsPill.missing(label: coursLabel(l10n, c)),
            if (p.elevesSansNote > 0)
              BulletinsPill.alert(
                label: l10n.bulletinsPrepNoGrade(p.elevesSansNote),
              ),
          ],
        ),
        if (p.examen) ...[
          const SizedBox(height: AppDimensions.rdFriseGap),
          Text(l10n.bulletinsPrepExamNote, style: note),
        ] else if (eleves.isNotEmpty) ...[
          const SizedBox(height: AppDimensions.rdFriseGap),
          Text(l10n.bulletinsPrepByStudent, style: head),
          for (final e in eleves.take(maxEleves))
            _StudentLine(
              nom: e.nom,
              cours: e.cours.map(p.libelleDe).whereType<String>().join(', '),
            ),
          if (eleves.length > maxEleves)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.tight),
              child: Text(
                l10n.bulletinsPrepMoreStudents(eleves.length - maxEleves),
                style: note,
              ),
            ),
        ],
      ],
    );
  }
}

class _StudentLine extends StatelessWidget {
  final String nom;
  final String cours;

  const _StudentLine({required this.nom, required this.cours});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Wrap(
      spacing: AppDimensions.rdFriseGap,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppDimensions.buStudentName,
          ),
          child: Text(
            nom,
            style: AppTypography.rdCardNote.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Text(
          cours,
          style: AppTypography.rdCardNote.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    ),
  );
}

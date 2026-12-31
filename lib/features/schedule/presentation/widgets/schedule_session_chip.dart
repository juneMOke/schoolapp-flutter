import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_cell.dart';

/// Puce de séance de la grille (spec §4, variante compacte) : bloc aux couleurs
/// de la **classe** (fond doux, liséré gauche 3 px, bord fin). Ligne 1 = branche
/// (matière), ligne 2 = classe. La salle n'apparaît pas en grille (elle est
/// affichée par la rangée de la vue Jour). Cliquable → ouvre le cours (§7).
class ScheduleSessionChip extends StatelessWidget {
  final TimetableCell cell;
  final AcademicsClassVisual visual;

  /// Libellé lecteur d'écran (ex. jour · heure · branche · classe). Repli sur
  /// « branche — classe » si absent.
  final String? semanticsLabel;

  /// Pourquoi elle n'a pas lieu cette semaine : la séance est barrée.
  final String? suspended;

  /// La séance en cours, et comment la dire.
  final String? now;

  final VoidCallback? onTap;

  const ScheduleSessionChip({
    super.key,
    required this.cell,
    required this.visual,
    this.semanticsLabel,
    this.suspended,
    this.now,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Le nom entier au survol (ou à l'appui long) : dans une case de la
    // grille, il est souvent tronqué (« Éducation phy… »). Le lecteur d'écran
    // a déjà le libellé composé.
    return Tooltip(
      message: [
        cell.subjectLabel,
        if (cell.classroomLabel.trim().isNotEmpty) cell.classroomLabel,
        ?suspended,
      ].join(' · '),
      excludeFromSemantics: true,
      child: suspended == null
          ? _chip()
          : Opacity(opacity: AppDimensions.crsSuspendedOpacity, child: _chip()),
    );
  }

  Widget _chip() {
    return Semantics(
      button: onTap != null,
      onTap: onTap,
      // Un seul nœud sémantique : exclut les Text descendants au profit du
      // libellé composé. onTap reporté ici pour rester activable au lecteur.
      excludeSemantics: true,
      label: [
        semanticsLabel ?? '${cell.subjectLabel} — ${cell.classroomLabel}',
        ?now,
        ?suspended,
      ].join(' · '),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.brMd,
          // Bord fin UNIFORME (contrainte Flutter : pas de bord non-uniforme
          // avec borderRadius) ; le liséré gauche est un bandeau clippé séparé.
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: visual.soft,
              borderRadius: AppRadius.brMd,
              border: Border.all(
                color: visual.accent.withValues(alpha: now == null ? 0.25 : 1),
              ),
            ),
            child: ClipRRect(
              borderRadius: AppRadius.brMd,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(width: 3, color: visual.accent),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.tight,
                          vertical: AppSpacing.xs,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cell.subjectLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelMedium.copyWith(
                                color: visual.accent,
                                letterSpacing: 0,
                                fontWeight: FontWeight.w600,
                                decoration: suspended == null
                                    ? null
                                    : TextDecoration.lineThrough,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              cell.classroomLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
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
    );
  }
}

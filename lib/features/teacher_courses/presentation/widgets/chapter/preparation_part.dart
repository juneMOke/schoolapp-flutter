import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_enums.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_ressource.dart';
import 'package:school_app_flutter/features/course_programme/presentation/widgets/common/programme_sync_pill.dart';
import 'package:school_app_flutter/features/course_programme/presentation/widgets/common/ressource_tile.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/chapter_notes.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Partie « Préparation » : ressources, stratégies, et les notes que
/// l'enseignant garde pour lui.
class PreparationPart extends StatelessWidget {
  final ChapterSheet sheet;
  final ValueChanged<ChapitreRessource> onResource;

  /// Nuls : le compte lit seulement.
  final Future<Failure?> Function(String text)? onAddNote;
  final ValueChanged<String>? onDeleteNote;

  const PreparationPart({
    super.key,
    required this.sheet,
    required this.onResource,
    required this.onAddNote,
    required this.onDeleteNote,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [_resources(l10n), _strategies(l10n)],
    );
    final notes = ChapterNotes(
      notes: sheet.notes,
      onAdd: onAddNote,
      onDelete: onDeleteNote,
    );
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth <
              AppBreakpoints.chapterPreparationTwoColMin *
                  MediaQuery.textScalerOf(context).scale(1)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [left, notes],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                Expanded(child: left),
                Expanded(child: notes),
              ],
            ),
    );
  }

  Widget _resources(AppLocalizations l10n) => ResultsPanel(
    icon: Icons.attach_file_rounded,
    tone: AppColors.bleuArdoise,
    toneSoft: AppColors.crsJnSoft,
    title: chapterCounted(
      l10n.chapitreSectionRessources,
      sheet.resources.length,
    ),
    child: sheet.resources.isEmpty
        ? ProgrammeEmptyLine(l10n.chapitreRessourcesEmpty)
        : Column(
            children: [
              for (final (i, r) in sheet.resources.indexed) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.border),
                RessourceTile(
                  key: ValueKey(r.id),
                  type: r.type,
                  nom: r.nom,
                  detail: r.detail,
                  badge: r.syncState == ProgrammeSyncState.synced
                      ? null
                      : ProgrammeSyncPill(state: r.syncState),
                  trailing: r.type == RessourceType.manuel
                      ? null
                      : IconButton(
                          tooltip: l10n.chapitreRessourceOpen(r.nom),
                          onPressed: () => onResource(r),
                          icon: const Icon(Icons.open_in_new_rounded),
                          color: AppColors.bleuArdoise,
                        ),
                ),
              ],
            ],
          ),
  );

  Widget _strategies(AppLocalizations l10n) => ResultsPanel(
    icon: Icons.lightbulb_outline_rounded,
    tone: AppColors.bleuArdoise,
    toneSoft: AppColors.crsJnSoft,
    title: l10n.crsChStrategies,
    child: sheet.strategies.isEmpty
        ? ProgrammeEmptyLine(l10n.chapitreStrategiesEmpty)
        : Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final s in sheet.strategies)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.terreCuiteSoft,
                    borderRadius: AppRadius.brPill,
                  ),
                  child: Text(
                    s,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.terreCuite,
                    ),
                  ),
                ),
            ],
          ),
  );
}

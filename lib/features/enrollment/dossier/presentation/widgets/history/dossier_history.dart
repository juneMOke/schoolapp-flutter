import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_history_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc D · l'historique (R14) : frise verticale, du plus récent au plus
/// ancien, à la grammaire du dossier de discipline.
class DossierHistory extends StatelessWidget {
  final List<DossierHistoryEntry> entries;

  const DossierHistory({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final texts = DossierHistoryTexts(l10n);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.history_rounded,
                size: PdDim.sectionGlyph,
                color: AppColors.bleuProfond,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.pdHistoryTitle,
                style: AppTypography.titleMedium.copyWith(
                  fontFamily: AppTypography.displayMedium.fontFamily,
                  color: AppColors.bleuProfond,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < entries.length; i++)
            _Entry(
              entry: entries[i],
              title: texts.title(entries[i]),
              sub: texts.sub(entries[i]),
              last: i == entries.length - 1,
            ),
        ],
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  final DossierHistoryEntry entry;
  final String title;
  final String sub;
  final bool last;

  const _Entry({
    required this.entry,
    required this.title,
    required this.sub,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    final tone = DossierHistoryTexts.toneOf(entry.kind);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: PdDim.historyDot,
                height: PdDim.historyDot,
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  shape: BoxShape.circle,
                  border: Border.all(color: tone, width: PdDim.historyLine),
                ),
                child: Icon(
                  DossierHistoryTexts.iconOf(entry.kind),
                  size: PdDim.historyGlyph,
                  color: tone,
                ),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: PdDim.historyLine,
                    color: AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.bleuProfond,
                    ),
                  ),
                  Text(
                    sub,
                    style: AppTypography.bodySmall.copyWith(
                      color: entry.pending
                          ? AppColors.warningInk
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

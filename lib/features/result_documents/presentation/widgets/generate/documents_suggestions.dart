import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/generate/documents_grid.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_choices.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Prêt à imprimer » : jusqu'à trois raccourcis selon le moment (R2).
class DocumentsSuggestions extends StatelessWidget {
  final List<DocumentSuggestion> suggestions;
  final ValueChanged<DocumentSuggestion> onPick;

  const DocumentsSuggestions({
    super.key,
    required this.suggestions,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cards = [
      for (final (i, s) in suggestions.indexed)
        ResultsCascade.list(
          index: i,
          child: _Card(suggestion: s, onTap: () => onPick(s)),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs / 2),
          child: Row(
            children: [
              const Icon(
                Icons.auto_awesome_outlined,
                size: AppSpacing.lg,
                color: AppColors.terreCuite,
              ),
              const SizedBox(width: AppSpacing.sm),
              Semantics(
                header: true,
                child: Text(
                  l10n.docReady,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.bleuProfond,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (ResultsHeroFrame.isNarrow(context))
          Column(spacing: AppDimensions.docCellGap, children: cards)
        else
          LayoutBuilder(
            builder: (context, constraints) => DocumentsGrid(
              columns: DocumentsGrid.fit(
                context,
                constraints.maxWidth,
                AppBreakpoints.documentsSuggestionMin,
                most: cards.length,
              ),
              children: cards,
            ),
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final DocumentSuggestion suggestion;
  final VoidCallback onTap;

  const _Card({required this.suggestion, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kind = suggestion.kind;
    final label = suggestion.cibleLabel;
    final (title, note) = switch (suggestion.reason) {
      DocumentSuggestionReason.closedPeriod => (
        l10n.docReadyBulletins(label),
        l10n.docReadyBulletinsNote(ResultsUnitScope.of(context)),
      ),
      DocumentSuggestionReason.onePagePerClass => (
        l10n.docReadyPalmares(label),
        l10n.docReadyPalmaresNote,
      ),
      DocumentSuggestionReason.currentPeriod => (
        l10n.docReadyFiche(label),
        l10n.docReadyFicheNote(ResultsUnitScope.of(context)),
      ),
    };
    const radius = BorderRadius.all(
      Radius.circular(AppDimensions.docKindRadius),
    );
    return ResultsLift(
      radius: AppDimensions.docKindRadius,
      rise: AppDimensions.docCtaLift,
      child: Semantics(
        button: true,
        label: '$title, $note',
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: const [0, 0.55],
                colors: [DocumentsLook.soft(kind), AppColors.surfaceRaised],
              ),
              borderRadius: radius,
              border: Border.all(color: AppColors.docCardLine),
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.docSuggestionHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.rdTilePad,
                    vertical: AppDimensions.docCellGap,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: AppDimensions.docSuggestionIcon,
                        height: AppDimensions.docSuggestionIcon,
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceRaised,
                          borderRadius: AppRadius.brMd,
                          boxShadow: AppElevation.shadowKpi,
                        ),
                        child: Icon(
                          DocumentsLook.icon(kind),
                          size: AppSpacing.sectionGap,
                          color: DocumentsLook.ink(kind),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: AppTypography.titleSmall.copyWith(
                                color: AppColors.bleuProfond,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                                letterSpacing: 0,
                              ),
                            ),
                            Text(
                              note,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w400,
                                height: 1.25,
                                letterSpacing: 0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: AppSpacing.lg,
                        color: AppColors.bleuArdoise,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

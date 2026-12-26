import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_subject_catalog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les matières proposées sous le champ : celles du catalogue, puis la saisie
/// libre. [marked] est celle qu'Entrée prendrait.
class StaffBranchSuggestions extends StatelessWidget {
  final List<String> options;
  final int marked;
  final ValueChanged<String> onPick;

  const StaffBranchSuggestions({
    super.key,
    required this.options,
    required this.marked,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
        boxShadow: AppElevation.shadowRaised,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, option) in options.indexed)
            _suggestion(l10n, option, marked: index == marked),
        ],
      ),
    );
  }

  Widget _suggestion(
    AppLocalizations l10n,
    String option, {
    required bool marked,
  }) {
    final text = StaffSubjectCatalog.subjects.contains(option)
        ? option
        : l10n.hrAgentBranchFree(option);
    return Semantics(
      selected: marked,
      child: EteeloActivatable(
        semanticLabel: text,
        onActivate: () => onPick(option),
        builder: (context, highlight) => ExcludeSemantics(
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            color: marked || highlight.hovered || highlight.focused
                ? AppColors.bleuArdoiseSoft
                : null,
            child: Text(text, style: AppTypography.bodyMedium),
          ),
        ),
      ),
    );
  }
}

/// Une matière choisie : son nom et sa croix. La pastille mesure 32 dp, la
/// croix se touche sur 48.
class StaffBranchPill extends StatelessWidget {
  final String name;
  final String removeLabel;
  final VoidCallback onRemove;

  const StaffBranchPill({
    super.key,
    required this.name,
    required this.removeLabel,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) => EteeloActivatable(
    semanticLabel: removeLabel,
    onActivate: onRemove,
    builder: (context, highlight) => ExcludeSemantics(
      child: SizedBox(
        height: MediaQuery.textScalerOf(
          context,
        ).scale(AppDimensions.minTouchTarget),
        child: Center(
          widthFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.bleuArdoiseSoft,
              borderRadius: AppRadius.brPill,
              border: Border.all(
                color: highlight.focused || highlight.hovered
                    ? AppColors.bleuArdoise
                    : AppColors.outlineQuiet,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.bleuArdoise,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Icon(Icons.close, size: 14, color: AppColors.bleuArdoise),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

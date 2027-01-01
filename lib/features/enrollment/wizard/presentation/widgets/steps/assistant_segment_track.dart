import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Des options exclusives sur une piste beige, la choisie en pastille pleine
/// (genre, année réussie). La pastille mesure 40 dp, la zone de toucher 48.
///
/// Au clavier : Tab ou les flèches passent d'une option à l'autre (contour
/// visible), Espace ou Entrée la choisit.
class AssistantSegmentTrack<T> extends StatelessWidget {
  final List<AssistantSegment<T>> options;
  final T? value;

  /// La teinte de l'option choisie, sauf celle qui porte la sienne.
  final Color tone;
  final ValueChanged<T> onChanged;

  const AssistantSegmentTrack({
    super.key,
    required this.options,
    required this.value,
    required this.tone,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surfaceAlt,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [for (final o in options) Expanded(child: _option(o))],
    ),
  );

  Widget _option(AssistantSegment<T> o) {
    final on = value == o.value;
    final tone = o.tone ?? this.tone;
    final ink = on ? AppColors.textOnDark : AppColors.textSecondary;
    return Semantics(
      selected: on,
      child: EteeloActivatable(
        semanticLabel: o.label,
        onActivate: () => onChanged(o.value),
        builder: (context, highlight) => ExcludeSemantics(
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget - AppSpacing.sm,
            ),
            margin: const EdgeInsets.all(AppSpacing.xs),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on
                  ? tone
                  : highlight.any
                  ? AppColors.surfaceRaised
                  : null,
              borderRadius: AppRadius.brSm,
            ),
            // Par-dessus la pastille : visible aussi sur l'option choisie.
            foregroundDecoration: highlight.focused
                ? BoxDecoration(
                    borderRadius: AppRadius.brSm,
                    border: Border.all(
                      color: on ? AppColors.orDoux : AppColors.bleuArdoise,
                      width: AppDimensions.focusRingWidth,
                    ),
                  )
                : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  o.icon,
                  size: AppDimensions.asstStepGlyphCompact,
                  color: on ? ink : (o.tone ?? ink),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    o.label,
                    style: AppTypography.labelMedium.copyWith(
                      color: ink,
                      fontWeight: on ? FontWeight.w600 : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Une option de la piste ; [tone] la distingue des autres (fille, garçon).
class AssistantSegment<T> {
  final T value;
  final String label;
  final IconData icon;
  final Color? tone;

  const AssistantSegment({
    required this.value,
    required this.label,
    required this.icon,
    this.tone,
  });
}

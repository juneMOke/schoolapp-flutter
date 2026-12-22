import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Des options exclusives sur une piste beige, la choisie en pastille pleine
/// (genre, année réussie). La pastille mesure 40 dp, la zone de toucher 48.
class AssistantSegmentTrack<T> extends StatelessWidget {
  final List<({T value, String label, IconData icon})> options;
  final T? value;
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

  Widget _option(({T value, String label, IconData icon}) o) {
    final on = value == o.value;
    final ink = on ? AppColors.textOnDark : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: on,
      child: InkWell(
        onTap: () => onChanged(o.value),
        borderRadius: AppRadius.brMd,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget - AppSpacing.sm,
          ),
          margin: const EdgeInsets.all(AppSpacing.xs),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? tone : null,
            borderRadius: AppRadius.brSm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                o.icon,
                size: AppDimensions.asstStepGlyphCompact,
                color: ink,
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
    );
  }
}

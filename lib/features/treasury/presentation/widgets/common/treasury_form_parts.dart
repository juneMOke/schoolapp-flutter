import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';

/// Les suggestions d'un motif, en terre cuite.
class TreasurySuggestions extends StatelessWidget {
  final List<String> suggestions;

  /// `null` : suggestions grisées.
  final ValueChanged<String>? onPick;

  const TreasurySuggestions({
    super.key,
    required this.suggestions,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.xs,
    children: [
      for (final suggestion in suggestions)
        ActionChip(
          label: Text(suggestion),
          labelStyle: AppTypography.labelMedium.copyWith(
            color: TreasuryTones.opening.ink,
          ),
          backgroundColor: TreasuryTones.opening.soft,
          side: BorderSide(color: TreasuryTones.opening.border),
          shape: const StadiumBorder(),
          materialTapTargetSize: MaterialTapTargetSize.padded,
          onPressed: onPick == null ? null : () => onPick!(suggestion),
        ),
    ],
  );
}

/// Un rappel discret sous un formulaire : ce que le geste va faire.
class TreasuryHint extends StatelessWidget {
  final String text;

  const TreasuryHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(
        Icons.info_outline,
        size: AppSpacing.lg,
        color: AppColors.textSecondary,
      ),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Text(
          text,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    ],
  );
}

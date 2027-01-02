import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Ce que montre une liste d'élèves : une bascule, ou des pastilles à la
/// ligne quand un mot n'y tiendrait pas entier.
class ListChoice<T> extends StatelessWidget {
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  const ListChoice({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final needed = MediaQuery.textScalerOf(
        context,
      ).scale(AppDimensions.oevChoiceMin * options.length);
      if (box.maxWidth >= needed) {
        return ResultsSegmented<T>(
          value: value,
          options: options,
          onChanged: onChanged,
        );
      }
      return Wrap(
        spacing: AppSpacing.sm,
        children: [
          for (final (option, label) in options)
            ChoiceChip(
              label: Text(label),
              labelStyle: AppTypography.labelMedium,
              selected: option == value,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              onSelected: (_) => onChanged(option),
            ),
        ],
      );
    },
  );
}

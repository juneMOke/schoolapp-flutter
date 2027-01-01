import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// La grille du catalogue : autant de colonnes que la largeur en porte (150 dp
/// par carte en étroit, 190 à côté du panier), rangées à hauteur égale.
class PosCardGrid extends StatelessWidget {
  final List<Widget> cards;

  const PosCardGrid({super.key, required this.cards});

  static int columnsFor(double width, {required bool sideCart}) {
    final min = sideCart
        ? AppDimensions.boutiquePosCardMinWide
        : AppDimensions.boutiquePosCardMinNarrow;
    final fit = (width + AppSpacing.md) ~/ (min + AppSpacing.md);
    return fit < 1 ? 1 : fit;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = columnsFor(
        box.maxWidth,
        sideCart:
            box.maxWidth + AppDimensions.boutiquePosCartWidth >=
            AppBreakpoints.boutiqueSideCartMin,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var start = 0; start < cards.length; start += columns) ...[
            if (start > 0) const SizedBox(height: AppSpacing.md),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = start; i < start + columns; i++) ...[
                    if (i > start) const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: i < cards.length
                          ? cards[i]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

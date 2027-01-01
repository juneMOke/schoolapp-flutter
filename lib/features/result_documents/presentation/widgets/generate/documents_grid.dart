import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// Une grille dont les cases d'une rangée ont toutes la même hauteur.
class DocumentsGrid extends StatelessWidget {
  final int columns;
  final List<Widget> children;

  const DocumentsGrid({
    super.key,
    required this.columns,
    required this.children,
  });

  /// Combien de colonnes d'au moins [min] tiennent dans [width].
  static int fit(
    BuildContext context,
    double width,
    double min, {
    required int most,
  }) {
    const gap = AppDimensions.docCellGap;
    final cell = MediaQuery.textScalerOf(context).scale(min);
    return ((width + gap) / (cell + gap)).floor().clamp(1, most);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppDimensions.docCellGap,
    children: [
      for (var i = 0; i < children.length; i += columns)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppDimensions.docCellGap,
            children: [
              for (var j = i; j < i + columns; j++)
                Expanded(
                  child: j < children.length
                      ? children[j]
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ],
  );
}

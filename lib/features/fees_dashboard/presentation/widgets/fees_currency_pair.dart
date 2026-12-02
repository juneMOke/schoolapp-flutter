import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// Une carte par devise, **côte à côte** dès que la largeur le permet — comme
/// les caisses dollars et francs de la Trésorerie —, l'une sous l'autre
/// sinon.
class FeesCurrencyPair extends StatelessWidget {
  final List<Widget> children;

  const FeesCurrencyPair({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    const gutter = AppDimensions.spacingL;
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            children.length > 1 &&
            constraints.maxWidth >= AppBreakpoints.sideBySideMin;
        if (!sideBySide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gutter,
            children: children,
          );
        }
        // Pas d'`IntrinsicHeight` : la courbe se mesure par `LayoutBuilder`,
        // qui ne sait pas répondre à une hauteur intrinsèque.
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gutter,
          children: [for (final child in children) Expanded(child: child)],
        );
      },
    );
  }
}

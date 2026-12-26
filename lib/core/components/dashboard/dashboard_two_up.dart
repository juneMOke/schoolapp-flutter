import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Deux blocs côte à côte dès [minWidth] reçus — par défaut
/// [AppBreakpoints.sideBySideMin] (Q7) —, l'un sous l'autre en dessous.
class DashboardTwoUp extends StatelessWidget {
  final double width;
  final List<Widget> children;
  final double gap;
  final double minWidth;

  const DashboardTwoUp({
    super.key,
    required this.width,
    required this.children,
    this.gap = AppSpacing.lg,
    this.minWidth = AppBreakpoints.sideBySideMin,
  });

  @override
  Widget build(BuildContext context) {
    if (width < minWidth || children.length < 2) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, c) in children.indexed) ...[
            if (i > 0) SizedBox(height: gap),
            c,
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, c) in children.indexed) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(child: c),
        ],
      ],
    );
  }
}

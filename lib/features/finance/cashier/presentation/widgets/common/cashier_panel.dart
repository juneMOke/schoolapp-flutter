import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// La carte blanche des blocs B (départ, liste) : bord, ombre et rayon des
/// panneaux du socle ([ResultsPanel.decoration]), sans marge imposée — la
/// liste y pose son tableau bord à bord.
class CashierPanel extends StatelessWidget {
  final Widget child;

  const CashierPanel({super.key, required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ResultsPanel.decoration(),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
      child: child,
    ),
  );
}

import 'package:flutter/material.dart';

/// Sur un poste, Flutter resserre les boutons de 8 dp et retire la marge qui
/// se touche autour d'eux : ils passeraient sous 48 dp. La page garde partout
/// la taille d'une tablette.
class StaffTouchDensity extends StatelessWidget {
  final Widget child;

  const StaffTouchDensity({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    ),
    child: child,
  );
}

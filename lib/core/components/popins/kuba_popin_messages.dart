import 'package:flutter/material.dart';

/// Une popin dont les messages (`SnackBar`) se montrent devant elle : ceux de
/// la page sortiraient derrière le voile.
class KubaPopinMessages extends StatelessWidget {
  final Widget child;

  const KubaPopinMessages({super.key, required this.child});

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      // La popin se déplace seule au-dessus du clavier.
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Le Scaffold couvre le voile : l'appui à côté ferme toujours.
          ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
          child,
        ],
      ),
    ),
  );
}

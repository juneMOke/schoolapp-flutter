import 'package:flutter/material.dart';

/// Rend au texte l'interlettrage de la police.
///
/// Nos styles (`AppTypography`) n'en fixent pas : ils héritent de celui de
/// Material (0,1 à 0,5 px selon le style), qui étale Inter par rapport aux
/// maquettes. Les écrans posés dessous, et les fenêtres qu'ils ouvrent,
/// s'écrivent sans cet ajout ; un style qui fixe son interlettrage le garde.
class TightTextTheme extends StatelessWidget {
  final Widget child;

  const TightTextTheme({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(letterSpacingFactor: 0),
        primaryTextTheme: theme.primaryTextTheme.apply(letterSpacingFactor: 0),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(letterSpacing: 0),
        child: child,
      ),
    );
  }
}

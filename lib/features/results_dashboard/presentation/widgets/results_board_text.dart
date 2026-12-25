import 'package:flutter/material.dart';

/// Les textes du tableau de bord v2 sans l'interlettrage que le thème Material
/// donne à tout texte qui n'en déclare pas : la maquette n'en a aucun.
class ResultsBoardText extends StatelessWidget {
  final Widget child;

  const ResultsBoardText({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    TextStyle? flat(TextStyle? style) => style?.copyWith(letterSpacing: 0);
    final text = theme.textTheme;
    return Theme(
      data: theme.copyWith(
        textTheme: text.copyWith(
          bodyLarge: flat(text.bodyLarge),
          bodyMedium: flat(text.bodyMedium),
          bodySmall: flat(text.bodySmall),
          titleMedium: flat(text.titleMedium),
          labelLarge: flat(text.labelLarge),
        ),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(letterSpacing: 0),
        child: child,
      ),
    );
  }
}

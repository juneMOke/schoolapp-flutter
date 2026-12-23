import 'package:flutter/widgets.dart';

/// La route qui porte [context] est au premier plan de son navigateur, et
/// ainsi de suite jusqu'à la racine. Un écran sous une `ShellRoute` vit dans
/// un navigateur imbriqué : une modale ouverte sur le navigateur racine ne le
/// rend pas « non courant » dans le sien (`ModalRoute.isCurrent` seul ment).
bool isRouteOnTop(BuildContext context) {
  BuildContext? current = context;
  while (current != null) {
    final route = ModalRoute.of(current);
    if (route == null) return true;
    if (!route.isCurrent) return false;
    current = route.navigator?.context;
  }
  return true;
}

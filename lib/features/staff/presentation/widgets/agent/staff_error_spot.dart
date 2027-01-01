import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un champ, et s'il est refusé : c'est ce que [reveal] cherche pour amener
/// l'œil et le focus au premier champ à corriger.
class StaffErrorSpot extends StatelessWidget {
  final bool wrong;
  final Widget child;

  const StaffErrorSpot({super.key, required this.wrong, required this.child});

  /// La hauteur où le champ se pose dans la vue : son libellé reste visible.
  static const double _alignment = 0.2;

  /// Fait défiler jusqu'au premier champ refusé sous [root] et lui donne le
  /// focus.
  static void reveal(BuildContext root) {
    final spot = _find(
      root,
      (element) => switch (element.widget) {
        StaffErrorSpot(wrong: true) => element,
        _ => null,
      },
    );
    if (spot == null) return;
    unawaited(
      Scrollable.ensureVisible(
        spot,
        alignment: _alignment,
        duration: etDuration(spot, AppMotion.standard),
      ),
    );
    // Un champ de texte d'abord : l'indicatif d'un téléphone le précède.
    final node =
        _find(
          spot,
          (element) => switch (element.widget) {
            EditableText(:final focusNode) => focusNode,
            _ => null,
          },
        ) ??
        _find(spot, _focusable);
    node?.requestFocus();
  }

  static FocusNode? _focusable(Element element) {
    final widget = element.widget;
    if (widget is! Focus) return null;
    Element? child;
    element.visitChildren((c) => child ??= c);
    final node = child == null
        ? null
        : Focus.maybeOf(child!, createDependency: false);
    return node != null && node.canRequestFocus && !node.skipTraversal
        ? node
        : null;
  }

  static T? _find<T>(BuildContext root, T? Function(Element element) test) {
    T? found;
    void visit(Element element) {
      if (found != null) return;
      found = test(element);
      if (found == null) element.visitChildren(visit);
    }

    (root as Element).visitChildren(visit);
    return found;
  }

  @override
  Widget build(BuildContext context) => child;
}

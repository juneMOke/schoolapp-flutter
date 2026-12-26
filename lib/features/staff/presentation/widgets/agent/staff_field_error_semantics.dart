import 'package:flutter/material.dart';

/// Lie le refus d'un champ à ce champ pour un lecteur d'écran : la liste et
/// la date du socle dessinent leur message sans le lire.
class StaffFieldErrorSemantics extends StatelessWidget {
  final String? errorText;
  final Widget child;

  const StaffFieldErrorSemantics({
    super.key,
    required this.errorText,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(hint: errorText, child: child),
  );
}

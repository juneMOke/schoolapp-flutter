import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_error_spot.dart';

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
  Widget build(BuildContext context) => StaffErrorSpot(
    wrong: errorText != null,
    child: MergeSemantics(
      child: Semantics(hint: errorText, child: child),
    ),
  );
}

import 'package:flutter/widgets.dart';

/// Du texte tapé attend d'être rangé (ou ne l'attend plus) : la page le sait
/// avant de se laisser quitter.
class StaffPendingText extends Notification {
  final bool waiting;

  const StaffPendingText({required this.waiting});
}

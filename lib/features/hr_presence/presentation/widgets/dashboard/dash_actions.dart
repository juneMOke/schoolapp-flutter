import 'package:flutter/foundation.dart';

/// Les gestes du tableau de bord, tenus par la page et partagés par ses
/// cartes.
class DashActions {
  final VoidCallback onRegister;

  /// Le registre d'un jour (`AAAA-MM-JJ`).
  final ValueChanged<String> onRegisterDay;
  final VoidCallback onRecap;
  final VoidCallback onStaffFile;

  /// La fenêtre d'un agent, et la liste d'où l'on vient, dans son ordre ;
  /// [currentMonth] : sur le mois en cours plutôt que celui de la période.
  final void Function(String agent, List<String> order, {bool currentMonth})
  onAgent;

  /// Relire la période, et la vue d'ensemble.
  final VoidCallback onRetry;

  const DashActions({
    required this.onRegister,
    required this.onRegisterDay,
    required this.onRecap,
    required this.onStaffFile,
    required this.onAgent,
    required this.onRetry,
  });
}

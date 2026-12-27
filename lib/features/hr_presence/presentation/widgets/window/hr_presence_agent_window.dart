import 'package:flutter/widgets.dart';

/// Ce qu'une page demande à la fenêtre d'un agent : qui, quel mois, et dans
/// quel ordre passer au suivant.
class HrPresenceAgentWindowRequest {
  final String staffMemberId;

  /// `AAAA-MM`.
  final String month;

  /// Ouvrir sur l'année plutôt que sur le mois.
  final bool annual;

  /// Les agents de la liste d'où l'on vient, filtrée et triée : « Précédent »
  /// et « Suivant » la parcourent. Vide : pas de voisins.
  final List<String> order;

  /// Le mois changé dans la fenêtre : la page derrière le suit (un seul mois).
  final ValueChanged<String>? onMonthChanged;

  /// L'agent changé dans la fenêtre : l'adresse de la page le suit.
  final ValueChanged<String>? onAgentChanged;

  const HrPresenceAgentWindowRequest({
    required this.staffMemberId,
    required this.month,
    this.annual = false,
    this.order = const [],
    this.onMonthChanged,
    this.onAgentChanged,
  });
}

/// Ouvre **la** fenêtre d'un agent, la même depuis les quatre écrans. Rend
/// `true` si une justification a été écrite : l'appelant relit alors ses
/// chiffres.
Future<bool> showHrPresenceAgentWindow(
  BuildContext context,
  HrPresenceAgentWindowRequest request,
) async => false;

import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Salle 12 » : l'école ne saisit souvent que le numéro. Un nom qui le dit
/// déjà reste tel quel ; vide sans salle.
String roomLabel(AppLocalizations l10n, String? room) {
  final name = room?.trim() ?? '';
  if (name.isEmpty || name.toLowerCase().startsWith('salle')) return name;
  return l10n.agdTtRoomNamed(name);
}

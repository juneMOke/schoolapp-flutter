import 'package:school_app_flutter/core/offline/id_change_bus.dart';

/// Annonce les inscriptions dont le dossier vient de changer sur ce poste
/// par ce module : enregistrement local, descente du journal. Les autres
/// sources (accusé, autres flux) passent par les signaux de synchro que le
/// dépôt écoute aussi.
class DossierChangeBus extends IdChangeBus {}

import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';

/// Ce que le dossier offre selon son statut, en miroir de la liste de
/// première inscription (`FirstEnrollmentRow`) et du détail v1 : le serveur
/// refuse les autres (`ENROLLMENT_NOT_SUSPENDABLE`, fiche d'un inconnu).
abstract final class DossierOffers {
  static bool _completed(DossierView v) =>
      v.detail.enrollment.status == OfflineEnrollmentStatus.completed;

  /// Une écriture de cette tablette attend le serveur, ou a été refusée.
  static bool _unsynced(DossierView v) {
    final sync = v.detail.enrollment.syncState;
    return sync == SyncState.pendingSync || sync == SyncState.syncError;
  }

  /// Un brouillon se reprend dans l'assistant, pas dans le dossier.
  static bool isDraft(DossierView v) =>
      v.detail.enrollment.syncState == SyncState.draft;

  /// Un dossier annulé se lit, sans geste.
  static bool isCancelled(DossierView v) =>
      v.detail.enrollment.status == OfflineEnrollmentStatus.cancelled;

  /// « Modifier » : tout dossier, sauf annulé (un élève désactivé se
  /// corrige aussi, maquette 11).
  static bool edit(DossierView v) => !isCancelled(v);

  /// « Fiche d'inscription » : terminé et connu du serveur.
  static bool sheet(DossierView v) => _completed(v) && !_unsynced(v);

  /// « Désactiver » : terminé, pas encore désactivé.
  static bool deactivate(DossierView v) => _completed(v) && !v.isSuspended;

  /// « Réactiver » : désactivé, pas annulé.
  static bool reactivate(DossierView v) => v.isSuspended && !isCancelled(v);

  /// « Changer de classe » : terminé (comme le détail v1).
  static bool classChange(DossierView v) => _completed(v);
}

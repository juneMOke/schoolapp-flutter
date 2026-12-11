import 'package:equatable/equatable.dart';

/// L'issue d'une ligne d'un lot de remises ou d'annulations (contrat §1.2,
/// §1.2 bis) : une ligne refusée ne fait jamais tomber le lot.
enum RemiseLigneStatut {
  /// Remise posée, ou annulée.
  applied,

  /// Déjà remise : la première date est gardée.
  alreadyDelivered,

  /// Annulation : il n'y avait rien à annuler.
  notDelivered,

  /// Annulation d'une remise d'un autre jour : refusée.
  notToday,

  /// Pas de pièce en vigueur (jamais scellé, ou suspendu), ou inconnu.
  rejected;

  static RemiseLigneStatut fromApi(Object? statut, Object? code) =>
      switch ((statut, code)) {
        ('APPLIED' || 'REMOVED', _) => RemiseLigneStatut.applied,
        ('ALREADY_DELIVERED', _) => RemiseLigneStatut.alreadyDelivered,
        (_, 'NOT_DELIVERED') ||
        ('NOT_DELIVERED', _) => RemiseLigneStatut.notDelivered,
        (_, 'REMISE_NOT_TODAY') ||
        ('REMISE_NOT_TODAY', _) => RemiseLigneStatut.notToday,
        _ => RemiseLigneStatut.rejected,
      };
}

class RemiseLigne extends Equatable {
  final String bulletinId;
  final RemiseLigneStatut statut;
  final DateTime? remisLe;

  const RemiseLigne({
    required this.bulletinId,
    required this.statut,
    this.remisLe,
  });

  @override
  List<Object?> get props => [bulletinId, statut, remisLe];
}

/// Le résultat d'un lot : une ligne par bulletin demandé.
class RemiseResultat extends Equatable {
  final List<RemiseLigne> lignes;

  const RemiseResultat(this.lignes);

  int get appliquees =>
      lignes.where((l) => l.statut == RemiseLigneStatut.applied).length;

  /// Les lignes ni posées ni déjà dans l'état voulu.
  int get refusees => lignes
      .where(
        (l) =>
            l.statut == RemiseLigneStatut.rejected ||
            l.statut == RemiseLigneStatut.notToday,
      )
      .length;

  @override
  List<Object?> get props => [lignes];
}

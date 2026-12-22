import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

/// Une échéance envoyée au serveur : rang, jour, montant (contrat §1.3).
class FeeInstallmentWrite extends Equatable {
  final int rank;
  final DateTime day;
  final int amountInCents;

  const FeeInstallmentWrite({
    required this.rank,
    required this.day,
    required this.amountInCents,
  });

  @override
  List<Object?> get props => [rank, day, amountInCents];
}

/// Un frais à créer ou à modifier : les niveaux envoyés forment la portée
/// (« {classe} seulement » = un niveau, « tout le cycle » = les N niveaux)
/// de l'échéancier. Le nom, la nature et la devise, eux, valent pour **tout**
/// le frais, même quand un seul niveau est envoyé (avenant B1).
class FeeItemWrite extends Equatable {
  /// L'id choisi par la tablette à la création (rejeu sans doublon) ; celui
  /// du frais à la modification.
  final String id;

  /// L'année du frais : exigée par le `POST` (avenant B1, A5), ignorée par le
  /// `PUT` — elle n'est donc envoyée qu'à la création.
  final String academicYearId;
  final String name;
  final String feeCode;
  final String currency;
  final List<String> levelIds;
  final List<FeeInstallmentWrite> installments;

  const FeeItemWrite({
    required this.id,
    required this.academicYearId,
    required this.name,
    required this.feeCode,
    required this.currency,
    required this.levelIds,
    required this.installments,
  });

  @override
  List<Object?> get props => [
    id,
    academicYearId,
    name,
    feeCode,
    currency,
    levelIds,
    installments,
  ];
}

/// Ce que le serveur rend après une écriture (§1.3) : une information, rien
/// à rejouer — la rétroactivité (U1, U2, U6, U11) est faite côté serveur.
class FeeWriteOutcome extends Equatable {
  final String? feeItemId;

  /// Créances émises aux élèves déjà inscrits par un frais neuf ou un niveau
  /// ajouté (rétroactivité de la création).
  final int createdCharges;

  /// Créances dont le dû a changé, **réouvertes comprises** (avenant B1).
  final int revisedCharges;

  /// Parmi [revisedCharges], celles qu'une hausse a rouvertes.
  final int reopenedCharges;
  final int cancelledCharges;
  final MoneyBag carriedOver;
  final MoneyBag refundsDue;

  /// La suppression a archivé le frais (une créance existait) au lieu de le
  /// retirer pour de bon (§1.5).
  final bool archived;

  /// Enregistré, mais la tablette n'a pas pu relire le barème : l'écran
  /// montre encore l'ancien.
  final bool stale;

  const FeeWriteOutcome({
    this.feeItemId,
    this.createdCharges = 0,
    this.revisedCharges = 0,
    this.reopenedCharges = 0,
    this.cancelledCharges = 0,
    this.carriedOver = MoneyBag.empty,
    this.refundsDue = MoneyBag.empty,
    this.archived = false,
    this.stale = false,
  });

  FeeWriteOutcome notReread() => FeeWriteOutcome(
    feeItemId: feeItemId,
    createdCharges: createdCharges,
    revisedCharges: revisedCharges,
    reopenedCharges: reopenedCharges,
    cancelledCharges: cancelledCharges,
    carriedOver: carriedOver,
    refundsDue: refundsDue,
    archived: archived,
    stale: true,
  );

  /// Créances existantes changées (révisées ou retirées) : les réouvertes
  /// sont déjà comptées parmi les révisées.
  int get updatedCharges => revisedCharges + cancelledCharges;

  /// Le nombre de créances d'élèves que l'écriture a touchées, émises
  /// comprises.
  int get touchedCharges => createdCharges + updatedCharges;

  @override
  List<Object?> get props => [
    feeItemId,
    createdCharges,
    revisedCharges,
    reopenedCharges,
    cancelledCharges,
    carriedOver,
    refundsDue,
    archived,
    stale,
  ];
}

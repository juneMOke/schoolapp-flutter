import 'package:equatable/equatable.dart';

/// Un bulletin d'élève (`GET /academics/bulletins`, liste filtrée).
///
/// Scellé ⇔ [editiqueDocumentId] non nul : le `statut` du serveur reste
/// `BROUILLON` et ne dit rien. [rang] nul : élève non classé (le pourcentage
/// vaut alors 0,00 et ne s'affiche pas). La `decision` du serveur n'est pas
/// lue : elle est remplie même à l'étape 1.
class BulletinScelle extends Equatable {
  final String id;
  final String nom;
  final String? postNom;
  final String? prenom;
  final int? rang;
  final double? pourcentage;
  final String? numero;
  final String? editiqueDocumentId;
  final DateTime? scelleLe;

  /// SHA-256 (hex minuscule) des octets du PDF scellé : la copie gardée sur
  /// la tablette n'est servie que si elle a cette empreinte.
  final String? empreinte;

  const BulletinScelle({
    required this.id,
    required this.nom,
    this.postNom,
    this.prenom,
    this.rang,
    this.pourcentage,
    this.numero,
    this.editiqueDocumentId,
    this.scelleLe,
    this.empreinte,
  });

  bool get scelle => editiqueDocumentId != null;
  bool get classe => rang != null;

  @override
  List<Object?> get props => [
    id,
    nom,
    postNom,
    prenom,
    rang,
    pourcentage,
    numero,
    editiqueDocumentId,
    scelleLe,
    empreinte,
  ];
}

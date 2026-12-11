import 'package:equatable/equatable.dart';

/// Un bulletin d'élève (`GET /academics/bulletins`, liste filtrée).
///
/// Scellé ⇔ [editiqueDocumentId] non nul : le `statut` du serveur reste
/// `BROUILLON` et ne dit rien. [rang] nul : élève non classé (le pourcentage
/// vaut alors 0,00 et ne s'affiche pas). La `decision` du serveur n'est pas
/// lue : elle est remplie même à l'étape 1.
class BulletinScelle extends Equatable {
  final String id;
  final String? studentId;
  final String nom;
  final String? postNom;
  final String? prenom;
  final int? rang;
  final double? pourcentage;

  /// Le numéro **sans** suffixe de rectificatif ([numeroImprime] l'ajoute).
  final String? numero;
  final String? editiqueDocumentId;
  final DateTime? scelleLe;

  /// SHA-256 (hex minuscule) des octets du PDF scellé : la copie gardée sur
  /// la tablette n'est servie que si elle a cette empreinte.
  final String? empreinte;

  /// Le jour de la remise en main propre de la pièce en vigueur (jour de
  /// Kinshasa du serveur).
  final DateTime? remisLe;

  /// Envoyé aux parents par l'application (publication).
  final DateTime? publieLe;

  /// Le rang R de la pièce en vigueur (R1 = 2e édition) ; `null` : 1re.
  final int? rectificatif;

  /// La pièce que celle-ci remplace, pour un rectificatif.
  final BulletinRemplace? remplace;

  const BulletinScelle({
    required this.id,
    required this.nom,
    this.studentId,
    this.postNom,
    this.prenom,
    this.rang,
    this.pourcentage,
    this.numero,
    this.editiqueDocumentId,
    this.scelleLe,
    this.empreinte,
    this.remisLe,
    this.publieLe,
    this.rectificatif,
    this.remplace,
  });

  bool get scelle => editiqueDocumentId != null;
  bool get classe => rang != null;

  /// Le numéro tel qu'imprimé : « …-006244-R1 » pour un rectificatif.
  String? get numeroImprime {
    final n = numero;
    final r = rectificatif;
    if (n == null) return null;
    return r == null ? n : '$n-R$r';
  }

  /// Remis en main propre prime sur l'envoi par l'application (contrat §1.3).
  BulletinRemise get remise => remisLe != null
      ? BulletinRemise.remis
      : publieLe != null
      ? BulletinRemise.envoye
      : BulletinRemise.nonRemis;

  /// « NOM POST-NOM Prénom ».
  String get nomComplet => [
    nom,
    postNom,
    prenom,
  ].whereType<String>().where((p) => p.isNotEmpty).join(' ');

  @override
  List<Object?> get props => [
    id,
    studentId,
    nom,
    postNom,
    prenom,
    rang,
    pourcentage,
    numero,
    editiqueDocumentId,
    scelleLe,
    empreinte,
    remisLe,
    publieLe,
    rectificatif,
    remplace,
  ];
}

/// Où en est la remise d'un bulletin scellé (spec B14).
enum BulletinRemise { remis, envoye, nonRemis }

/// La pièce qu'un rectificatif remplace (son numéro est le même).
class BulletinRemplace extends Equatable {
  final int? rectificatif;
  final DateTime? scelleLe;
  final String? documentId;

  const BulletinRemplace({this.rectificatif, this.scelleLe, this.documentId});

  @override
  List<Object?> get props => [rectificatif, scelleLe, documentId];
}

import 'package:equatable/equatable.dart';

enum BulletinEditionStatut {
  enVigueur,
  suspendue,
  remplacee;

  static BulletinEditionStatut fromApi(Object? value) => switch (value) {
    'SUSPENDUE' => BulletinEditionStatut.suspendue,
    'REMPLACEE' => BulletinEditionStatut.remplacee,
    _ => BulletinEditionStatut.enVigueur,
  };
}

/// Une pièce d'un bulletin (`GET /bulletins/{id}/editions`) : l'historique
/// des rectificatifs, la plus récente d'abord. Les octets d'une pièce
/// remplacée sont servis tels qu'ils ont été scellés.
class BulletinEdition extends Equatable {
  final String documentId;
  final String numero;
  final int? rectificatif;
  final DateTime? scelleLe;
  final BulletinEditionStatut statut;
  final DateTime? annuleeLe;
  final String? motif;
  final String? empreinte;
  final DateTime? remisLe;

  const BulletinEdition({
    required this.documentId,
    required this.numero,
    required this.statut,
    this.rectificatif,
    this.scelleLe,
    this.annuleeLe,
    this.motif,
    this.empreinte,
    this.remisLe,
  });

  String get numeroImprime =>
      rectificatif == null ? numero : '$numero-R$rectificatif';

  @override
  List<Object?> get props => [
    documentId,
    numero,
    rectificatif,
    scelleLe,
    statut,
    annuleeLe,
    motif,
    empreinte,
    remisLe,
  ];
}

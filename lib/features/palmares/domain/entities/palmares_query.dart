import 'package:equatable/equatable.dart';

/// La portée d'un palmarès : l'année, une période, ou une étape.
enum PalmaresPortee {
  annee('ANNEE'),
  periode('PERIODE'),
  sousPeriode('SOUS_PERIODE');

  final String wire;

  const PalmaresPortee(this.wire);

  static PalmaresPortee? tryParse(String? value) =>
      values.where((p) => p.name == value).firstOrNull;
}

/// L'affichage de la grille (P12), repris tel quel par son PDF (pièce GN).
enum PalmaresGridDisplay {
  notes('NOTES'),
  pourcentages('POURCENTAGES'),
  lesDeux('LES_DEUX');

  const PalmaresGridDisplay(this.wire);
  final String wire;

  static PalmaresGridDisplay? tryParse(String? value) =>
      values.where((d) => d.name == value).firstOrNull;
}

/// Ce que l'écran et le PDF demandent : les mêmes paramètres, toujours.
class PalmaresQuery extends Equatable {
  final String classroomId;
  final PalmaresPortee portee;

  /// La période ou l'étape ; `null` pour l'année.
  final String? id;

  /// La cible du tableau de bord (clé opaque, §5.3 du contrat) : posée, elle
  /// remplace portée et id — le serveur refuse les deux ensemble.
  final String? cibleKey;

  const PalmaresQuery({
    required this.classroomId,
    this.portee = PalmaresPortee.annee,
    this.id,
    this.cibleKey,
  });

  Map<String, dynamic> toQuery() => cibleKey != null
      ? {'classroomId': classroomId, 'cibleKey': cibleKey}
      : {
          'classroomId': classroomId,
          'portee': portee.wire,
          if (portee != PalmaresPortee.annee && id != null) 'id': id,
        };

  /// Le PDF de la grille (pièce GN) dans l'affichage choisi à l'écran.
  Map<String, dynamic> toPdfQuery(PalmaresGridDisplay affichage) => {
    ...toQuery(),
    'affichage': affichage.wire,
  };

  PalmaresQuery withCible(String? key) =>
      PalmaresQuery(classroomId: classroomId, cibleKey: key);

  @override
  List<Object?> get props => [classroomId, portee, id, cibleKey];
}

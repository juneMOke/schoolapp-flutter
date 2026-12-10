import 'package:equatable/equatable.dart';

/// Les motifs d'un résultat provisoire (contrat RESULTATS_CLASSE §1.2),
/// partagés par Résultats par classe et le Palmarès.
enum ResultsMotifCode {
  caseNonCloturee('CASE_NON_CLOTUREE'),
  examenIncomplet('EXAMEN_INCOMPLET'),
  etapesAVenir('ETAPES_A_VENIR'),

  /// Informatif : la cible reste définitive, les cours manquants comptent 0.
  examenNonRendu('EXAMEN_NON_RENDU');

  const ResultsMotifCode(this.wire);
  final String wire;

  static ResultsMotifCode? fromWire(Object? value) {
    for (final code in values) {
      if (code.wire == value) return code;
    }
    return null;
  }
}

/// Ce qui rend la cible provisoire (§1.2), ou l'avis d'examen non rendu.
class ResultsMotif extends Equatable {
  final ResultsMotifCode code;
  final String? cibleKey;
  final String? libelle;
  final int? saisis;
  final int? total;
  final int? nombre;

  /// Au périmètre (palmarès), les classes concernées ; vide pour une classe.
  final List<ResultsMotifClass> classes;

  const ResultsMotif({
    required this.code,
    this.cibleKey,
    this.libelle,
    this.saisis,
    this.total,
    this.nombre,
    this.classes = const [],
  });

  bool get informative => code == ResultsMotifCode.examenNonRendu;

  @override
  List<Object?> get props => [
    code,
    cibleKey,
    libelle,
    saisis,
    total,
    nombre,
    classes,
  ];
}

/// Une classe concernée par un motif agrégé au périmètre.
class ResultsMotifClass extends Equatable {
  final String classroomId;
  final String classe;
  final int? saisis;
  final int? total;

  const ResultsMotifClass({
    required this.classroomId,
    required this.classe,
    this.saisis,
    this.total,
  });

  @override
  List<Object?> get props => [classroomId, classe, saisis, total];
}

import 'package:equatable/equatable.dart';

enum ClotureTaskStatut {
  enCours,
  terminee,
  echouee;

  /// `EN_COURS` | `TERMINEE` | `ECHOUEE`. Inconnu : en cours, pour que
  /// l'écran continue de suivre plutôt que de conclure à tort.
  static ClotureTaskStatut fromApi(Object? value) => switch (value) {
    'TERMINEE' => ClotureTaskStatut.terminee,
    'ECHOUEE' => ClotureTaskStatut.echouee,
    _ => ClotureTaskStatut.enCours,
  };
}

/// Une clôture qui tourne sur le serveur (`POST …/cloturer` rend 202, puis
/// `GET …/clotures/{id}`). Chaque bulletin scellé est acquis : une tâche
/// échouée laisse l'étape incomplète, et la relancer reprend les élèves
/// manquants.
///
/// [total] compte les élèves actifs de la classe au lancement ; à la fin d'une
/// tâche terminée, `emis + ignores == total`. [ignores] : élèves qui avaient
/// déjà leur bulletin (une reprise).
class ClotureTask extends Equatable {
  /// Le serveur le dit dans `erreur.code` quand il a redémarré pendant la
  /// tâche : rien n'est perdu, la direction relance.
  static const String interruptedCode = 'CLOTURE_INTERRUPTED';

  /// Rien de scellé depuis 15 minutes : le lancement suivant la remplace.
  static const String stalledCode = 'CLOTURE_STALLED';

  /// Le serveur génère déjà trop de clôtures : la tâche naît `ECHOUEE`, sans
  /// suivi possible.
  static const String rejectedCode = 'CLOTURE_REJECTED';

  final String id;
  final ClotureTaskStatut statut;
  final int total;
  final int emis;
  final int ignores;

  /// Re-clôture après une réouverture (contrat §2.2 bis) : pièces gardées
  /// telles quelles (même empreinte) et rectificatifs émis. `emis` compte les
  /// premières éditions et les rectificatifs ; `total = emis + gardes +
  /// ignores`.
  final int gardes;
  final int rectificatifs;

  /// Les pièces émises sous leur forme imprimée (« …-006244-R1 »).
  final List<String> numeros;
  final String? erreurCode;
  final String? erreurMessage;

  /// Quand reposer la question (`Retry-After`, 2 s par défaut).
  final Duration relance;

  const ClotureTask({
    required this.id,
    required this.statut,
    required this.total,
    this.emis = 0,
    this.ignores = 0,
    this.gardes = 0,
    this.rectificatifs = 0,
    this.numeros = const [],
    this.erreurCode,
    this.erreurMessage,
    this.relance = const Duration(seconds: 2),
  });

  bool get enCours => statut == ClotureTaskStatut.enCours;

  /// Les élèves déjà traités, pour « n / total ».
  int get faits => emis + gardes + ignores;

  @override
  List<Object?> get props => [
    id,
    statut,
    total,
    emis,
    ignores,
    gardes,
    rectificatifs,
    numeros,
    erreurCode,
    erreurMessage,
    relance,
  ];
}

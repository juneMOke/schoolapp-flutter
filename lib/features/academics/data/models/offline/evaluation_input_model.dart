import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/date_only_json_helper.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/evaluation_row.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/sujet/evaluation_sujet_row.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/remise_devoir.dart';

/// Volet `evaluation` de l'enveloppe poussée au `/sync` (régime A, insert-only).
/// Aligné sur le contrat de création online : `type` en valeur wire majuscule,
/// `date` au format date-only `yyyy-MM-dd`, `poids` émis seulement s'il est non
/// nul, rattachement temporel **exclusif** (`sousPeriodeId` XOR `periodeScolaireId`).
/// `chapitreIds` voyage **intra-agrégat** (couverture, régime A donc immuable
/// après création) — émis seulement s'il est non vide. Le titre et le cadre
/// (`dureeMinutes`, `programme`, `consignes`) partent à la création ; un cadre
/// modifié ensuite part avec le sujet. La remise d'un DEVOIR part aussi à la
/// création ; elle n'est jamais émise pour un autre type (le serveur la
/// refuserait : `HOMEWORK_DELIVERY_ON_TEST`).
class EvaluationInputModel extends Equatable {
  final String id;
  final String coursId;
  final String type;
  final DateTime date;
  final double maxPoints;
  final int poids;
  final String? sousPeriodeId;
  final String? periodeScolaireId;
  final List<String> chapitreIds;
  final String? titre;
  final int? dureeMinutes;
  final List<String> programme;
  final String? consignes;
  final RemiseDevoir? remise;

  /// Créée sans être annoncée aux parents.
  final bool brouillon;
  final String? sourceEvaluationId;
  final bool variante;

  const EvaluationInputModel({
    required this.id,
    required this.coursId,
    required this.type,
    required this.date,
    required this.maxPoints,
    required this.poids,
    this.sousPeriodeId,
    this.periodeScolaireId,
    this.chapitreIds = const [],
    this.titre,
    this.dureeMinutes,
    this.programme = const [],
    this.consignes,
    this.remise,
    this.brouillon = false,
    this.sourceEvaluationId,
    this.variante = false,
  });

  /// Construit le volet depuis la ligne locale et son cadre. `evalDate` (epoch
  /// ms, ancré UTC à minuit à l'écriture) → `DateTime` UTC.
  factory EvaluationInputModel.fromRow(
    EvaluationRow row, {
    EvaluationSujetRow? sujet,
  }) => EvaluationInputModel(
    id: row.id,
    coursId: row.coursId,
    type: row.type,
    date: DateTime.fromMillisecondsSinceEpoch(row.evalDate, isUtc: true),
    maxPoints: row.maxPoints,
    poids: row.poids,
    sousPeriodeId: row.sousPeriodeId,
    periodeScolaireId: row.periodeScolaireId,
    chapitreIds: row.chapitreIds,
    titre: row.titre,
    dureeMinutes: sujet?.dureeMinutes,
    programme: sujet?.programme ?? const [],
    consignes: sujet?.consignes,
    remise: sujet?.remise,
    brouillon: row.brouillon,
    sourceEvaluationId: row.sourceEvaluationId,
    variante: row.variante,
  );

  factory EvaluationInputModel.fromJson(Map<String, dynamic> json) =>
      EvaluationInputModel(
        id: json['id'] as String,
        coursId: json['coursId'] as String,
        type: json['type'] as String,
        date: DateOnlyJsonHelper.fromJson(json['date'] as String),
        maxPoints: (json['maxPoints'] as num).toDouble(),
        poids: (json['poids'] as num?)?.toInt() ?? 1,
        sousPeriodeId: json['sousPeriodeId'] as String?,
        periodeScolaireId: json['periodeScolaireId'] as String?,
        chapitreIds:
            (json['chapitreIds'] as List<dynamic>?)?.whereType<String>().toList(
              growable: false,
            ) ??
            const [],
        titre: json['titre'] as String?,
        dureeMinutes: (json['dureeMinutes'] as num?)?.toInt(),
        programme:
            (json['programme'] as List<dynamic>?)?.whereType<String>().toList(
              growable: false,
            ) ??
            const [],
        consignes: json['consignes'] as String?,
        remise: json.containsKey('modeRemise')
            ? RemiseDevoir.fromJson(json)
            : null,
        brouillon: json['brouillon'] == true,
        sourceEvaluationId: json['sourceEvaluationId'] as String?,
        variante: json['variante'] == true,
      );

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'id': id,
      'coursId': coursId,
      'type': type,
      'date': DateOnlyJsonHelper.toJson(date),
      'maxPoints': maxPoints,
    };
    if (poids != 0) json['poids'] = poids;
    if (sousPeriodeId != null) json['sousPeriodeId'] = sousPeriodeId;
    if (periodeScolaireId != null) {
      json['periodeScolaireId'] = periodeScolaireId;
    }
    if (chapitreIds.isNotEmpty) json['chapitreIds'] = chapitreIds;
    if (titre != null) json['titre'] = titre;
    if (dureeMinutes != null) json['dureeMinutes'] = dureeMinutes;
    if (programme.isNotEmpty) json['programme'] = programme;
    if (consignes != null) json['consignes'] = consignes;
    final remise = this.remise;
    if (remise != null && type == _devoir) json.addAll(remise.toJson());
    if (brouillon) json['brouillon'] = true;
    if (sourceEvaluationId != null) {
      json['sourceEvaluationId'] = sourceEvaluationId;
      if (variante) json['variante'] = true;
    }
    return json;
  }

  static const String _devoir = 'DEVOIR';

  @override
  List<Object?> get props => [
    id,
    coursId,
    type,
    date,
    maxPoints,
    poids,
    sousPeriodeId,
    periodeScolaireId,
    chapitreIds,
    titre,
    dureeMinutes,
    programme,
    consignes,
    remise,
    brouillon,
    sourceEvaluationId,
    variante,
  ];
}

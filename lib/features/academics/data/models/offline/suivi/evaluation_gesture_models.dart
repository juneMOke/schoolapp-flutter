import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/date_only_json_helper.dart';
import 'package:school_app_flutter/core/helpers/epoch_iso_helper.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_fiche.dart';

/// Les valeurs d'un geste, telles qu'elles voyagent et telles que la tablette
/// les garde par-dessus celles du serveur tant que l'envoi n'est pas accusé.
abstract final class EvaluationGestureValues {
  static Map<String, dynamic> annonce({required bool annoncee}) => {
    'annoncee': annoncee,
  };

  static Map<String, dynamic> fiche(EvaluationFiche fiche) => {
    'type': fiche.type.toApiValue(),
    'date': DateOnlyJsonHelper.toJson(fiche.date),
    'poids': fiche.poids,
    'sousPeriodeId': fiche.sousPeriodeId,
    'periodeScolaireId': fiche.periodeScolaireId,
    'titre': fiche.titre,
    'chapitreIds': fiche.chapitreIds,
  };

  /// Lecture tolérante d'une colonne `*_pending` ; `null` si vide ou
  /// illisible (les valeurs du serveur restent alors affichées).
  static Map<String, dynamic>? decode(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}

/// Charge d'outbox d'un geste : `{evaluationId, authorId, clientUpdatedAt,
/// values}`. Le corps envoyé ([toBody]) met les valeurs à plat.
class EvaluationGesturePushModel extends Equatable {
  final String evaluationId;
  final String? authorId;

  /// Horloge du geste, en epoch ms.
  final int clientUpdatedAt;
  final Map<String, dynamic> values;

  const EvaluationGesturePushModel({
    required this.evaluationId,
    required this.clientUpdatedAt,
    required this.values,
    this.authorId,
  });

  factory EvaluationGesturePushModel.fromJsonString(String payload) {
    final json = jsonDecode(payload) as Map<String, dynamic>;
    return EvaluationGesturePushModel(
      evaluationId: json['evaluationId'] as String,
      authorId: json['authorId'] as String?,
      clientUpdatedAt: (json['clientUpdatedAt'] as num).toInt(),
      values: json['values'] as Map<String, dynamic>,
    );
  }

  String toJsonString() => jsonEncode({
    'evaluationId': evaluationId,
    'authorId': ?authorId,
    'clientUpdatedAt': clientUpdatedAt,
    'values': values,
  });

  Map<String, dynamic> toBody() => {
    'authorId': ?authorId,
    'clientUpdatedAt': EpochIsoHelper.toIso(clientUpdatedAt),
    ...values,
  };

  /// Les chapitres cités (fiche seulement).
  List<String> get chapitreIds =>
      (values['chapitreIds'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(growable: false);

  @override
  List<Object?> get props => [evaluationId, authorId, clientUpdatedAt, values];
}

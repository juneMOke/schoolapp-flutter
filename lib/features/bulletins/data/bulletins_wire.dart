import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_task.dart';

/// La lecture des réponses des bulletins, tolérante : un champ absent ou d'un
/// type inattendu se lit vide ; seul un bulletin sans `id` est écarté.
abstract final class BulletinsWire {
  static List<BulletinScelle> bulletins(Object? data) {
    final raw = switch (data) {
      List() => data,
      {'content': final List<dynamic> content} => content,
      _ => throw const FormatException('Liste des bulletins illisible.'),
    };
    return [
      for (final item in raw)
        if (item is Map) ?_bulletin(item.cast<String, dynamic>()),
    ];
  }

  static BulletinScelle? _bulletin(Map<String, dynamic> json) {
    final id = _string(json['id']);
    if (id == null) return null;
    final eleve = json['eleve'];
    final names = eleve is Map ? eleve.cast<String, dynamic>() : const {};
    return BulletinScelle(
      id: id,
      nom: _string(names['nom']) ?? '',
      postNom: _string(names['postNom']),
      prenom: _string(names['prenom']),
      rang: _int(json['rang']),
      pourcentage: _double(json['pourcentage']),
      numero: _string(json['numeroBulletin']),
      editiqueDocumentId: _string(json['editiqueDocumentId']),
      scelleLe: DateTime.tryParse(_string(json['scelleLe']) ?? '')?.toLocal(),
      empreinte: _string(json['empreinte'])?.toLowerCase(),
    );
  }

  /// Une tâche de clôture (202 du lancement, ou son suivi). [relance] vient
  /// du `Retry-After` de la réponse.
  static ClotureTask cloture(Object? data, {Duration? relance}) {
    if (data is! Map) {
      throw const FormatException('Réponse de clôture illisible.');
    }
    final json = data.cast<String, dynamic>();
    final id = _string(json['clotureId']) ?? _string(json['id']);
    if (id == null) {
      throw const FormatException('Clôture sans identifiant.');
    }
    final numeros = [
      for (final n in (json['numeros'] as List<dynamic>?) ?? const [])
        ?_string(n),
    ];
    final erreur = json['erreur'];
    final details = erreur is Map ? erreur.cast<String, dynamic>() : const {};
    return ClotureTask(
      id: id,
      statut: ClotureTaskStatut.fromApi(json['statut']),
      total: _count(json['total']),
      emis: _count(json['emis']),
      ignores: _count(json['ignores']),
      numeros: numeros,
      erreurCode: _string(details['code']),
      erreurMessage: _string(details['message']),
      relance: relance ?? AppConstants.bulletinsCloturePoll,
    );
  }

  /// `Retry-After` en secondes ; absent ou illisible : `null`.
  static Duration? retryAfter(String? header) {
    final seconds = int.tryParse(header?.trim() ?? '');
    if (seconds == null || seconds < 0) return null;
    return Duration(seconds: seconds);
  }

  /// Un nombre, ou la liste de ce qu'il compte.
  static int _count(Object? value) =>
      value is List ? value.length : _int(value) ?? 0;

  static String? _string(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static int? _int(Object? value) => switch (value) {
    int() => value,
    num() => value.toInt(),
    String() => int.tryParse(value.trim()),
    _ => null,
  };

  static double? _double(Object? value) => switch (value) {
    num() => value.toDouble(),
    String() => double.tryParse(value.trim().replaceAll(',', '.')),
    _ => null,
  };
}

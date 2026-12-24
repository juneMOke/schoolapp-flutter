import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cours.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_edition.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_remise_resultat.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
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
    final remplace = json['remplace'];
    final replaced = remplace is Map ? remplace.cast<String, dynamic>() : null;
    return BulletinScelle(
      id: id,
      studentId: _string(json['studentId']),
      nom: _string(names['nom']) ?? '',
      postNom: _string(names['postNom']),
      prenom: _string(names['prenom']),
      rang: _int(json['rang']),
      pourcentage: _double(json['pourcentage']),
      numero: _string(json['numeroBulletin']),
      editiqueDocumentId: _string(json['editiqueDocumentId']),
      scelleLe: DateTime.tryParse(_string(json['scelleLe']) ?? '')?.toLocal(),
      empreinte: _string(json['empreinte'])?.toLowerCase(),
      remisLe: _day(json['remisLe']),
      visibleParents: json['visibleParents'] == true,
      exAequo: json['exAequo'] == true,
      rectificatif: _int(json['rectificatif']),
      remplace: replaced == null
          ? null
          : BulletinRemplace(
              rectificatif: _int(replaced['rectificatif']),
              scelleLe: _instant(replaced['scelleLe']),
              documentId: _string(replaced['documentId']),
            ),
    );
  }

  /// « Avant de sceller » (`GET /bulletins/preparation`).
  static BulletinsPreparation preparation(Object? data) {
    if (data is! Map) {
      throw const FormatException('Préparation illisible.');
    }
    final json = data.cast<String, dynamic>();
    final parCours = [
      for (final raw in _list(json['parCours']))
        if (raw is Map && _string(raw['ligneBaremeId']) != null)
          PreparationCours(
            ligneBaremeId: _string(raw['ligneBaremeId'])!,
            libelle: _string(raw['libelle']) ?? '',
            colonne: PreparationColonne.fromApi(raw['colonne']),
            eleves: _count(raw['eleves']),
          ),
    ];
    final parEleve = [
      for (final raw in _list(json['parEleve']))
        if (raw is Map && _string(raw['studentId']) != null)
          PreparationEleve(
            studentId: _string(raw['studentId'])!,
            nom: _string(raw['nom']) ?? '',
            sansNote: raw['sansNote'] == true,
            // Un cours par nom : deux colonnes manquantes du même cours
            // (journalier et examen) ne le répètent pas.
            cours: {
              for (final c in _list(raw['cours']))
                if (c is Map) ?_string(c['ligneBaremeId']),
            }.toList(),
            cases: _list(raw['cours']).whereType<Map>().length,
          ),
    ];
    return BulletinsPreparation(
      total: _count(json['total']),
      complets: _count(json['complets']),
      bulletinsIncomplets: _count(json['bulletinsIncomplets']),
      elevesSansNote: _count(json['elevesSansNote']),
      examen: json['examen'] == true,
      parCours: parCours,
      parEleve: parEleve,
      aNumeroter: json['bulletinsANumeroter'] is num
          ? _count(json['bulletinsANumeroter'])
          : null,
      notesAZero: _count(json['notesAZero']),
      examensManquants: BulletinExamenManquant.of({
        'cours': json['examensManquants'],
      }),
    );
  }

  /// Les cours d'un bulletin scellé, dans l'ordre du bulletin.
  static List<BulletinCours> cours(Object? data) {
    if (data is! List) throw const FormatException('Bulletin illisible.');
    return [
      for (final raw in data)
        if (raw is Map)
          BulletinCours(
            libelle: _string(raw['libelle']) ?? '',
            pourcentage: _double(raw['pourcentage']),
          ),
    ];
  }

  /// Un lot de remises ou d'annulations : une issue par ligne.
  static RemiseResultat remises(Object? data) {
    if (data is! Map) {
      throw const FormatException('Réponse de remise illisible.');
    }
    return RemiseResultat([
      for (final raw in _list(data['resultats']))
        if (raw is Map && _string(raw['bulletinId']) != null)
          RemiseLigne(
            bulletinId: _string(raw['bulletinId'])!,
            statut: RemiseLigneStatut.fromApi(raw['statut'], raw['code']),
            remisLe: _day(raw['remisLe']),
          ),
    ]);
  }

  /// L'historique des pièces d'un bulletin, la plus récente d'abord.
  static List<BulletinEdition> editions(Object? data) {
    if (data is! List) {
      throw const FormatException('Historique illisible.');
    }
    return [
      for (final raw in data)
        if (raw is Map && _string(raw['documentId']) != null)
          BulletinEdition(
            documentId: _string(raw['documentId'])!,
            numero: _string(raw['numero']) ?? '',
            rectificatif: _int(raw['rectificatif']),
            scelleLe: _instant(raw['scelleLe']),
            statut: BulletinEditionStatut.fromApi(raw['statut']),
            annuleeLe: _instant(raw['annuleeLe']),
            motif: _string(raw['motif']),
            empreinte: _string(raw['empreinte'])?.toLowerCase(),
            remisLe: _day(raw['remisLe']),
          ),
    ];
  }

  static List<dynamic> _list(Object? value) => value is List ? value : const [];

  static DateTime? _instant(Object? value) =>
      DateTime.tryParse(_string(value) ?? '')?.toLocal();

  /// Un jour pur (`2027-04-15`), sans fuseau : il se lit tel quel.
  static DateTime? _day(Object? value) {
    final raw = _string(value);
    if (raw == null || raw.length < 10) return null;
    final day = DateTime.tryParse(raw.substring(0, 10));
    return day == null ? null : DateTime(day.year, day.month, day.day);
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
      gardes: _count(json['gardes']),
      rectificatifs: _count(json['rectificatifs']),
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

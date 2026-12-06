import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';

/// `GET /academics/palmares` → [Palmares]. Lève [FormatException] sur une
/// structure illisible ; une ligne d'élève sans identifiant est sautée.
abstract final class PalmaresWire {
  static Palmares parse(Map<String, dynamic> json) {
    final entete = _map(json['entete']);
    return Palmares(
      entete: PalmaresEntete(
        classe: _string(entete['classe']),
        titulaire: _nullableString(entete['titulaire']),
        anneeScolaire: _string(entete['anneeScolaire']),
        porteeLibelle: _string(entete['porteeLibelle']),
        effectif: _int(entete['effectif']),
        classes: _int(entete['classes']),
      ),
      parties: [
        for (final raw in _list(json['parties']))
          if (raw is Map<String, dynamic>) _partie(raw),
      ],
      maxTotal: _double(json['maxTotal']) ?? 0,
      eleves: [
        for (final raw in _list(json['eleves']))
          if (raw is Map<String, dynamic>) ?_eleve(raw),
      ],
    );
  }

  static PalmaresPartie _partie(Map<String, dynamic> json) => PalmaresPartie(
    id: _string(json['id']),
    libelle: _string(json['libelle']),
    branches: [
      for (final raw in _list(json['branches']))
        if (raw is Map<String, dynamic> && raw['ligneId'] is String)
          PalmaresBranche(
            ligneId: raw['ligneId'] as String,
            libelle: _string(raw['libelle']),
            libelleCourt:
                _nullableString(raw['libelleCourt']) ?? _string(raw['libelle']),
            max: _double(raw['max']) ?? 0,
          ),
    ],
  );

  static PalmaresEleve? _eleve(Map<String, dynamic> json) {
    final studentId = json['studentId'];
    if (studentId is! String || studentId.isEmpty) return null;
    final genre = json['genre'];
    final nonClasse = json['nonClasse'] == true;
    return PalmaresEleve(
      studentId: studentId,
      nom: _string(json['nom']),
      postnom: _nullableString(json['postnom']),
      prenom: _string(json['prenom']),
      genre: _genre(genre),
      totaux: {
        for (final raw in _list(json['totaux']))
          if (raw is Map<String, dynamic> && raw['ligneId'] is String)
            raw['ligneId'] as String: _double(raw['total']),
      },
      // Non classé : rien ne se montre, même si le serveur envoyait un chiffre.
      total: nonClasse ? null : _double(json['total']),
      pourcentage: nonClasse ? null : _double(json['pourcentage']),
      place: nonClasse ? null : _intOrNull(json['place']),
      exAequo: !nonClasse && json['exAequo'] == true,
      nonClasse: nonClasse,
    );
  }

  /// Une valeur inconnue ne fait pas tomber la classe entière : sexe inconnu.
  static ClassroomMemberGender? _genre(Object? raw) {
    if (raw is! String) return null;
    try {
      return ClassroomMemberGender.fromApiValue(raw);
    } on FormatException {
      return null;
    }
  }

  static Map<String, dynamic> _map(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    throw const FormatException('Palmarès : en-tête absent');
  }

  static List<dynamic> _list(Object? raw) =>
      raw is List<dynamic> ? raw : const [];

  static String _string(Object? raw) => raw is String ? raw : '';

  static String? _nullableString(Object? raw) =>
      raw is String && raw.trim().isNotEmpty ? raw : null;

  static int _int(Object? raw) => raw is num ? raw.toInt() : 0;

  static int? _intOrNull(Object? raw) => raw is num ? raw.toInt() : null;

  /// Les décimaux arrivent en nombre ou en chaîne (« 63.40 »).
  static double? _double(Object? raw) => switch (raw) {
    final num n => n.toDouble(),
    final String s => double.tryParse(s),
    _ => null,
  };
}

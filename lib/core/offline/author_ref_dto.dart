import 'package:school_app_flutter/core/helpers/json_fields.dart';

/// Un auteur tel que le serveur le descend : `{ "id": uuid, "name": "…" }`
/// (Dossier v2, contrat §2.8). [name] est déjà au format commun
/// « NOM POST-NOM Prénom » — la tablette l'affiche tel quel, sans le
/// reformater. `null` quand le compte est inconnu.
class AuthorRefDto {
  final String? id;
  final String? name;

  const AuthorRefDto({this.id, this.name});

  /// `null` si [raw] n'est pas un objet, ou s'il ne porte ni id ni nom.
  static AuthorRefDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    final name = raw.text('name');
    if (id == null && name == null) return null;
    return AuthorRefDto(id: id, name: name);
  }
}

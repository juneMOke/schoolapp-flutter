import 'package:equatable/equatable.dart';

/// Une réponse, et quand elle a été lue si elle vient de la copie de
/// l'appareil.
class Dated<T> extends Equatable {
  final T value;

  /// `null` = le serveur vient de la donner.
  final DateTime? savedAt;

  const Dated(this.value, {this.savedAt});

  bool get isCopy => savedAt != null;

  @override
  List<Object?> get props => [value, savedAt];
}

/// Les écoles qu'un compte peut ouvrir (`GET /my-schools`).
class MySchools extends Equatable {
  /// L'équipe ETEELO voit toutes les écoles clientes.
  final bool isPlatform;

  /// Le groupe commun à toutes ; `null` si elles n'en partagent pas un.
  final String? groupName;

  /// La dernière ouverte en tête.
  final List<MySchool> schools;

  const MySchools({
    required this.isPlatform,
    required this.groupName,
    required this.schools,
  });

  /// Une seule école : on y entre directement (R1).
  bool get needsChoice => isPlatform || schools.length > 1;

  MySchool? byId(String? id) {
    for (final school in schools) {
      if (school.id == id) return school;
    }
    return null;
  }

  /// La dernière ouverte, parmi celles qui l'ont déjà été.
  String? get lastOpenedId {
    MySchool? last;
    for (final school in schools) {
      final at = school.lastOpenedAt;
      if (at == null) continue;
      if (last == null || at.isAfter(last.lastOpenedAt!)) last = school;
    }
    return last?.id;
  }

  @override
  List<Object?> get props => [isPlatform, groupName, schools];
}

class MySchool extends Equatable {
  final String id;
  final String name;
  final String? municipality;
  final String? province;

  /// `null` pour l'équipe ETEELO, qui n'a pas de rôle dans l'école.
  final String? role;

  /// Titre affiché à la place du rôle (« Promoteur »).
  final String? title;
  final bool isDefault;
  final DateTime? lastOpenedAt;

  const MySchool({
    required this.id,
    required this.name,
    this.municipality,
    this.province,
    this.role,
    this.title,
    this.isDefault = false,
    this.lastOpenedAt,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    municipality,
    province,
    role,
    title,
    isDefault,
    lastOpenedAt,
  ];
}

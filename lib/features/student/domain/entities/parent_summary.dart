import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';

class ParentSummary {
  final String id;
  final String firstName;
  final String lastName;
  final String? surname;
  final String identificationNumber;
  final String? phoneNumber;
  final String email;
  final RelationshipType relationshipType;

  /// Tuteur à appeler en urgence **pour l'élève de ce dossier** — au plus un
  /// par élève. Comme [relationshipType], il décrit le couple (élève, tuteur)
  /// et non le tuteur : un même adulte peut l'être pour un enfant et pas pour
  /// son frère.
  final bool emergencyContact;

  /// Numéros secondaires (R11, au plus 2) ; [phoneNumber] est le principal.
  final List<String> secondaryPhones;

  /// Tuteur principal de l'élève de ce dossier. Aucun désigné : l'écran
  /// retombe sur le premier tuteur, comme le serveur.
  final bool primaryGuardian;

  const ParentSummary({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.surname,
    required this.identificationNumber,
    this.phoneNumber,
    required this.email,
    required this.relationshipType,
    this.emergencyContact = false,
    this.secondaryPhones = const [],
    this.primaryGuardian = false,
  });

  /// Tous les numéros, principal en tête.
  List<String> get allPhones => [
    if ((phoneNumber ?? '').trim().isNotEmpty) phoneNumber!.trim(),
    ...secondaryPhones,
  ];
}

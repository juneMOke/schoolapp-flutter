import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';
import 'package:school_app_flutter/features/student/domain/entities/parent_summary.dart';

class ParentItemValue extends Equatable {
  static final RegExp _emailRegExp = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  final String firstName;
  final String lastName;
  final String surname;
  final String phoneNumber;
  final String email;
  final RelationshipType relationshipType;

  /// Numéros secondaires (R11, au plus [maxSecondaryPhones]), tels que saisis
  /// (E.164 ou vide) ; [phoneNumber] est le principal.
  final List<String> secondaryPhones;

  /// R11 : trois numéros par tuteur, dont un principal.
  static const int maxPhones = 3;
  static const int maxSecondaryPhones = maxPhones - 1;

  const ParentItemValue({
    required this.firstName,
    required this.lastName,
    required this.surname,
    required this.phoneNumber,
    required this.email,
    required this.relationshipType,
    this.secondaryPhones = const [],
  });

  /// Les secondaires renseignés, vides écartés.
  List<String> get filledSecondaryPhones => [
    for (final phone in secondaryPhones)
      if (phone.trim().isNotEmpty) phone.trim(),
  ];

  /// Tous les numéros renseignés, principal en tête.
  List<String> get allPhones => [
    if (phoneNumber.trim().isNotEmpty) phoneNumber.trim(),
    ...filledSecondaryPhones,
  ];

  factory ParentItemValue.fromParent(ParentSummary parent) {
    return ParentItemValue(
      firstName: parent.firstName,
      lastName: parent.lastName,
      surname: parent.surname ?? '',
      // Le formulaire travaille sur des chaînes : `null` y devient `''`, et
      // c'est la couche d'écriture qui refait la distinction avant la base.
      phoneNumber: parent.phoneNumber ?? '',
      email: parent.email,
      relationshipType: parent.relationshipType,
      secondaryPhones: parent.secondaryPhones,
    );
  }

  ParentItemValue copyWith({
    String? firstName,
    String? lastName,
    String? surname,
    String? phoneNumber,
    String? email,
    RelationshipType? relationshipType,
    List<String>? secondaryPhones,
  }) {
    return ParentItemValue(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      surname: surname ?? this.surname,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      relationshipType: relationshipType ?? this.relationshipType,
      secondaryPhones: secondaryPhones ?? this.secondaryPhones,
    );
  }

  /// Validité de la fiche TELLE QU'ELLE A ÉTÉ CHARGÉE : sert au premier
  /// rendu, avant toute édition.
  bool get isValid => isValidAgainst(this);

  /// [initial] : la fiche au chargement. Un téléphone hérité non conforme
  /// n'est bloquant que si l'utilisateur y a touché — sur une fiche
  /// rattachée par « Rechercher un parent », les champs d'identité sont en
  /// lecture seule, et exiger un format qu'aucun champ ne permet de corriger
  /// figerait l'inscription.
  /// Rien de saisi : la carte vierge que l'assistant v2 ouvre d'office.
  bool get isBlank =>
      firstName.trim().isEmpty &&
      lastName.trim().isEmpty &&
      surname.trim().isEmpty &&
      phoneNumber.trim().isEmpty &&
      email.trim().isEmpty &&
      filledSecondaryPhones.isEmpty;

  bool isValidAgainst(ParentItemValue? initial) {
    final normalizedEmail = email.trim();
    // Seul le nom est exigé : prénom facultatif (le serveur range NULL).
    return lastName.trim().isNotEmpty &&
        isPhoneAcceptable(phoneNumber, initialPhone: initial?.phoneNumber) &&
        secondaryPhones.length <= maxSecondaryPhones &&
        secondaryPhones.every(
          (phone) => isPhoneAcceptable(
            phone,
            initialPhone: initial?.secondaryPhones.contains(phone) == true
                ? phone
                : null,
          ),
        ) &&
        // Un secondaire sans principal n'existe pas : « Rendre principal »
        // ou « Retirer » le règle.
        (phoneNumber.trim().isNotEmpty || filledSecondaryPhones.isEmpty) &&
        isEmailValid(normalizedEmail);
  }

  /// Le téléphone n'est plus obligatoire (V117), mais reste exigé **complet dès
  /// qu'il est entamé** : un numéro tronqué partirait en base et vers le backend
  /// en E.164 invalide — le CHECK serveur le refuse — sans moyen de rappeler le
  /// tuteur.
  ///
  /// Vide = acceptable. Ne rien mettre est une décision ; mettre la moitié d'un
  /// numéro est une faute de frappe, et les deux ne se traitent pas pareil.
  ///
  /// Seule autre exception, ci-dessus : la valeur héritée intacte.
  static bool isPhoneAcceptable(String rawPhone, {String? initialPhone}) {
    final normalized = rawPhone.trim();
    if (normalized.isEmpty) return true;
    // Longueur exacte du pays choisi, ou 8 à 15 chiffres (« Autre pays »).
    if (PhoneNumberFormat.isCompleteE164(normalized)) return true;
    return initialPhone != null && normalized == initialPhone.trim();
  }

  static bool isEmailValid(String rawEmail) {
    final normalized = rawEmail.trim();
    if (normalized.isEmpty) return true;
    return _emailRegExp.hasMatch(normalized);
  }

  Map<String, bool> changedComparedTo(ParentItemValue initial) {
    return <String, bool>{
      'firstName': firstName.trim() != initial.firstName.trim(),
      'lastName': lastName.trim() != initial.lastName.trim(),
      'surname': surname.trim() != initial.surname.trim(),
      'phoneNumber': phoneNumber.trim() != initial.phoneNumber.trim(),
      'email': email.trim() != initial.email.trim(),
      'relationshipType': relationshipType != initial.relationshipType,
      'secondaryPhones': !_samePhones(
        filledSecondaryPhones,
        initial.filledSecondaryPhones,
      ),
    };
  }

  static bool _samePhones(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  List<Object?> get props => <Object?>[
    firstName,
    lastName,
    surname,
    phoneNumber,
    email,
    relationshipType,
    secondaryPhones,
  ];
}

class ParentItemFormState extends Equatable {
  final bool valid;
  final bool dirty;
  final Map<String, bool> changedFields;

  const ParentItemFormState({
    required this.valid,
    required this.dirty,
    required this.changedFields,
  });

  const ParentItemFormState.initial()
    : valid = false,
      dirty = false,
      changedFields = const <String, bool>{};

  @override
  List<Object?> get props => <Object?>[valid, dirty, changedFields];
}

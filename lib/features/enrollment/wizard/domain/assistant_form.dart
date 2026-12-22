import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';

/// Étape 1 — qui inscrit-on (R2).
class AssistantIdentity extends Equatable {
  final String lastName;
  final String surname;
  final String firstName;

  /// `yyyy-MM-dd`, ou `null` tant qu'elle n'est pas saisie.
  final String? dateOfBirth;

  /// L'agent a coché « date inconnue » (avenant du 18/12) : la date reste
  /// `null`, l'inscription passe et le dossier est « à compléter »
  /// (BIRTH_DATE). Jamais stocké : relu d'une date vide sur un brouillon qui
  /// a dépassé l'identité.
  final bool birthDateUnknown;
  final String birthPlace;

  /// « Lieu de naissance inconnu » coché : même patron que
  /// [birthDateUnknown] (manque BIRTH_PLACE).
  final bool birthPlaceUnknown;
  final String? nationality;

  /// `MALE` / `FEMALE`, ou `null` (D1 : un brouillon peut naître sans).
  final String? gender;
  final bool formerStudent;

  const AssistantIdentity({
    this.lastName = '',
    this.surname = '',
    this.firstName = '',
    this.dateOfBirth,
    this.birthDateUnknown = false,
    this.birthPlace = '',
    this.birthPlaceUnknown = false,
    this.nationality,
    this.gender,
    this.formerStudent = false,
  });

  /// R3 : le brouillon existe dès que nom et post-nom sont saisis.
  bool get hasNames => lastName.trim().isNotEmpty && surname.trim().isNotEmpty;

  bool get isBlank =>
      lastName.trim().isEmpty &&
      surname.trim().isEmpty &&
      firstName.trim().isEmpty &&
      dateOfBirth == null &&
      !birthDateUnknown &&
      birthPlace.trim().isEmpty &&
      !birthPlaceUnknown &&
      gender == null;

  AssistantIdentity copyWith({
    String? lastName,
    String? surname,
    String? firstName,
    String? Function()? dateOfBirth,
    bool? birthDateUnknown,
    String? birthPlace,
    bool? birthPlaceUnknown,
    String? Function()? nationality,
    String? Function()? gender,
    bool? formerStudent,
  }) => AssistantIdentity(
    lastName: lastName ?? this.lastName,
    surname: surname ?? this.surname,
    firstName: firstName ?? this.firstName,
    dateOfBirth: dateOfBirth != null ? dateOfBirth() : this.dateOfBirth,
    birthDateUnknown: birthDateUnknown ?? this.birthDateUnknown,
    birthPlace: birthPlace ?? this.birthPlace,
    birthPlaceUnknown: birthPlaceUnknown ?? this.birthPlaceUnknown,
    nationality: nationality != null ? nationality() : this.nationality,
    gender: gender != null ? gender() : this.gender,
    formerStudent: formerStudent ?? this.formerStudent,
  );

  @override
  List<Object?> get props => [
    lastName,
    surname,
    firstName,
    dateOfBirth,
    birthDateUnknown,
    birthPlace,
    birthPlaceUnknown,
    nationality,
    gender,
    formerStudent,
  ];
}

/// Étape 2 — l'adresse (R7), complète avec commune ET quartier.
class AssistantAddress extends Equatable {
  final String? city;
  final String? district;
  final String? municipality;
  final String? neighborhood;
  final String address;

  const AssistantAddress({
    this.city,
    this.district,
    this.municipality,
    this.neighborhood,
    this.address = '',
  });

  bool get isBlank =>
      (district ?? '').isEmpty &&
      (municipality ?? '').isEmpty &&
      (neighborhood ?? '').isEmpty &&
      address.trim().isEmpty;

  AssistantAddress copyWith({
    String? city,
    String? district,
    String? municipality,
    String? neighborhood,
    String? address,
  }) => AssistantAddress(
    city: city ?? this.city,
    district: district ?? this.district,
    municipality: municipality ?? this.municipality,
    neighborhood: neighborhood ?? this.neighborhood,
    address: address ?? this.address,
  );

  @override
  List<Object?> get props => [
    city,
    district,
    municipality,
    neighborhood,
    address,
  ];
}

/// Étape 3 — l'an dernier (R8).
enum PreviousSchooling {
  /// Pas encore répondu.
  unknown,

  /// « Dans une autre école » (transfert).
  elsewhere,

  /// v2.2 (R8) : « Déjà chez nous » — son dossier de l'an dernier est
  /// rattaché ; l'année précédente se remplit depuis la cohorte N-1, et se
  /// range comme une autre école (`former_student` en plus).
  ourSchool,

  /// « C'est sa première école » : rien d'autre à remplir.
  firstSchool,
}

extension PreviousSchoolingX on PreviousSchooling {
  /// Une école l'an dernier, dont les champs se rangent (autre école ou
  /// chez nous).
  bool get carriesDetails =>
      this == PreviousSchooling.elsewhere ||
      this == PreviousSchooling.ourSchool;
}

class AssistantPreviousYear extends Equatable {
  final PreviousSchooling schooling;
  final String schoolName;
  final String? academicYear;

  /// Le cycle et le niveau choisis dans la liste de l'école : l'id reste sur
  /// la tablette (proposition R9), le nom part en texte.
  final String? levelGroupId;
  final String? levelGroupName;
  final String? levelId;
  final String? levelName;
  final double? rate;
  final int? rank;
  final bool? validated;

  const AssistantPreviousYear({
    this.schooling = PreviousSchooling.unknown,
    this.schoolName = '',
    this.academicYear,
    this.levelGroupId,
    this.levelGroupName,
    this.levelId,
    this.levelName,
    this.rate,
    this.rank,
    this.validated,
  });

  /// Les valeurs que lit la complétude (`DossierCompletenessInput`).
  List<Object?> get completenessValues => schooling.carriesDetails
      ? [
          schoolName,
          academicYear,
          levelGroupName,
          levelName,
          rate,
          rank,
          validated,
        ]
      : const [];

  bool get isBlank =>
      schooling == PreviousSchooling.unknown ||
      (schooling.carriesDetails &&
          !completenessValues.any(
            (v) => v != null && (v is! String || v.trim().isNotEmpty),
          ));

  AssistantPreviousYear copyWith({
    PreviousSchooling? schooling,
    String? schoolName,
    String? Function()? academicYear,
    String? Function()? levelGroupId,
    String? Function()? levelGroupName,
    String? Function()? levelId,
    String? Function()? levelName,
    double? Function()? rate,
    int? Function()? rank,
    bool? Function()? validated,
  }) => AssistantPreviousYear(
    schooling: schooling ?? this.schooling,
    schoolName: schoolName ?? this.schoolName,
    academicYear: academicYear == null ? this.academicYear : academicYear(),
    levelGroupId: levelGroupId == null ? this.levelGroupId : levelGroupId(),
    levelGroupName: levelGroupName == null
        ? this.levelGroupName
        : levelGroupName(),
    levelId: levelId == null ? this.levelId : levelId(),
    levelName: levelName == null ? this.levelName : levelName(),
    rate: rate == null ? this.rate : rate(),
    rank: rank == null ? this.rank : rank(),
    validated: validated == null ? this.validated : validated(),
  );

  @override
  List<Object?> get props => [
    schooling,
    schoolName,
    academicYear,
    levelGroupId,
    levelGroupName,
    levelId,
    levelName,
    rate,
    rank,
    validated,
  ];
}

/// Étape 4 — la classe demandée (R9).
class AssistantTarget extends Equatable {
  final String? academicYearId;
  final String? levelGroupId;
  final String? levelId;

  /// La classe a été choisie à la main : la proposition ne l'écrase plus.
  final bool manual;

  const AssistantTarget({
    this.academicYearId,
    this.levelGroupId,
    this.levelId,
    this.manual = false,
  });

  bool get isComplete =>
      (levelGroupId ?? '').isNotEmpty && (levelId ?? '').isNotEmpty;

  @override
  List<Object?> get props => [academicYearId, levelGroupId, levelId, manual];
}

/// L'ensemble de la saisie de l'assistant.
class AssistantForm extends Equatable {
  final AssistantIdentity identity;
  final AssistantAddress address;
  final AssistantPreviousYear previousYear;
  final AssistantTarget target;
  final List<ConfirmParentDraft> guardians;
  final List<String> reductionCodes;

  const AssistantForm({
    this.identity = const AssistantIdentity(),
    this.address = const AssistantAddress(),
    this.previousYear = const AssistantPreviousYear(),
    this.target = const AssistantTarget(),
    this.guardians = const [],
    this.reductionCodes = const [],
  });

  /// R16 : rien de saisi ⇒ la sortie ferme sans demander.
  bool get isBlank =>
      identity.isBlank &&
      address.isBlank &&
      previousYear.schooling == PreviousSchooling.unknown &&
      !target.isComplete &&
      guardians.isEmpty;

  AssistantForm copyWith({
    AssistantIdentity? identity,
    AssistantAddress? address,
    AssistantPreviousYear? previousYear,
    AssistantTarget? target,
    List<ConfirmParentDraft>? guardians,
    List<String>? reductionCodes,
  }) => AssistantForm(
    identity: identity ?? this.identity,
    address: address ?? this.address,
    previousYear: previousYear ?? this.previousYear,
    target: target ?? this.target,
    guardians: guardians ?? this.guardians,
    reductionCodes: reductionCodes ?? this.reductionCodes,
  );

  @override
  List<Object?> get props => [
    identity,
    address,
    previousYear,
    target,
    guardians,
    reductionCodes,
  ];
}

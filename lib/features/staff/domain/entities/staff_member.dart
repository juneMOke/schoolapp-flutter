import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_period.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_diploma.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';

/// Un agent du fichier du personnel : enseignant, administratif ou personnel
/// d'appui.
///
/// Ni montant ni pièce ici : ils ont leurs flux et leurs droits. La frise
/// [contracts] dit le statut à toute date, sans jamais dire combien.
class StaffMember extends Equatable {
  /// Uuid fabriqué par le poste qui a créé la fiche ; clé d'idempotence.
  final String id;

  /// `CF-AG-0048`, attribué par le serveur ; `null` tant qu'il ne l'a pas fait
  /// (« en attente »). Affiché tel quel, jamais construit ni découpé.
  final String? staffNumber;

  /// « PROV-AG-24189 », posé par la tablette qui a créé la fiche ; reste après
  /// l'envoi pour rappeler l'ancien (« ex-PROV-… »). Écran seulement.
  final String? provisionalNumber;

  final String lastName;
  final String? middleName;
  final String firstName;
  final StaffSex? sex;

  /// Jours `YYYY-MM-DD`.
  final String? birthDate;
  final String? entryDate;

  /// En E.164 une fois passé par le serveur.
  final String? phoneNumber;
  final String? email;

  final String? city;
  final String? district;
  final String? municipality;
  final String? neighborhood;
  final String? address;

  /// `null` pour une catégorie que ce poste ne connaît pas encore.
  final StaffCategory? category;
  final String? jobTitle;

  /// Le grade (`L2`, `G3`, `A2`…), texte libre ; `null` = la paie se rabat
  /// sur le niveau du premier diplôme.
  final String? grade;

  /// Matières qu'un enseignant déclare pouvoir tenir.
  final List<String> branches;
  final List<StaffDiploma> diplomas;

  /// La frise des contrats, sans montants, par date d'effet. Vide : « contrat
  /// à poser ».
  final List<StaffContractPeriod> contracts;

  final RecordSyncState syncState;

  /// Pourquoi le serveur a refusé la fiche.
  final String? syncError;

  const StaffMember({
    required this.id,
    required this.lastName,
    required this.firstName,
    required this.category,
    required this.syncState,
    this.staffNumber,
    this.provisionalNumber,
    this.middleName,
    this.sex,
    this.birthDate,
    this.entryDate,
    this.phoneNumber,
    this.email,
    this.city,
    this.district,
    this.municipality,
    this.neighborhood,
    this.address,
    this.jobTitle,
    this.grade,
    this.branches = const [],
    this.diplomas = const [],
    this.contracts = const [],
    this.syncError,
  });

  /// La même fiche, portant [periods] pour frise — celle du serveur, complétée
  /// à la lecture par les gestes de contrat encore en attente sur le poste.
  StaffMember withContracts(List<StaffContractPeriod> periods) => StaffMember(
    id: id,
    staffNumber: staffNumber,
    provisionalNumber: provisionalNumber,
    lastName: lastName,
    middleName: middleName,
    firstName: firstName,
    sex: sex,
    birthDate: birthDate,
    entryDate: entryDate,
    phoneNumber: phoneNumber,
    email: email,
    city: city,
    district: district,
    municipality: municipality,
    neighborhood: neighborhood,
    address: address,
    category: category,
    jobTitle: jobTitle,
    grade: grade,
    branches: branches,
    diplomas: diplomas,
    contracts: periods,
    syncState: syncState,
    syncError: syncError,
  );

  /// Le matricule à montrer : celui du serveur, à défaut le provisoire.
  String? get displayNumber => staffNumber ?? provisionalNumber;

  bool get hasProvisionalNumber =>
      staffNumber == null && provisionalNumber != null;

  /// « Nom Post-nom Prénom », l'ordre de l'état civil congolais.
  String get fullName => [
    lastName,
    middleName,
    firstName,
  ].where((part) => part != null && part.trim().isNotEmpty).join(' ');

  @override
  List<Object?> get props => [
    id,
    staffNumber,
    provisionalNumber,
    lastName,
    middleName,
    firstName,
    sex,
    birthDate,
    entryDate,
    phoneNumber,
    email,
    city,
    district,
    municipality,
    neighborhood,
    address,
    category,
    jobTitle,
    grade,
    branches,
    diplomas,
    contracts,
    syncState,
    syncError,
  ];
}

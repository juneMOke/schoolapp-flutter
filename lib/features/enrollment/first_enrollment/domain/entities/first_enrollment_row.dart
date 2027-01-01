import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';

/// L'état d'un dossier dans la liste (R2, contrat §2.2), un seul à la fois,
/// dans cet ordre.
enum DossierState { draft, deactivated, incomplete, complete }

/// Une ligne de la liste Première inscription : tout ce que l'écran affiche,
/// filtre et trie, lu sur la tablette (contrat §1).
class FirstEnrollmentRow extends Equatable {
  final String enrollmentId;
  final String studentId;
  final String enrollmentType;

  /// Nom, post-nom, prénom, dans l'ordre de l'identité (INS-09).
  final String lastName;
  final String surname;
  final String firstName;
  final bool isFemale;
  final DateTime? dateOfBirth;

  /// Classique (`CODE-2026-000137`, la clé) et annuel (`CODE-P4-000137`,
  /// celui qu'on affiche). Tous deux nuls avant la synchronisation.
  final String? classicMatricule;
  final String? annualMatricule;

  /// Date métier `yyyy-MM-dd`, et instant du guichet s'il est connu.
  final String enrollmentDate;
  final DateTime? recordedAt;

  final String? cycleId;
  final String? cycleName;
  final int cycleOrder;
  final String? levelId;
  final String? levelName;
  final int levelOrder;
  final String? classroomName;

  /// Tuteur principal, et son numéro principal.
  final String? guardianName;
  final String? guardianPhone;

  final bool isDraft;
  final DraftStage? draftStage;
  final DateTime? draftStartedAt;
  final bool isSuspended;
  final List<DossierGap> gaps;

  /// Un ancien élève, pour une école en module Réinscription (R1) : il a une
  /// inscription confirmée l'année d'avant (cohorte N-1). Tant que la
  /// cohorte n'est pas tirée en entier, le type du dossier en tient lieu.
  final bool isFormerStudent;

  /// Confirmé sur la tablette mais pas encore envoyé : ni matricule, ni
  /// fiche (contrat §4).
  final bool isUnsynced;

  /// Dossier achevé (`COMPLETED`). Une inscription commencée sur le web et
  /// restée en cours figure dans la liste, mais sa fiche ne s'imprime pas
  /// (avenant du 15/12, option a).
  final bool isCompleted;

  /// Jamais parti au serveur (`synced_at` nul). Une correction rouverte
  /// repasse en brouillon mais le serveur la connaît : elle ne s'efface pas.
  final bool isLocalOnly;

  const FirstEnrollmentRow({
    required this.enrollmentId,
    required this.studentId,
    required this.enrollmentType,
    required this.lastName,
    required this.surname,
    required this.firstName,
    required this.isFemale,
    required this.enrollmentDate,
    this.dateOfBirth,
    this.classicMatricule,
    this.annualMatricule,
    this.recordedAt,
    this.cycleId,
    this.cycleName,
    this.cycleOrder = 0,
    this.levelId,
    this.levelName,
    this.levelOrder = 0,
    this.classroomName,
    this.guardianName,
    this.guardianPhone,
    this.isDraft = false,
    this.draftStage,
    this.draftStartedAt,
    this.isSuspended = false,
    this.gaps = const [],
    this.isUnsynced = false,
    this.isCompleted = true,
    this.isFormerStudent = false,
    this.isLocalOnly = false,
  });

  DossierState get state {
    if (isDraft) return DossierState.draft;
    if (isSuspended) return DossierState.deactivated;
    if (gaps.isNotEmpty) return DossierState.incomplete;
    return DossierState.complete;
  }

  /// R3 : aucun tuteur avec un numéro complet, hors désactivés et brouillons.
  bool get isWithoutGuardian =>
      state == DossierState.incomplete && gaps.contains(DossierGap.guardian);

  /// Le matricule affiché : l'annuel, sinon le classique, sinon rien.
  String? get displayMatricule => annualMatricule ?? classicMatricule;

  /// Imprimable : confirmé et connu du serveur (contrat §4).
  bool get isPrintable => !isDraft && !isUnsynced && isCompleted;

  /// Se désactive : un dossier terminé (`COMPLETED`), pas encore désactivé ;
  /// le serveur refuse les autres (`ENROLLMENT_NOT_SUSPENDABLE`).
  bool get isSuspendable => !isDraft && !isSuspended && isCompleted;

  /// R15 (v2.2) : un brouillon que l'appareil seul connaît se supprime ;
  /// un élève inscrit se désactive (R11).
  bool get isDiscardable => isDraft && isLocalOnly;

  /// Sélectionnable (R10) : tout élève confirmé.
  bool get isSelectable => !isDraft;

  @override
  List<Object?> get props => [
    enrollmentId,
    studentId,
    enrollmentType,
    lastName,
    surname,
    firstName,
    isFemale,
    dateOfBirth,
    classicMatricule,
    annualMatricule,
    enrollmentDate,
    recordedAt,
    cycleId,
    cycleName,
    cycleOrder,
    levelId,
    levelName,
    levelOrder,
    classroomName,
    guardianName,
    guardianPhone,
    isDraft,
    draftStage,
    draftStartedAt,
    isSuspended,
    gaps,
    isUnsynced,
    isCompleted,
    isFormerStudent,
    isLocalOnly,
  ];
}

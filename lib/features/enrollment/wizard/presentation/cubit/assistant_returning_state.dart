import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidate.dart';

/// Où en est la sonde R5 pour l'identité saisie.
enum ReturningProbe {
  /// Pas encore interrogée (noms incomplets, reprise d'un brouillon).
  idle,

  /// Le serveur a répondu.
  answered,

  /// Hors ligne ou en échec : la sonde locale v1 prend le relais.
  unavailable,
}

/// Pourquoi un rattachement n'a pas abouti.
enum AttachFailure {
  /// Voie REACTIVATE : l'inscription de l'année n'est pas sur la tablette.
  notOnTablet,

  /// Lecture ou écriture locale en échec.
  failed,
}

/// Le dossier auquel la saisie est rattachée (R5).
class AssistantAttachment extends Equatable {
  final ReturnPath path;
  final String studentId;
  final String displayName;

  /// Le matricule classique : la clé, renvoyée au serveur.
  final String? matricule;

  /// Celui qu'on montre : l'annuel, le classique à défaut.
  final String? shownMatricule;

  /// `NEW_ENROLLMENT` / `RE_ENROLLMENT` du dossier écrit.
  final String enrollmentType;

  /// REACTIVATE : la date du dossier rouvert, gardée.
  final String? enrollmentDate;

  /// La photo ou des pièces prises avant le rattachement sont parties avec
  /// la saisie provisoire : le dossier garde les siennes, l'écran le dit.
  final bool filesDropped;

  const AssistantAttachment({
    required this.path,
    required this.studentId,
    required this.displayName,
    required this.enrollmentType,
    this.matricule,
    String? shownMatricule,
    this.enrollmentDate,
    this.filesDropped = false,
  }) : shownMatricule = shownMatricule ?? matricule;

  AssistantAttachment withFilesDropped() => AssistantAttachment(
    path: path,
    studentId: studentId,
    displayName: displayName,
    enrollmentType: enrollmentType,
    matricule: matricule,
    shownMatricule: shownMatricule,
    enrollmentDate: enrollmentDate,
    filesDropped: true,
  );

  /// REACTIVATE : la classe du dossier repris ne se change pas ici (422
  /// `LEVEL_CHANGE_NOT_SUPPORTED`).
  bool get targetFrozen => path == ReturnPath.reactivate;

  @override
  List<Object?> get props => [
    path,
    studentId,
    displayName,
    matricule,
    shownMatricule,
    enrollmentType,
    enrollmentDate,
    filesDropped,
  ];
}

/// L'état R5 de l'assistant : la fiche proposée, ce que le guichet en a dit.
class AssistantReturning extends Equatable {
  final ReturningProbe probe;

  /// La fiche montrée dans l'encadré (la désactivation la plus récente).
  final ReturningCandidate? candidate;

  /// « Ce n'est pas le même élève » : ces élèves ne sont plus proposés.
  final Set<String> dismissed;
  final AssistantAttachment? attached;
  final AttachFailure? failure;
  final bool busy;

  const AssistantReturning({
    this.probe = ReturningProbe.idle,
    this.candidate,
    this.dismissed = const {},
    this.attached,
    this.failure,
    this.busy = false,
  });

  /// L'encadré attend une réponse : « Continuer » reste sur l'Identité.
  bool get pending => candidate != null && attached == null;

  AssistantReturning copyWith({
    ReturningProbe? probe,
    ReturningCandidate? Function()? candidate,
    Set<String>? dismissed,
    AssistantAttachment? Function()? attached,
    AttachFailure? Function()? failure,
    bool? busy,
  }) => AssistantReturning(
    probe: probe ?? this.probe,
    candidate: candidate != null ? candidate() : this.candidate,
    dismissed: dismissed ?? this.dismissed,
    attached: attached != null ? attached() : this.attached,
    failure: failure != null ? failure() : this.failure,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [
    probe,
    candidate,
    dismissed,
    attached,
    failure,
    busy,
  ];
}

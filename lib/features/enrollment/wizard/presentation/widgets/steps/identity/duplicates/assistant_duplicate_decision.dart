import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';

/// « Enregistrer la correction » : rend `true` quand le dossier retrouvé est
/// corrigé.
typedef AssistantDuplicateCorrect =
    Future<bool> Function(
      EnrollmentDuplicateCandidate candidate,
      AssistantIdentity identity,
    );

/// Ce que la secrétaire décide dans la fenêtre des doublons (R6).
sealed class DuplicateDecision {
  const DuplicateDecision();

  /// « Revenir à la saisie » (ou fermeture).
  const factory DuplicateDecision.back() = DuplicateBack;

  /// « Ce n'est pas le même élève » / « Aucun de ces élèves : continuer ».
  const factory DuplicateDecision.notSame() = DuplicateNotSame;

  /// « C'est lui » : ouvrir, reprendre ou rattacher selon le dossier.
  const factory DuplicateDecision.itsThem(
    EnrollmentDuplicateCandidate candidate,
  ) = DuplicateItsThem;
}

class DuplicateBack extends DuplicateDecision {
  const DuplicateBack();
}

class DuplicateNotSame extends DuplicateDecision {
  const DuplicateNotSame();
}

class DuplicateItsThem extends DuplicateDecision {
  final EnrollmentDuplicateCandidate candidate;

  const DuplicateItsThem(this.candidate);
}

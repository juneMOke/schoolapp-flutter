import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_identity.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/probe_enrollment_duplicates_use_case.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form_mapper.dart';

/// Ce dont la fenêtre des doublons v2.2 a besoin (R5, R6) : la sonde locale
/// à la règle Q21, et la correction en place du dossier retrouvé.
class AssistantDuplicatePort {
  final ProbeEnrollmentDuplicatesUseCase _probe;
  final DossierRepository _dossier;

  const AssistantDuplicatePort({
    required ProbeEnrollmentDuplicatesUseCase probe,
    required DossierRepository dossier,
  }) : _probe = probe,
       _dossier = dossier;

  /// Les élèves aux mêmes nom et post-nom, et au même prénom ou à la même
  /// date (Q21). Un échec rend une liste vide : la sortie passe sans
  /// fenêtre.
  Future<List<EnrollmentDuplicateCandidate>> find({
    required EnrollmentIdentity typed,
    required String studentId,
    required String enrollmentId,
    String? academicYearId,
  }) async {
    final result = await _probe(
      typed: typed,
      studentId: studentId,
      enrollmentId: enrollmentId,
      academicYearId: academicYearId,
      familyNames: true,
    );
    return result.fold((_) => const [], (found) => found);
  }

  /// « Enregistrer la correction » (contrat §4a) : l'identité du dossier
  /// retrouvé, réécrite sous l'id de **son** inscription de l'année, par
  /// l'enregistrement du dossier v2 (journalisé au serveur). Les autres
  /// champs de son identité restent les siens.
  Future<bool> correct({
    required String enrollmentId,
    required String lastName,
    required String surname,
    required String firstName,
    String? dateOfBirth,
    String? gender,
  }) async {
    final loaded = await _dossier.load(enrollmentId);
    final view = loaded.fold((_) => null, (v) => v);
    if (view == null) return false;
    final form = AssistantFormMapper.formOf(
      view.detail,
      fallbackYearId: view.detail.enrollment.academicYearId,
    );
    final identity = form.identity.copyWith(
      lastName: lastName,
      surname: surname,
      firstName: firstName,
      dateOfBirth: () => dateOfBirth ?? form.identity.dateOfBirth,
      gender: () => gender ?? form.identity.gender,
    );
    final saved = await _dossier.save(
      DossierEdit(
        enrollmentId: enrollmentId,
        sections: const {DossierSection.identity},
        identity: identity,
        address: form.address,
        previousYear: form.previousYear,
      ),
    );
    return saved.isRight();
  }
}

/// Pour les tests : l'identité de la saisie, telle que la sonde la lit.
EnrollmentIdentity assistantTypedIdentity(AssistantIdentity id) =>
    EnrollmentIdentity(
      lastName: id.lastName,
      firstName: id.firstName,
      surname: id.surname,
      dateOfBirth: id.dateOfBirth ?? '',
    );

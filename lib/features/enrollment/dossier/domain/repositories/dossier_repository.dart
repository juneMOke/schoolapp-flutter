import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';

/// Un enregistrement du dossier (R5, R6) : la saisie des sections ouvertes.
///
/// Les valeurs des sections NON listées dans [sections] sont ignorées : la
/// relecture locale les garde telles qu'en base. Les tuteurs ne sont réécrits
/// que si [DossierSection.guardians] est listée.
class DossierEdit extends Equatable {
  final String enrollmentId;
  final Set<DossierSection> sections;
  final AssistantIdentity identity;
  final AssistantAddress address;

  /// [PreviousSchooling.firstSchool] ⇒ `firstSchooling = true` et les sept
  /// champs de l'année précédente vidés (contrat §3.1, refus 422 sinon).
  final AssistantPreviousYear previousYear;
  final List<ConfirmParentDraft> guardians;

  const DossierEdit({
    required this.enrollmentId,
    required this.sections,
    required this.identity,
    required this.address,
    required this.previousYear,
    this.guardians = const [],
  });

  @override
  List<Object?> get props => [
    enrollmentId,
    sections,
    identity,
    address,
    previousYear,
    guardians,
  ];
}

/// Lecture et enregistrement du dossier d'un élève inscrit, 100 % locaux.
abstract class DossierRepository {
  /// Le dossier complet tel que la tablette le connaît (Q3, Q4).
  Future<Either<Failure, DossierView>> load(String enrollmentId);

  /// Le dossier à relire : émet à chaque changement local qui le touche
  /// (enregistrement, accusé, tirage). Sert à « un manque comblé disparaît
  /// aussitôt » (R1, A2).
  Stream<void> changes(String enrollmentId);

  /// Enregistre [edit] **sur place**, en une transaction : colonnes des
  /// sections, manques recalculés, entrée d'outbox `outbox-enr-<id>`
  /// remplacée (avec `clientUpdatedAt`). L'inscription ne quitte jamais son
  /// statut confirmé (contrairement à la réédition v1).
  ///
  /// `Left(ValidationFailure)` : numéro de tuteur incomplet ou déjà pris
  /// (R-D3), contradictions de tuteurs ; rien n'est écrit.
  Future<Either<Failure, Unit>> save(DossierEdit edit);
}

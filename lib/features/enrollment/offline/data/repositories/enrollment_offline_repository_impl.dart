import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:school_app_flutter/core/formatters/text_capitalization_formatters.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_line.dart';
import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_dao_support.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_duplicate_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/known_student_identity.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_seed_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/parent_search_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_entities.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';

/// Implémentation offline-first : les écritures passent par la transaction
/// locale du DAO (retour immédiat) puis déclenchent un flush opportuniste ;
/// les lectures sont servies depuis sqflite.
class EnrollmentOfflineRepositoryImpl implements EnrollmentOfflineRepository {
  final EnrollmentReadDao _readDao;
  final EnrollmentDraftDao _draftDao;
  final EnrollmentSeedDao _seedDao;
  final ParentSearchDao _parentSearchDao;
  final EnrollmentDuplicateDao _duplicateDao;
  final IdGenerator _idGenerator;
  final SyncEngine _syncEngine;
  final CurrentUserContext? _currentUser;
  final int Function() _now;

  /// Lignes de réinscription par classe (R23), superposées à la cohorte.
  final ReenrollmentBatchDao? _batchDao;

  EnrollmentOfflineRepositoryImpl({
    required EnrollmentReadDao readDao,
    required EnrollmentDraftDao draftDao,
    required EnrollmentSeedDao seedDao,
    required ParentSearchDao parentSearchDao,
    required EnrollmentDuplicateDao duplicateDao,
    required IdGenerator idGenerator,
    required SyncEngine syncEngine,
    CurrentUserContext? currentUser,
    int Function()? now,
    ReenrollmentBatchDao? batchDao,
  }) : _batchDao = batchDao,
       _readDao = readDao,
       _draftDao = draftDao,
       _seedDao = seedDao,
       _parentSearchDao = parentSearchDao,
       _duplicateDao = duplicateDao,
       _idGenerator = idGenerator,
       _syncEngine = syncEngine,
       _currentUser = currentUser,
       _now = now ?? systemClock;

  // ── Wizard offline-first : brouillon local persisté (M1) ────────────────────

  @override
  DraftIds startDraft({String? existingStudentId}) => DraftIds(
    enrollmentId: _idGenerator.newId(),
    studentId: existingStudentId ?? _idGenerator.newId(),
  );

  @override
  Future<Either<Failure, DraftIds>> seedDraft(
    ConfirmEnrollmentDraft seed, {
    String? enrollmentId,
  }) async {
    try {
      final now = _now();
      // Garde anti double-réinscription (backstop DUR) : un seed FRAIS
      // (`enrollmentId` non fourni → nouvel uuid) pour un élève CANONIQUE
      // (`studentId` connu = RE) est refusé si un dossier local existe déjà pour
      // cet élève sur l'année cible. Indépendant de la superposition de la liste
      // (qui peut être périmée ou scoper une autre année) — l'année d'écriture
      // (`seed.academicYearId` = bootstrap) est la même que celle interrogée.
      final studentId = seed.studentId;
      if (enrollmentId == null && studentId != null) {
        final existing = await _readDao.findLocalDossierRefForStudentYear(
          studentId: studentId,
          academicYearId: seed.academicYearId,
        );
        if (existing != null) {
          return const Left(
            ValidationFailure(
              'Cet élève a déjà un dossier pour l\'année en cours',
            ),
          );
        }
      }
      final ids = DraftIds(
        enrollmentId: enrollmentId ?? _idGenerator.newId(),
        studentId: seed.studentId ?? _idGenerator.newId(),
      );

      final seeded = await _draftDao.seedDraft(
        student: StudentLocalModel(
          id: ids.studentId,
          firstName: seed.firstName,
          lastName: seed.lastName,
          surname: seed.surname,
          gender: seed.gender,
          dateOfBirth: seed.dateOfBirth,
          birthPlace: seed.birthPlace,
          nationality: seed.nationality,
          city: seed.city,
          district: seed.district,
          municipality: seed.municipality,
          neighborhood: seed.neighborhood,
          address: seed.address,
          matriculationNumber: seed.matriculationNumber,
          updatedAt: now,
        ),
        enrollment: EnrollmentLocalModel(
          id: ids.enrollmentId,
          studentId: ids.studentId,
          enrollmentType: seed.enrollmentType,
          status: seed.status,
          academicYearId: seed.academicYearId,
          schoolLevelId: seed.schoolLevelId,
          schoolLevelGroupId: seed.schoolLevelGroupId,
          enrollmentDate: seed.enrollmentDate,
          sourceRef: seed.sourceRef,
          previousSchoolName: seed.previousSchoolName,
          previousAcademicYear: seed.previousAcademicYear,
          previousSchoolLevelGroup: seed.previousSchoolLevelGroup,
          previousSchoolLevel: seed.previousSchoolLevel,
          previousSchoolLevelId: seed.previousSchoolLevelId,
          previousRate: seed.previousRate,
          previousRank: seed.previousRank,
          validatedPreviousYear: seed.validatedPreviousYear,
          formerStudent: seed.formerStudent,
          medicalNotes: seed.medicalNotes,
          transferReason: seed.transferReason,
          emitDocument: seed.emitDocument,
          updatedAt: now,
        ),
        // RE/PRE : id/isLinkedToExisting du draft (portés uniquement par
        // l'étape Tuteurs interactive) volontairement IGNORÉS ici — le seed
        // mint toujours son propre uuid et garde la dédup fratrie silencieuse
        // par téléphone (`enforcePhoneUniqueness: false` dans `seedDraft`).
        parents: seed.parents
            .map(
              (p) => ParentDraft(
                parent: ParentLocalModel(
                  id: _idGenerator.newId(),
                  firstName: p.firstName,
                  lastName: p.lastName,
                  surname: p.surname,
                  phoneNumber: p.phoneNumber,
                  email: p.email,
                  updatedAt: now,
                ),
                relationshipType: p.relationshipType,
                emergencyContact: p.emergencyContact,
                primaryGuardian: p.primaryGuardian,
              ),
            )
            .toList(),
        nowMs: now,
      );
      if (!seeded) {
        return const Left(
          ValidationFailure('Dossier local déjà confirmé (non ré-ouvrable)'),
        );
      }
      return Right(ids);
    } catch (e) {
      return Left(StorageFailure('Échec de l\'amorçage du brouillon : $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveDraftIdentity({
    required String enrollmentId,
    required String studentId,
    required String firstName,
    required String lastName,
    String? surname,
    required String gender,
    required String dateOfBirth,
    String? birthPlace,
    String? nationality,
    String? matriculationNumber,
    required String enrollmentType,
    required String status,
    required String academicYearId,
    String? schoolLevelId,
    String? schoolLevelGroupId,
    required String enrollmentDate,
    String? medicalNotes,
    String? reopenEnrollmentId,
  }) => _guardUnit(() async {
    final now = _now();
    await _draftDao.insertDraftStudent(
      StudentLocalModel(
        id: studentId,
        // Noms de personne enregistrés en majuscules, quelle que soit la
        // saisie (collée, préremplie, brouillon antérieur à la règle).
        firstName: toPersonNameCase(firstName)!,
        lastName: toPersonNameCase(lastName)!,
        surname: toPersonNameCase(surname),
        gender: gender,
        dateOfBirth: dateOfBirth,
        birthPlace: birthPlace,
        nationality: nationality,
        matriculationNumber: matriculationNumber,
        updatedAt: now,
      ),
      reopenEnrollmentId: reopenEnrollmentId,
    );
    await _draftDao.insertDraftEnrollment(
      EnrollmentLocalModel(
        id: enrollmentId,
        studentId: studentId,
        enrollmentType: enrollmentType,
        status: status,
        academicYearId: academicYearId,
        schoolLevelId: schoolLevelId,
        schoolLevelGroupId: schoolLevelGroupId,
        enrollmentDate: enrollmentDate,
        medicalNotes: medicalNotes,
        updatedAt: now,
      ),
      reopenEnrollmentId: reopenEnrollmentId,
      stage: DraftStage.identity,
    );
  });

  @override
  Future<Either<Failure, Unit>> saveDraftAddress({
    required String studentId,
    String? city,
    String? district,
    String? municipality,
    String? neighborhood,
    String? address,
    String? reopenEnrollmentId,
  }) => _guardUnit(
    () => _draftDao.updateDraftStudentColumns(
      studentId,
      <String, Object?>{
        'city': ?city,
        'district': ?district,
        'municipality': ?municipality,
        'neighborhood': ?neighborhood,
        'address': ?address,
      },
      nowMs: _now(),
      reopenEnrollmentId: reopenEnrollmentId,
      stage: DraftStage.address,
    ),
  );

  /// **Remplacement du bloc, pas mise à jour partielle.** Les sept champs
  /// s'écrivent tels qu'ils arrivent, `null` compris — sans quoi une moyenne
  /// saisie par erreur ne pourrait plus jamais être effacée : l'étape envoie
  /// alors `null`, l'omission garderait l'ancienne valeur, et le champ vidé à
  /// l'écran resterait rempli en base. C'est la contrepartie du bloc devenu
  /// facultatif, et la même sémantique que le PUT du serveur.
  ///
  /// L'unique appelant est l'étape Antécédents, qui envoie le bloc entier à
  /// chaque enregistrement — un appel partiel effacerait donc ce qu'il ne dit
  /// pas, et n'a pas de sens ici.
  ///
  /// Deux champs y échappent, chacun pour sa raison. `transferReason` parce
  /// que cette étape ne le saisit pas (elle passe toujours `null`) : l'écrire
  /// viderait un motif de transfert posé ailleurs. `formerStudent` parce que
  /// sa colonne est NOT NULL — omis, il garde sa valeur.
  @override
  Future<Either<Failure, Unit>> saveDraftPreviousAcademic({
    required String enrollmentId,
    String? previousSchoolName,
    String? previousAcademicYear,
    String? previousSchoolLevelGroup,
    String? previousSchoolLevel,
    double? previousRate,
    int? previousRank,
    bool? validatedPreviousYear,
    bool? formerStudent,
    String? transferReason,
    String? reopenEnrollmentId,
    String? previousSchoolLevelId,
    bool writePreviousSchoolLevelId = false,
    bool? firstSchooling,
  }) => _guardUnit(() {
    final validated = validatedPreviousYear == null
        ? null
        : (validatedPreviousYear ? 1 : 0);
    // Un champ vide (« » ou blancs) vaut absence : écrit `null`, il ne compte
    // pas comme une année précédente saisie (sinon la réédition v1 d'un
    // dossier « Première scolarisation » ferait tomber le drapeau).
    final schoolName = _blankToNull(previousSchoolName);
    final academicYear = _blankToNull(previousAcademicYear);
    final levelGroup = _blankToNull(previousSchoolLevelGroup);
    final level = _blankToNull(previousSchoolLevel);
    final anyPrevious = <Object?>[
      schoolName,
      academicYear,
      levelGroup,
      level,
      previousRate,
      previousRank,
      validatedPreviousYear,
    ].any((v) => v != null);
    // Q9 : un drapeau vrai ne coexiste jamais avec une année précédente
    // (refus 422 sinon) ; un appelant muet qui en saisit une le fait tomber.
    final firstSchoolingValue = firstSchooling ?? (anyPrevious ? false : null);
    return _draftDao.updateDraftEnrollmentColumns(
      enrollmentId,
      <String, Object?>{
        'previous_school_name': schoolName,
        'previous_academic_year': academicYear,
        'previous_school_level_group': levelGroup,
        'previous_school_level': level,
        'previous_rate': previousRate,
        'previous_rank': previousRank,
        'validated_previous_year': validated,
        if (formerStudent != null) 'former_student': formerStudent ? 1 : 0,
        'transfer_reason': ?transferReason,
        if (writePreviousSchoolLevelId)
          'previous_school_level_id': previousSchoolLevelId,
        if (firstSchoolingValue != null)
          'first_schooling': firstSchoolingValue ? 1 : 0,
      },
      nowMs: _now(),
      reopenEnrollmentId: reopenEnrollmentId,
      stage: DraftStage.previousYear,
    );
  });

  @override
  Future<Either<Failure, Unit>> markDraftStage({
    required String enrollmentId,
    required DraftStage stage,
  }) =>
      _guardUnit(() => _draftDao.markStage(enrollmentId, stage, nowMs: _now()));

  @override
  Future<Either<Failure, Unit>> markNotDuplicate(String enrollmentId) =>
      _guardUnit(() => _draftDao.markNotDuplicate(enrollmentId));

  @override
  Future<Either<Failure, Unit>> saveDraftTargetAcademic({
    required String enrollmentId,
    String? schoolLevelId,
    String? schoolLevelGroupId,
    String? reopenEnrollmentId,
  }) => _guardUnit(
    () => _draftDao.updateDraftEnrollmentColumns(
      enrollmentId,
      <String, Object?>{
        'school_level_id': ?schoolLevelId,
        'school_level_group_id': ?schoolLevelGroupId,
      },
      nowMs: _now(),
      reopenEnrollmentId: reopenEnrollmentId,
      stage: DraftStage.target,
    ),
  );

  /// Étape Tuteurs : id porté par l'UI (jamais miné ici, contrairement à
  /// [seedDraft]), garde d'unicité téléphone ACTIVE (`enforcePhoneUniqueness`)
  /// — un doublon avec un autre parent devient un
  /// [DuplicateParentPhoneFailure] au lieu d'une fusion silencieuse.
  @override
  Future<Either<Failure, Unit>> saveDraftGuardians({
    required String studentId,
    required List<ConfirmParentDraft> parents,
    String? reopenEnrollmentId,
  }) async {
    final now = _now();
    final drafts = parents.map((p) {
      // Fallback défensif : id toujours fourni en pratique depuis l'étape
      // Tuteurs. S'il manquait, on mint un id NEUF — donc jamais lié à
      // une fiche existante, quoi qu'ait dit isLinkedToExisting (sinon
      // upsertDraftGuardianParent lui ferait confiance sans vérification
      // et créerait un lien orphelin garanti vers un id qui n'a jamais
      // existé dans `parents`).
      final resolvedId = p.id;
      final isFallbackId = resolvedId == null;
      return ParentDraft(
        parent: ParentLocalModel(
          id: resolvedId ?? _idGenerator.newId(),
          firstName: toPersonNameCase(p.firstName)!,
          lastName: toPersonNameCase(p.lastName)!,
          surname: toPersonNameCase(p.surname),
          phoneNumber: p.phoneNumber,
          email: p.email,
          updatedAt: now,
        ),
        relationshipType: p.relationshipType,
        linkedToExisting: isFallbackId ? false : p.isLinkedToExisting,
        emergencyContact: p.emergencyContact,
        secondaryPhones: p.secondaryPhones,
        primaryGuardian: p.primaryGuardian,
      );
    }).toList();

    try {
      await _draftDao.replaceDraftParents(
        studentId,
        drafts,
        nowMs: now,
        enforcePhoneUniqueness: true,
        reopenEnrollmentId: reopenEnrollmentId,
        stage: DraftStage.guardians,
      );
      return const Right(unit);
    } on ParentPhoneConflictException catch (e) {
      return Left(
        DuplicateParentPhoneFailure(
          e.phoneNumber,
          existingParentId: e.existingParentId,
        ),
      );
    } on AmbiguousEmergencyContactException {
      // Typée, jamais rabattue sur un `StorageFailure` : l'écran doit pouvoir
      // dire QUOI corriger. Une panne de stockage et une saisie contradictoire
      // n'appellent pas la même phrase.
      return const Left(AmbiguousEmergencyContactFailure());
    } on GuardianInputContradictionException catch (e) {
      return Left(GuardianInputContradictionFailure(e.code, phone: e.phone));
    } catch (e) {
      return Left(
        StorageFailure('Échec de l\'enregistrement du brouillon : $e'),
      );
    }
  }

  /// Recherche locale de tuteurs (popin "Rechercher un parent"), lecture
  /// seule — voir [EnrollmentOfflineRepository.searchParents].
  @override
  Future<Either<Failure, List<LocalParent>>> searchParents({
    String? firstName,
    String? lastName,
    String? surname,
    String? phoneNumber,
    int limit = 20,
  }) => _guardRead(
    () => _parentSearchDao.search(
      firstName: firstName,
      lastName: lastName,
      surname: surname,
      phoneNumber: phoneNumber,
      limit: limit,
    ),
  );

  @override
  Future<Either<Failure, LocalEnrollmentDetail>> getDraftDetail(
    String enrollmentId,
  ) => getDetail(enrollmentId);

  @override
  Future<Either<Failure, Unit>> finalizeDraft({
    required String enrollmentId,
    bool emitDocument = true,
    String? finalStatus,
  }) async {
    try {
      final now = _now();
      final document = emitDocument
          ? GeneratedDocumentLocalModel(
              id: _idGenerator.newId(),
              docDomain: 'ENROLLMENT',
              enrollmentId: enrollmentId,
              docType: 'AI',
              number: 'PROV-${enrollmentId.substring(0, 8).toUpperCase()}',
              createdAt: now,
            )
          : null;
      final ok = await _draftDao.finalizeDraft(
        enrollmentId,
        document: document,
        emitDocument: emitDocument,
        authorId: _currentUser?.uid, // estampillage authorId (ADR-010 D-05)
        nowMs: now,
        finalStatus: finalStatus,
      );
      if (!ok) {
        return const Left(
          NotFoundFailure('Brouillon introuvable ou déjà confirmé'),
        );
      }
      // Flush opportuniste (n'attend pas l'ACK : retour UI immédiat).
      unawaited(_syncEngine.flush());
      return const Right(unit);
    } catch (e) {
      return Left(StorageFailure('Échec de la confirmation locale : $e'));
    }
  }

  /// Encapsule une écriture locale sans valeur de retour en `Either` (parité
  /// avec `_guardList` : StorageFailure sur exception).
  Future<Either<Failure, Unit>> _guardUnit(Future<void> Function() run) async {
    try {
      await run();
      return const Right(unit);
    } catch (e) {
      return Left(
        StorageFailure('Échec de l\'enregistrement du brouillon : $e'),
      );
    }
  }

  @override
  Future<Either<Failure, List<LocalEnrollmentListItem>>> getEnrollments({
    String? status,
    String? academicYearId,
    String? enrollmentType,
  }) => _guardList(
    () => _readDao.getEnrollments(
      status: status,
      academicYearId: academicYearId,
      enrollmentType: enrollmentType,
    ),
  );

  @override
  Future<Either<Failure, List<LocalEnrollmentListItem>>> searchByAcademicInfo({
    String? status,
    String? academicYearId,
    String? schoolLevelId,
    String? schoolLevelGroupId,
    String? enrollmentType,
  }) => _guardList(
    () => _readDao.searchByAcademicInfo(
      status: status,
      academicYearId: academicYearId,
      schoolLevelId: schoolLevelId,
      schoolLevelGroupId: schoolLevelGroupId,
      enrollmentType: enrollmentType,
    ),
  );

  @override
  Future<Either<Failure, List<LocalEnrollmentListItem>>>
  searchCurrentYearEnrolledByAcademicInfo({
    String? academicYearId,
    String? schoolLevelId,
    String? schoolLevelGroupId,
    bool includeSuspended = false,
  }) => _guardList(() async {
    // Année passée par l'appelant (bootstrap Facturation) sinon année courante
    // locale. Non résolue (référentiel non pullé) → aucun résultat : la
    // recherche est intrinsèquement scopée à une année.
    final yearId = academicYearId ?? await _seedDao.findCurrentAcademicYearId();
    if (yearId == null) return const <LocalEnrollmentListItem>[];
    return _readDao.searchEnrolledByAcademicInfo(
      academicYearId: yearId,
      schoolLevelId: schoolLevelId,
      schoolLevelGroupId: schoolLevelGroupId,
      includeSuspended: includeSuspended,
    );
  });

  @override
  Future<Either<Failure, LocalDossierRef?>> probeLocalReenrollmentDossier({
    required String studentId,
    required String academicYearId,
  }) => _guardRead(
    () => _readDao.findLocalDossierRefForStudentYear(
      studentId: studentId,
      academicYearId: academicYearId,
    ),
  );

  @override
  Future<Either<Failure, bool>> isStudentKnownToServer(String studentId) =>
      _guardRead(() => _readDao.isStudentKnownToServer(studentId));

  @override
  Future<Either<Failure, List<KnownStudentIdentity>>> loadDuplicateProbeCorpus({
    required String studentId,
    required String enrollmentId,
    String? academicYearId,
  }) => _guardRead(() async {
    // Année non fournie → l'année courante locale. Non résolue (référentiel
    // non pullé), la source « dossiers de l'année » est sautée plutôt que
    // devinée : interroger sans scope mélangerait les exercices, et une autre
    // école avec eux — `enrollments` n'a pas de `school_id`, l'année est la
    // seule prise.
    final yearId = academicYearId ?? await _seedDao.findCurrentAcademicYearId();

    final currentYear = yearId == null
        ? const <KnownStudentIdentity>[]
        : await _duplicateDao.currentYearIdentities(
            academicYearId: yearId,
            excludedStudentId: studentId,
            excludedEnrollmentId: enrollmentId,
          );

    // La cohorte N-1 parle même sans année résolue : elle est bornée par
    // construction (le pull la remplace en bloc), et c'est elle qui porte le
    // signal le plus utile — « cet enfant relève de la Réinscription ».
    final cohort = await _duplicateDao.previousYearCohortIdentities(
      excludedStudentId: studentId,
    );

    return [...currentYear, ...cohort];
  });

  @override
  Future<Either<Failure, ReenrollmentSearchResult>> searchReenrollmentCohort({
    String? schoolLevelId,
    String? schoolLevelGroupId,
  }) => _guardRead(() async {
    final candidates = await _seedDao.searchReenrollmentCandidates(
      schoolLevelId: schoolLevelId,
      schoolLevelGroupId: schoolLevelGroupId,
    );
    // Superposition scopée à l'année COURANTE : sinon le dossier N-1 (terminé)
    // d'un élève masquerait à tort son candidat de réinscription pour l'année
    // N. Année non résolue (référentiel non pullé) → aucun overlay (le vivier
    // s'affiche seul, tap → seed).
    final currentYearId = await _seedDao.findCurrentAcademicYearId();
    final localDossiers = currentYearId == null
        ? const <LocalEnrollmentListItem>[]
        : await _readDao.getEnrollments(academicYearId: currentYearId);
    final batchDao = _batchDao;
    final batchLines = currentYearId == null || batchDao == null
        ? const <String, ReenrollmentBatchLine>{}
        : await batchDao.linesOfStudents(
            candidates.map((c) => c.studentId),
            academicYearId: currentYearId,
          );
    return ReenrollmentSearchResult(
      candidates: candidates,
      localDossiers: localDossiers,
      batchLines: batchLines,
      targetAcademicYearId: currentYearId,
    );
  });

  @override
  Future<Either<Failure, PreEnrollmentSearchResult>> searchPreEnrollmentCohort({
    String? schoolLevelId,
    String? schoolLevelGroupId,
  }) => _guardRead(() async {
    final candidates = await _seedDao.searchPreEnrollmentCandidates(
      schoolLevelId: schoolLevelId,
      schoolLevelGroupId: schoolLevelGroupId,
    );
    // Même principe que searchReenrollmentCohort : superposition scopée à
    // l'année COURANTE, sinon un dossier PRE d'une autre année masquerait à
    // tort le candidat pour l'année N.
    final currentYearId = await _seedDao.findCurrentAcademicYearId();
    final localDossiers = currentYearId == null
        ? const <LocalEnrollmentListItem>[]
        : await _readDao.getEnrollments(academicYearId: currentYearId);
    return PreEnrollmentSearchResult(
      candidates: candidates,
      localDossiers: localDossiers,
    );
  });

  @override
  Future<Either<Failure, LocalEnrollmentDetail>> getDetail(
    String enrollmentId,
  ) => _guardReadRequired(
    () => _readDao.getDetail(enrollmentId),
    notFoundMessage: 'Dossier introuvable en local',
  );

  @override
  Future<Either<Failure, ReenrollmentCandidate>> getReenrollmentCandidate(
    String studentId,
  ) => _guardReadRequired(
    () => _seedDao.findReenrollmentCandidateByStudentId(studentId),
    notFoundMessage: 'Candidat de réinscription introuvable en local',
  );

  @override
  Future<Either<Failure, PreEnrollmentCandidate>> getPreEnrollment(
    String preEnrollmentId,
  ) => _guardReadRequired(
    () => _seedDao.findPreEnrollmentById(preEnrollmentId),
    notFoundMessage: 'Préinscription introuvable en local',
  );

  Future<Either<Failure, List<LocalEnrollmentListItem>>> _guardList(
    Future<List<LocalEnrollmentListItem>> Function() run,
  ) => _guardRead(run);

  /// Encapsule une lecture locale en `Either` : StorageFailure sur exception
  /// (parité avec les écritures). Un `null` est propagé tel quel (résultat
  /// licite — ex. sonde « aucun dossier »).
  Future<Either<Failure, T>> _guardRead<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } catch (e) {
      return Left(StorageFailure('Lecture locale impossible : $e'));
    }
  }

  /// Variante « présence requise » : un résultat `null` devient un
  /// NotFoundFailure porteur de [notFoundMessage].
  Future<Either<Failure, T>> _guardReadRequired<T>(
    Future<T?> Function() run, {
    required String notFoundMessage,
  }) async {
    try {
      final value = await run();
      if (value == null) return Left(NotFoundFailure(notFoundMessage));
      return Right(value);
    } catch (e) {
      return Left(StorageFailure('Lecture locale impossible : $e'));
    }
  }

  /// `null` pour une chaîne vide ou faite de blancs.
  static String? _blankToNull(String? value) =>
      value == null || value.trim().isEmpty ? null : value;
}

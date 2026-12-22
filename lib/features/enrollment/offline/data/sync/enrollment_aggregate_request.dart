import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_outbox_payload.dart';

/// Charge réseau du `POST /api/v1/sync/enrollments` (contrat
/// `EnrollmentAggregateRequest`), dérivée de la commande figée au moment du push.
/// Le contrat porte l'identité snapshottée + `studentId` sur l'`enrollment`, et
/// le tuteur par `id` provisoire (remappé dans la réponse).
class EnrollmentAggregateRequest {
  final EnrollmentCommand command;

  const EnrollmentAggregateRequest(this.command);

  Map<String, dynamic> toJson() {
    final s = command.student;
    final e = command.enrollment;
    return <String, dynamic>{
      // authorId au top-level (ADR-010 D-05) : recopié depuis la commande figée.
      if (command.authorId != null) 'authorId': command.authorId,
      // L'instant de l'enregistrement local (Dossier v2, contrat §2.3) :
      // date la ligne du journal, ne change pas la règle d'écriture.
      'clientUpdatedAt': ?command.clientUpdatedAt,
      'enrollment': <String, dynamic>{
        'id': e.id,
        'studentId': s.id,
        'schoolLevelId': e.schoolLevelId,
        'schoolLevelGroupId': e.schoolLevelGroupId,
        'academicYearId': e.academicYearId,
        'enrollmentType': e.enrollmentType,
        'status': e.status,
        'enrollmentDate': e.enrollmentDate,
        // identité snapshottée (exigée sur l'enrollment par le contrat). Le
        // prénom est facultatif (R2) : `null` quand vide, jamais `''` — le
        // serveur le contraint « NULL ou non vide ».
        'firstName': _nullIfBlank(s.firstName),
        'lastName': s.lastName,
        'surname': s.surname,
        // Date inconnue (avenant du 18/12) : `null`, jamais `''` ni une
        // fausse date — le serveur en fait un manque BIRTH_DATE.
        'dateOfBirth': _nullIfBlank(s.dateOfBirth),
        'gender': s.gender,
        'previousSchoolName': e.previousSchoolName,
        'previousAcademicYear': e.previousAcademicYear,
        'previousSchoolLevelGroup': e.previousSchoolLevelGroup,
        'previousSchoolLevel': e.previousSchoolLevel,
        'transferReason': e.transferReason,
        'previousRate': e.previousRate,
        'previousRank': e.previousRank,
        'validatedPreviousYear': e.validatedPreviousYear,
        'formerStudent': e.formerStudent,
        'medicalNotes': e.medicalNotes,
        // RE = matricule, PRE = id préinscription, NEW = null (posé au seed
        // du brouillon, transporté par le payload outbox).
        'sourceRef': e.sourceRef,
        // Réductions déclarées au guichet (ADR-021 V1) — omis quand vide : un
        // `[]` systématique dirait « retire tout » à un serveur qui ne porte
        // pas encore le champ, et le dira demain à celui qui le porte.
        if (e.reductionCodes.isNotEmpty) 'reductionCodes': e.reductionCodes,
        // L'instant du guichet (TDB v2, contrat §1) : omis quand inconnu, le
        // serveur range alors l'inscription en « heure inconnue ».
        'recordedAt': ?e.recordedAt,
        // Q9 : toujours porté par un payload neuf (O3) ; omis pour un payload
        // d'avant v203, et le serveur garde alors la valeur rangée (§3.1).
        'firstSchooling': ?e.firstSchooling,
      },
      'student': <String, dynamic>{
        'id': s.id,
        'firstName': _nullIfBlank(s.firstName),
        'lastName': s.lastName,
        'surname': s.surname,
        'gender': s.gender,
        'dateOfBirth': _nullIfBlank(s.dateOfBirth),
        // Lieu inconnu (avenant du 18/12) : `null`, jamais `''`.
        'birthPlace': _nullIfBlank(s.birthPlace),
        // Avenant A1 (contrat v2.2) : jamais `null` (valeur gardée par le
        // serveur) ; une nationalité vidée part en `''`, ce qui l'efface.
        'nationality': s.nationality.trim(),
        'city': s.city,
        'district': s.district,
        'municipality': s.municipality,
        'neighborhood': s.neighborhood,
        'address': s.address,
        'schoolLevelId': e.schoolLevelId,
        'schoolLevelGroupId': e.schoolLevelGroupId,
        // v2.2 (contrat §4c) : lève POSSIBLE_DUPLICATE_STUDENT, jamais
        // DUPLICATE_STUDENT ; omis tant que rien n'a été écarté.
        'confirmedNotDuplicate': ?e.confirmedNotDuplicate,
      },
      'parents': command.parents
          .map(
            (p) => <String, dynamic>{
              'id': p.clientId,
              'firstName': _nullIfBlank(p.firstName),
              'lastName': p.lastName,
              'surname': p.surname ?? p.lastName,
              // **Omis quand nul, jamais aplati en `''`.** Le serveur accepte
              // le tuteur sans numéro depuis la V117, mais une chaîne vide n'y
              // est pas « pas de numéro » : elle échouerait au CHECK E.164, et
              // pire, elle deviendrait une clé que tous les tuteurs sans numéro
              // partageraient.
              if ((p.phoneNumber ?? '').trim().isNotEmpty)
                'phoneNumber': p.phoneNumber!.trim(),
              // R11 (contrat v2) : la liste complète, principal en tête, un seul
              // `primary`. `phoneNumber` reste le principal pour les serveurs
              // d'avant la v1. Omise sans numéro principal : un secondaire seul
              // n'existe pas.
              if ((p.phoneNumber ?? '').trim().isNotEmpty)
                'phones': [
                  {'number': p.phoneNumber!.trim(), 'primary': true},
                  for (final phone in p.secondaryPhones)
                    {'number': phone.trim(), 'primary': false},
                ],
              'relationshipType': p.relationshipType,
              'email': p.email,
              // **Omis quand nul, jamais aplati en `false`.** Le serveur lit
              // l'absence comme « ne touche pas à la désignation en place » ;
              // un `false` écrit par confort retirerait un contact d'urgence
              // désigné depuis un autre poste, sans que personne l'ait demandé.
              if (p.emergencyContact != null)
                'emergencyContact': p.emergencyContact,
              if (p.primaryGuardian != null)
                'primaryGuardian': p.primaryGuardian,
            },
          )
          .toList(),
    };
  }
}

String? _nullIfBlank(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

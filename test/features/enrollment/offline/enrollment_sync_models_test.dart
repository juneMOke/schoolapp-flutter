import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_models.dart';

void main() {
  const tCommand = EnrollmentCommand(
    enrollment: EnrollmentPayload(
      id: 'e1',
      enrollmentType: 'NEW_ENROLLMENT',
      status: 'IN_PROGRESS',
      academicYearId: 'ay-1',
      schoolLevelId: 'lvl-1',
      schoolLevelGroupId: 'grp-1',
      enrollmentDate: '2026-07-06',
      previousRate: 14.5,
      previousRank: 3,
      validatedPreviousYear: true,
      firstSchooling: false,
    ),
    student: StudentPayload(
      id: 's1',
      firstName: 'Amina',
      lastName: 'Moke',
      surname: 'Junior',
      gender: 'FEMALE',
      dateOfBirth: '2015-04-02',
      birthPlace: 'Kinshasa',
      nationality: 'CD',
      city: 'Kinshasa',
    ),
    parents: [
      ParentPayload(
        clientId: 'p1',
        firstName: 'Sarah',
        lastName: 'Moke',
        phoneNumber: '+243111',
        relationshipType: 'MOTHER',
      ),
    ],
  );

  group('payload figé outbox (EnrollmentCommand round-trip)', () {
    test('clés camelCase + dates yyyy-MM-dd', () {
      final json = tCommand.toJson();
      expect(json['enrollment']['enrollmentType'], 'NEW_ENROLLMENT');
      expect(json['enrollment']['enrollmentDate'], '2026-07-06');
      expect(json['student']['dateOfBirth'], '2015-04-02');
      expect(json['parents'][0]['relationshipType'], 'MOTHER');
      expect(json['emitDocument'], true);
    });

    test('round-trip conserve les champs', () {
      final restored = EnrollmentCommand.fromJson(tCommand.toJson());
      expect(restored.enrollment.id, 'e1');
      expect(restored.enrollment.previousRate, 14.5);
      expect(restored.student.gender, 'FEMALE');
      expect(restored.parents.single.phoneNumber, '+243111');
    });

    test('round-trip conserve la fiche santé et « ancien élève »', () {
      const command = EnrollmentCommand(
        enrollment: EnrollmentPayload(
          id: 'e2',
          enrollmentType: 'NEW_ENROLLMENT',
          status: 'IN_PROGRESS',
          academicYearId: 'ay-1',
          enrollmentDate: '2026-08-30',
          formerStudent: true,
          medicalNotes: 'Asthme — inhalateur dans le cartable.',
        ),
        student: StudentPayload(
          id: 's2',
          firstName: 'Amina',
          lastName: 'Moke',
          surname: 'Junior',
          gender: 'FEMALE',
          dateOfBirth: '2015-04-02',
          birthPlace: 'Kinshasa',
          nationality: 'CD',
        ),
        parents: [
          ParentPayload(
            clientId: 'p1',
            firstName: 'Sarah',
            lastName: 'Moke',
            phoneNumber: '+243111',
            relationshipType: 'MOTHER',
            emergencyContact: true,
          ),
        ],
      );

      final restored = EnrollmentCommand.fromJson(command.toJson());
      expect(restored.enrollment.formerStudent, isTrue);
      expect(
        restored.enrollment.medicalNotes,
        'Asthme — inhalateur dans le cartable.',
      );
      expect(restored.parents.single.emergencyContact, isTrue);
    });

    /// Une inscription confirmée dort peut-être déjà dans l'outbox, écrite par
    /// une version qui ne connaissait pas ces champs. Un `as bool` y lèverait
    /// et bloquerait la file entière — donc le dossier, donc la journée.
    test('payload ANTÉRIEUR aux champs : se relit sans lever', () {
      final legacy = <String, dynamic>{
        'enrollment': <String, dynamic>{
          'id': 'e-old',
          'enrollmentType': 'RE_ENROLLMENT',
          'status': 'IN_PROGRESS',
          'academicYearId': 'ay-1',
          'enrollmentDate': '2026-07-06',
        },
        'student': <String, dynamic>{
          'id': 's-old',
          'firstName': 'Amina',
          'lastName': 'Moke',
          'gender': 'FEMALE',
          'dateOfBirth': '2015-04-02',
        },
        'parents': <dynamic>[
          <String, dynamic>{
            'clientId': 'p-old',
            'firstName': 'Sarah',
            'lastName': 'Moke',
            'phoneNumber': '+243111',
            'relationshipType': 'MOTHER',
          },
        ],
      };

      final restored = EnrollmentCommand.fromJson(legacy);

      // Repli sur la seule information que ce payload porte — son type. Même
      // dérivation que le serveur applique aux postes muets.
      expect(restored.enrollment.formerStudent, isTrue);
      expect(restored.enrollment.medicalNotes, isNull);
      // `null`, jamais `false` : cet agrégat ne désignait personne et ne doit
      // rien démoter au push.
      expect(restored.parents.single.emergencyContact, isNull);
    });

    test('payload ANTÉRIEUR d\'une NEW : « ancien élève » reste faux', () {
      final legacy = <String, dynamic>{
        'enrollment': <String, dynamic>{
          'id': 'e-old',
          'enrollmentType': 'NEW_ENROLLMENT',
          'status': 'IN_PROGRESS',
          'academicYearId': 'ay-1',
          'enrollmentDate': '2026-07-06',
        },
        'student': <String, dynamic>{
          'id': 's-old',
          'firstName': 'Amina',
          'lastName': 'Moke',
          'gender': 'FEMALE',
          'dateOfBirth': '2015-04-02',
        },
      };

      expect(
        EnrollmentCommand.fromJson(legacy).enrollment.formerStudent,
        isFalse,
      );
    });
  });

  group('requête réseau (EnrollmentAggregateRequest.toJson — contrat)', () {
    test('dérive studentId + identité snapshottée sur l\'enrollment', () {
      final json = const EnrollmentAggregateRequest(tCommand).toJson();
      final enrollment = json['enrollment'] as Map<String, dynamic>;
      // studentId dérivé du student, identité recopiée sur l'enrollment.
      expect(enrollment['id'], 'e1');
      expect(enrollment['studentId'], 's1');
      expect(enrollment['firstName'], 'Amina');
      expect(enrollment['lastName'], 'Moke');
      expect(enrollment['surname'], 'Junior');
      expect(enrollment['dateOfBirth'], '2015-04-02');
      expect(enrollment['gender'], 'FEMALE');
      expect(enrollment['enrollmentType'], 'NEW_ENROLLMENT');
      // sourceRef null pour NEW (aucune référence d'origine).
      expect(enrollment.containsKey('sourceRef'), isTrue);
      expect(enrollment['sourceRef'], isNull);
    });

    // R2 : prénom facultatif. Le serveur le contraint « NULL ou non vide » :
    // un prénom vide part en `null`, jamais en `''`.
    test('un prénom vide part en null, sur l\'élève et l\'inscription', () {
      final raw = tCommand.toJson();
      final command = EnrollmentCommand.fromJson({
        ...raw,
        'student': {
          ...(raw['student'] as Map<String, dynamic>),
          'firstName': '  ',
        },
      });
      final json = EnrollmentAggregateRequest(command).toJson();
      expect((json['enrollment'] as Map)['firstName'], isNull);
      expect((json['student'] as Map)['firstName'], isNull);
      expect((json['student'] as Map).containsKey('firstName'), isTrue);
    });

    test('sourceRef du payload transporté sur le contrat (RE = matricule)', () {
      const reCommand = EnrollmentCommand(
        enrollment: EnrollmentPayload(
          id: 'e2',
          enrollmentType: 'RE_ENROLLMENT',
          status: 'PRE_REGISTERED',
          academicYearId: 'ay-1',
          enrollmentDate: '2026-07-08',
          sourceRef: 'KIN-2025-0001',
        ),
        student: StudentPayload(
          id: 's1',
          firstName: 'Amina',
          lastName: 'Moke',
          surname: 'Junior',
          gender: 'FEMALE',
          dateOfBirth: '2015-04-02',
          birthPlace: 'Kinshasa',
          nationality: 'CD',
        ),
        parents: [],
      );

      final json = const EnrollmentAggregateRequest(reCommand).toJson();

      expect(
        (json['enrollment'] as Map<String, dynamic>)['sourceRef'],
        'KIN-2025-0001',
      );
      // Round-trip outbox : le sourceRef survit au gel/relecture du payload.
      final restored = EnrollmentCommand.fromJson(reCommand.toJson());
      expect(restored.enrollment.sourceRef, 'KIN-2025-0001');
    });

    test('student porte le niveau visé ; tuteur par id provisoire', () {
      final json = const EnrollmentAggregateRequest(tCommand).toJson();
      final student = json['student'] as Map<String, dynamic>;
      expect(student['id'], 's1');
      expect(student['schoolLevelId'], 'lvl-1');
      expect(student['schoolLevelGroupId'], 'grp-1');
      // Pas de matricule/email (générés serveur).
      expect(student.containsKey('matriculationNumber'), isFalse);
      expect(student.containsKey('email'), isFalse);

      final parent = (json['parents'] as List).single as Map<String, dynamic>;
      expect(parent['id'], 'p1'); // id provisoire (remappé dans la réponse)
      expect(parent['phoneNumber'], '+243111');
      expect(parent['surname'], 'Moke'); // repli surname → lastName
    });

    // Régression : la moyenne (`previousRate`) a longtemps été saisie, stockée
    // et gelée dans l'outbox mais JAMAIS sérialisée ici — nullable au contrat,
    // donc pushee sans erreur et perdue en silence. Tout le bloc « antécédents
    // scolaires » est vérifié champ par champ, pas seulement la moyenne.
    test(
      'antécédents scolaires : le bloc part en entier (moyenne comprise)',
      () {
        const historyCommand = EnrollmentCommand(
          enrollment: EnrollmentPayload(
            id: 'e3',
            enrollmentType: 'NEW_ENROLLMENT',
            status: 'IN_PROGRESS',
            academicYearId: 'ay-1',
            enrollmentDate: '2026-07-06',
            previousSchoolName: 'EP Lumière',
            previousAcademicYear: '2024-2025',
            previousSchoolLevelGroup: 'Primaire',
            previousSchoolLevel: '5e année',
            previousRate: 72.5,
            previousRank: 3,
            validatedPreviousYear: true,
            transferReason: 'Déménagement',
          ),
          student: StudentPayload(
            id: 's1',
            firstName: 'Amina',
            lastName: 'Moke',
            surname: 'Junior',
            gender: 'FEMALE',
            dateOfBirth: '2015-04-02',
            birthPlace: 'Kinshasa',
            nationality: 'CD',
          ),
          parents: [],
        );

        final enrollment =
            const EnrollmentAggregateRequest(
                  historyCommand,
                ).toJson()['enrollment']
                as Map<String, dynamic>;

        expect(enrollment['previousSchoolName'], 'EP Lumière');
        expect(enrollment['previousAcademicYear'], '2024-2025');
        expect(enrollment['previousSchoolLevelGroup'], 'Primaire');
        expect(enrollment['previousSchoolLevel'], '5e année');
        expect(enrollment['previousRate'], 72.5);
        expect(enrollment['previousRank'], 3);
        expect(enrollment['validatedPreviousYear'], isTrue);
        expect(enrollment['transferReason'], 'Déménagement');
      },
    );

    // Verrou de clés : c'est l'absence de ce test qui a laissé passer l'oubli de
    // `previousRate`. Les trois blocs sont construits clé par clé à la main, donc
    // un champ ajouté au payload outbox sans être relayé ici part silencieusement
    // à la poubelle. Toute divergence casse ici, jamais en production.
    test('clés envoyées figées sur le contrat (enrollment/student/parents)', () {
      final json = const EnrollmentAggregateRequest(tCommand).toJson();

      // Miroir exact de `EnrollmentInput` (back, dto/sync/EnrollmentInput.java).
      expect(
        (json['enrollment'] as Map<String, dynamic>).keys,
        unorderedEquals(<String>[
          'id',
          'studentId',
          'schoolLevelId',
          'schoolLevelGroupId',
          'academicYearId',
          'enrollmentType',
          'status',
          'enrollmentDate',
          'firstName',
          'lastName',
          'surname',
          'dateOfBirth',
          'gender',
          'previousSchoolName',
          'previousAcademicYear',
          'previousSchoolLevelGroup',
          'previousSchoolLevel',
          'transferReason',
          'previousRate',
          'previousRank',
          'validatedPreviousYear',
          'formerStudent',
          'medicalNotes',
          'sourceRef',
          'firstSchooling',
        ]),
      );

      // Pas de matricule/email (générés serveur) ; niveau visé recopié.
      expect(
        (json['student'] as Map<String, dynamic>).keys,
        unorderedEquals(<String>[
          'id',
          'firstName',
          'lastName',
          'surname',
          'gender',
          'dateOfBirth',
          'birthPlace',
          'nationality',
          'city',
          'district',
          'municipality',
          'neighborhood',
          'address',
          'schoolLevelId',
          'schoolLevelGroupId',
        ]),
      );

      // `clientId` est renommé `id` (id provisoire remappé dans la réponse).
      // `emergencyContact` n'y figure PAS : le tuteur de `tCommand` ne désigne
      // rien, et la clé est alors omise — le serveur lit l'absence comme « ne
      // touche pas à la désignation en place ». Cf. le test dédié ci-dessous.
      expect(
        ((json['parents'] as List).single as Map<String, dynamic>).keys,
        unorderedEquals(<String>[
          'id',
          'firstName',
          'lastName',
          'surname',
          'phoneNumber',
          // R11 (contrat v2) : la liste complète des numéros, principal en
          // tête, dès qu'il y a un principal.
          'phones',
          'relationshipType',
          'email',
        ]),
      );
    });

    test('v2.2 §4c : confirmedNotDuplicate monte dans student, omis sinon', () {
      Map<String, dynamic> studentOf(bool? flag) =>
          EnrollmentAggregateRequest(
                EnrollmentCommand(
                  enrollment: EnrollmentPayload.fromJson(
                    Map<String, dynamic>.of(tCommand.enrollment.toJson())
                      ..['confirmedNotDuplicate'] = flag,
                  ),
                  student: tCommand.student,
                  parents: tCommand.parents,
                ),
              ).toJson()['student']
              as Map<String, dynamic>;
      expect(studentOf(true)['confirmedNotDuplicate'], isTrue);
      expect(studentOf(null).containsKey('confirmedNotDuplicate'), isFalse);
    });

    /// Q9 (contrat §3.1) : un payload d'avant v203 n'a pas la clé ; la
    /// requête l'omet et le serveur garde la valeur rangée. Un payload neuf
    /// la porte toujours, `true` compris.
    test('firstSchooling : absent d\'un ancien payload ⇒ omis ; neuf ⇒ '
        'envoyé', () {
      final old = EnrollmentPayload.fromJson(
        Map<String, dynamic>.of(tCommand.enrollment.toJson())
          ..remove('firstSchooling'),
      );
      expect(old.firstSchooling, isNull);
      expect(old.toJson().containsKey('firstSchooling'), isFalse);
      final oldRequest = EnrollmentAggregateRequest(
        EnrollmentCommand(
          enrollment: old,
          student: tCommand.student,
          parents: tCommand.parents,
        ),
      ).toJson();
      expect(
        (oldRequest['enrollment'] as Map<String, dynamic>).containsKey(
          'firstSchooling',
        ),
        isFalse,
      );

      final fresh = EnrollmentPayload.fromJson(
        Map<String, dynamic>.of(tCommand.enrollment.toJson())
          ..['firstSchooling'] = true,
      );
      final request = EnrollmentAggregateRequest(
        EnrollmentCommand(
          enrollment: fresh,
          student: tCommand.student,
          parents: tCommand.parents,
        ),
      ).toJson();
      expect(
        (request['enrollment'] as Map<String, dynamic>)['firstSchooling'],
        isTrue,
      );
    });

    /// Le tri-état du contact d'urgence, vu du fil : c'est la seule des trois
    /// valeurs qui ne s'écrit pas. Un `false` posé par confort à la place d'un
    /// `null` retirerait une désignation faite depuis un autre poste.
    test('emergencyContact : `true` part, `false` part, `null` est OMIS', () {
      Map<String, dynamic> parentJsonFor(bool? designation) {
        final command = EnrollmentCommand(
          enrollment: tCommand.enrollment,
          student: tCommand.student,
          parents: [
            ParentPayload(
              clientId: 'p1',
              firstName: 'Awa',
              lastName: 'Mbayo',
              phoneNumber: '+243810000000',
              relationshipType: 'MOTHER',
              emergencyContact: designation,
            ),
          ],
        );
        final json = EnrollmentAggregateRequest(command).toJson();
        return (json['parents'] as List).single as Map<String, dynamic>;
      }

      expect(parentJsonFor(true)['emergencyContact'], isTrue);
      expect(parentJsonFor(false)['emergencyContact'], isFalse);
      expect(parentJsonFor(null).containsKey('emergencyContact'), isFalse);
    });
  });

  group(
    'réponse canonique (EnrollmentAggregateResponse.fromJson — contrat)',
    () {
      test('201/200 : matricule + remap parents + doc + dédup', () {
        final response = EnrollmentAggregateResponse.fromJson({
          'enrollment': {
            'id': 'e1',
            'enrollmentCode': 'ETL-1',
            'status': 'ACTIVE',
          },
          'student': {
            'id': 's1',
            'matriculationNumber': 'MAT-1',
            'email': 'a@b.cd',
          },
          'parents': [
            {
              'providedId': 'p1',
              'canonicalId': 'p-canon',
              'phoneNumber': '+243111',
              'created': false,
            },
          ],
          'documents': [
            {
              'type': 'ENROLLMENT_CERTIFICATE',
              'documentNumber': 'ETL-AI-1',
              'status': 'DEFINITIVE',
              'url': 'https://x/y.pdf',
            },
          ],
          'deduplication': {
            'potentialDuplicate': true,
            'matchedStudentId': 's-other',
            'reason': 'IDENTITY_MATCH',
          },
        });

        expect(response.enrollment.enrollmentCode, 'ETL-1');
        expect(response.student.matriculationNumber, 'MAT-1');
        final remap = response.parents.single;
        expect(remap.providedId, 'p1');
        expect(remap.canonicalId, 'p-canon');
        expect(remap.created, isFalse);
        expect(response.documents.single.documentNumber, 'ETL-AI-1');
        expect(response.deduplication!.potentialDuplicate, isTrue);
        expect(response.deduplication!.matchedStudentId, 's-other');
      });

      test('champs optionnels absents → collections vides / null', () {
        final response = EnrollmentAggregateResponse.fromJson({
          'enrollment': {'id': 'e1', 'status': 'ACTIVE'},
          'student': {'id': 's1'},
        });
        expect(response.parents, isEmpty);
        expect(response.documents, isEmpty);
        expect(response.deduplication, isNull);
        expect(response.student.matriculationNumber, isNull);
        expect(response.enrollment.enrollmentCode, isNull);
      });
    },
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_pull_models.dart';

void main() {
  group('KeysetPageEnvelope', () {
    test('hasMore → cursorToPersist = nextCursor (progression du cycle)', () {
      final env = KeysetPageEnvelope.fromJson({
        'nextCursor': 'CUR-2',
        'nextWatermark': null,
        'hasMore': true,
        'serverTime': '2026-07-08T10:00:00Z',
      });
      expect(env.hasMore, isTrue);
      expect(env.nextCursor, 'CUR-2');
      expect(env.cursorToPersist, 'CUR-2');
    });

    test('dernière page → cursorToPersist = nextWatermark (Δ appliqué)', () {
      final env = KeysetPageEnvelope.fromJson({
        'nextCursor': null,
        'nextWatermark': 'WM-9',
        'hasMore': false,
        'totalCount': 42,
        'serverTime': '2026-07-08T10:00:01Z',
      });
      expect(env.hasMore, isFalse);
      expect(env.totalCount, 42);
      expect(env.cursorToPersist, 'WM-9');
    });

    test(
      'page vide de fin (ni watermark) → cursorToPersist null (conserver)',
      () {
        final env = KeysetPageEnvelope.fromJson({
          'hasMore': false,
          'serverTime': 't',
        });
        expect(env.hasMore, isFalse);
        expect(env.nextWatermark, isNull);
        expect(env.cursorToPersist, isNull);
      },
    );
  });

  group('ReferentialBundleDto.fromJson', () {
    Map<String, dynamic> yearBundleJson({
      required String yearId,
      required bool current,
    }) => {
      'academicYear': {'id': yearId, 'name': '2025-2026', 'current': current},
      'schoolLevelGroups': [
        {
          'id': 'grp-1',
          'name': 'Secondaire',
          'code': 'SEC',
          'periodType': 'TRIMESTRE',
          'academicYearId': yearId,
          'displayOrder': 2,
        },
      ],
      'schoolLevels': [
        {
          'id': 'lvl-1',
          'name': '3ème Scientifique',
          'code': '3SC',
          'levelGroupId': 'grp-1',
          'displayOrder': 5,
          'splitIntoClassrooms': true,
        },
      ],
      'feeTariffs': [
        {
          'id': 'ft-1',
          'feeCode': 'INSCRIPTION',
          'schoolLevelGroupId': 'grp-1',
          'schoolLevelId': 'lvl-1',
          'amountInCents': 1500000,
          'currency': 'USD',
          'academicYearId': yearId,
        },
      ],
    };

    Map<String, dynamic> schoolJson() => {
      'id': 'sch-1',
      'name': 'Ecole Etoile',
      'country': 'RDC',
      'city': 'Goma',
      'district': 'Karisimbi',
      'municipality': 'Katindo',
      'address': 'Avenue du Lac',
      'phone': '+243900000000',
      'email': 'contact@etoile.cd',
    };

    // ── Règle « en ordre » de l'école — racine, rangée avec l'école (v3) ──────
    group('recoverySettings', () {
      test('la règle servie à la racine se range sur l\'école', () {
        final bundle = ReferentialBundleDto.fromJson({
          'school': schoolJson(),
          'current': yearBundleJson(yearId: 'ay-2', current: true),
          'recoverySettings': {'defaultRule': 'EXIGIBLE_SETTLED'},
          'serverTime': '2026-12-09T10:00:00Z',
        });

        expect(bundle.school.defaultRecoveryRule, 'EXIGIBLE_SETTLED');
      });

      test('absente : serveur d\'avant la v3, rien d\'inventé', () {
        final bundle = ReferentialBundleDto.fromJson({
          'school': schoolJson(),
          'current': yearBundleJson(yearId: 'ay-2', current: true),
          'serverTime': '2026-12-09T10:00:00Z',
        });

        expect(bundle.school.defaultRecoveryRule, isNull);
      });
    });

    // ── Titres de sections de frais — racine, jamais caviardés ───────────────
    //
    // Le serveur les dit jamais null et jamais vides. Ce qu'il reste à tenir
    // ici : un `null` lu comme « serveur d'avant » (le cache reste), et aucun
    // chemin où un défaut du fil deviendrait un ordre de purger les titres.
    group('feeCodeSections', () {
      Map<String, dynamic> withSections(Object? sections) => {
        'school': schoolJson(),
        'current': yearBundleJson(yearId: 'ay-2', current: true),
        'feeCodeSections': sections,
        'serverTime': '2026-07-08T10:00:00Z',
      };

      test('clé absente ou nulle → null : serveur d\'avant', () {
        final absent = ReferentialBundleDto.fromJson({
          'school': schoolJson(),
          'current': yearBundleJson(yearId: 'ay-2', current: true),
          'serverTime': '2026-07-08T10:00:00Z',
        });

        expect(absent.feeCodeSections, isNull);
        expect(
          ReferentialBundleDto.fromJson(withSections(null)).feeCodeSections,
          isNull,
        );
      });

      test('parse les titres dans l\'ordre reçu, masquées comprises', () {
        final sections = ReferentialBundleDto.fromJson(
          withSections([
            {
              'code': 'TUITION',
              'label': 'Frais scolaires annuels',
              'active': true,
              'sortOrder': 0,
            },
            // Ex æquo sur `sortOrder` : seul l'ordre de la liste départage.
            {
              'code': 'BOARDING',
              'label': 'Internat',
              'active': false,
              'sortOrder': 0,
            },
          ]),
        ).feeCodeSections!;

        expect(sections.map((s) => s.code), ['TUITION', 'BOARDING']);
        expect(sections.first.label, 'Frais scolaires annuels');
        expect(sections.last.active, isFalse);
      });

      test('un élément illisible est écarté, sans faire tomber le socle', () {
        final sections = ReferentialBundleDto.fromJson(
          withSections([
            {'code': 'TUITION', 'label': 'Frais scolaires annuels'},
            {'label': 'Sans code'},
            'pas un objet',
            {'code': '  ', 'label': 'Code blanc'},
          ]),
        ).feeCodeSections!;

        expect(sections.map((s) => s.code), ['TUITION']);
        // `active` absent : le repli sûr, qui ne filtre rien.
        expect(sections.single.active, isTrue);
      });

      test('une liste vide, ou sans rien de lisible → null : un défaut, '
          'jamais un ordre de purger les titres', () {
        expect(
          ReferentialBundleDto.fromJson(
            withSections(<dynamic>[]),
          ).feeCodeSections,
          isNull,
        );
        expect(
          ReferentialBundleDto.fromJson(
            withSections([
              {'label': 'Sans code'},
            ]),
          ).feeCodeSections,
          isNull,
        );
      });
    });

    // ── Barème de réductions (ADR-021) — UNE section racine ──────────────────
    //
    // La distinction `null` / `[]` ne vit pas dans la fabrique Dart : elle vit
    // sur le fil. Une fixture construite en Dart n'exerce jamais `fromJson`, et
    // c'est précisément là que `pullList` replierait `null` sur la liste vide
    // si quelqu'un l'y branchait — avec, au bout, une purge du barème d'une
    // école déclenchée par un pull qui n'avait rien à dire.
    test('section absente → null, jamais liste vide', () {
      final bundle = ReferentialBundleDto.fromJson({
        'school': schoolJson(),
        'current': yearBundleJson(yearId: 'ay-2', current: true),
        'serverTime': '2026-07-08T10:00:00Z',
      });

      expect(bundle.reductions, isNull);
    });

    test('section présente et vide → [] (l\'école n\'a pas de barème)', () {
      final bundle = ReferentialBundleDto.fromJson({
        'school': schoolJson(),
        'current': yearBundleJson(yearId: 'ay-2', current: true),
        'reductions': <dynamic>[],
        'serverTime': '2026-07-08T10:00:00Z',
      });

      expect(bundle.reductions, isEmpty);
      expect(bundle.reductions, isNotNull);
    });

    // Le barème arrive IMBRIQUÉ : les lignes vivent dans leur type, et ne
    // portent ni id ni code de rattachement. C'est la forme du serveur
    // (`ReductionSummaryDto`), et le seul endroit où elle est exercée.
    test('parse le barème imbriqué, `active` par défaut à true', () {
      final bundle = ReferentialBundleDto.fromJson({
        'school': schoolJson(),
        'current': yearBundleJson(yearId: 'ay-2', current: true),
        'reductions': [
          {
            'code': 'STAFF_CHILD',
            'label': 'Enfant du personnel',
            'active': false,
            'lines': [
              {'feeCode': 'MINERVAL', 'percentage': 50},
            ],
          },
          // Serveur qui ne porte pas le drapeau : repli sur `true`. `false`
          // masquerait tout un barème sur un champ simplement absent. Et un
          // type sans `lines` reste lisible : il ne réduit simplement rien.
          {'code': 'SIBLING', 'label': 'Fratrie'},
        ],
        'serverTime': '2026-07-08T10:00:00Z',
      });

      expect(bundle.reductions!.first.active, isFalse);
      expect(bundle.reductions!.last.active, isTrue);
      expect(bundle.reductions!.last.lines, isEmpty);
      final line = bundle.reductions!.first.lines.single;
      expect(line.feeCode, 'MINERVAL');
      // Pourcentage, pas de l'argent : un entier sur le fil arrive en double.
      expect(line.percentage, 50.0);
    });

    test(
      'parse school + current + previous + serverTime (clé wire `current`)',
      () {
        final bundle = ReferentialBundleDto.fromJson({
          'school': schoolJson(),
          'current': yearBundleJson(yearId: 'ay-2', current: true),
          'previous': yearBundleJson(yearId: 'ay-1', current: false),
          'serverTime': '2026-07-08T10:00:00Z',
        });

        expect(bundle.serverTime, '2026-07-08T10:00:00Z');
        expect(bundle.school.id, 'sch-1');
        expect(bundle.school.name, 'Ecole Etoile');
        expect(bundle.school.city, 'Goma');

        expect(bundle.current.academicYear.id, 'ay-2');
        // Clé wire `current` (et non `isCurrent`) → champ Dart `isCurrent`.
        expect(bundle.current.academicYear.isCurrent, isTrue);
        expect(bundle.current.schoolLevelGroups.single.displayOrder, 2);
        expect(bundle.current.schoolLevels.single.splitIntoClassrooms, isTrue);
        // Argent en centimes entiers.
        final tariff = bundle.current.feeTariffs!.single;
        expect(tariff.amountInCents, isA<int>());
        expect(tariff.amountInCents, 1500000);
        expect(tariff.label, isNull);

        expect(bundle.previous, isNotNull);
        expect(bundle.previous!.academicYear.id, 'ay-1');
        expect(bundle.previous!.academicYear.isCurrent, isFalse);
      },
    );

    test('`previous` absent/null → null (première année de l\'école, D3)', () {
      final bundle = ReferentialBundleDto.fromJson({
        'school': schoolJson(),
        'current': yearBundleJson(yearId: 'ay-1', current: true),
        'previous': null,
        'serverTime': 't',
      });
      expect(bundle.previous, isNull);
    });

    // `code` (V94 côté serveur) est ce qui distingue deux lignes de MÊME NATURE
    // sur un niveau. Le champ arrivait déjà sur le fil et le DTO le jetait :
    // c'est un décodage, pas une fixture Dart, qui doit l'épingler — une fixture
    // construite à la main n'exerce jamais `fromJson`, et c'est ainsi que cinq
    // noms devinés d'ADR-021 sont restés faux en silence.
    test('`code` d\'un tarif est décodé depuis le fil', () {
      final json = yearBundleJson(yearId: 'ay-1', current: true);
      (json['feeTariffs'] as List).first['code'] = 'OM2';
      final bundle = ReferentialBundleDto.fromJson({
        'school': schoolJson(),
        'current': json,
        'serverTime': 't',
      });
      expect(bundle.current.feeTariffs!.single.code, 'OM2');
    });

    /// Un serveur d'avant V94 ne porte pas le champ. Le décoder en `null` plutôt
    /// que de lever garde le pull ouvert : une section absente reste un
    /// non-événement, et la désignation retombe sur le libellé seul.
    test('`code` absent du tarif → null, sans lever', () {
      final bundle = ReferentialBundleDto.fromJson({
        'school': schoolJson(),
        'current': yearBundleJson(yearId: 'ay-1', current: true),
        'serverTime': 't',
      });
      expect(bundle.current.feeTariffs!.single.code, isNull);
    });

    // ADR-014 §4 — la portion tarifaire est retirée du bundle pour qui n'a pas
    // `finance.grid.read`. `null` (non communiquée) et `[]` (réellement aucune)
    // ne doivent PAS se confondre : la purge locale se décide dessus.
    test('`feeTariffs` absent → null, jamais liste vide', () {
      final json = yearBundleJson(yearId: 'ay-1', current: true)
        ..remove('feeTariffs');
      final bundle = ReferentialBundleDto.fromJson({
        'school': schoolJson(),
        'current': json,
        'serverTime': 't',
      });
      expect(bundle.current.feeTariffs, isNull);
    });

    test('`feeTariffs` à null → null', () {
      final json = yearBundleJson(yearId: 'ay-1', current: true);
      json['feeTariffs'] = null;
      final bundle = ReferentialBundleDto.fromJson({
        'school': schoolJson(),
        'current': json,
        'serverTime': 't',
      });
      expect(bundle.current.feeTariffs, isNull);
    });

    test('`feeTariffs` à [] → liste vide (l\'école n\'a aucun tarif)', () {
      final json = yearBundleJson(yearId: 'ay-1', current: true);
      json['feeTariffs'] = <dynamic>[];
      final bundle = ReferentialBundleDto.fromJson({
        'school': schoolJson(),
        'current': json,
        'serverTime': 't',
      });
      expect(bundle.current.feeTariffs, isEmpty);
    });

    test(
      'clé `isCurrent` héritée ignorée → isCurrent = false (contrat = `current`)',
      () {
        final bundle = ReferentialBundleDto.fromJson({
          'school': schoolJson(),
          'current': {
            'academicYear': {
              'id': 'ay-1',
              'name': '2025-2026',
              'isCurrent': true,
            },
          },
          'serverTime': 't',
        });
        expect(bundle.current.academicYear.isCurrent, isFalse);
      },
    );

    test(
      'listes absentes dans un slot année → collections vides (défensif)',
      () {
        final bundle = ReferentialBundleDto.fromJson({
          'school': schoolJson(),
          'current': {
            'academicYear': {
              'id': 'ay-1',
              'name': '2025-2026',
              'current': true,
            },
          },
          'serverTime': 't',
        });
        expect(bundle.current.schoolLevelGroups, isEmpty);
        expect(bundle.current.schoolLevels, isEmpty);
        // `feeTariffs` fait exception depuis ADR-014 §4 : la portion peut être
        // RETIRÉE par le serveur, et l'absence doit rester distinguable d'une
        // grille vide — sans quoi la purge locale l'effacerait.
        expect(bundle.current.feeTariffs, isNull);
      },
    );
  });

  group('ReenrollmentCohortPageDto.fromJson', () {
    test('studentId canonique + arriérés cents + pagination statique', () {
      final page = ReenrollmentCohortPageDto.fromJson({
        'items': [
          {
            'studentId': 'stu-N1',
            'matriculationNumber': 'ETL-2025-000042',
            'firstName': 'Awa',
            'lastName': 'Kone',
            'surname': 'M',
            'gender': 'FEMALE',
            'dateOfBirth': '2013-05-02',
            'birthPlace': 'Kinshasa',
            'previousSchoolLevelId': 'lvl-6e',
            'previousBalances': [
              {'amountInCents': 250000, 'currency': 'USD'},
              {'amountInCents': 9000000, 'currency': 'CDF'},
            ],
            'medicalNotes': 'Asthme — inhalateur dans le cartable.',
          },
        ],
        'nextCursorId': 'stu-N1',
        'bootstrapComplete': false,
        'totalCount': 120,
        'serverTime': '2026-07-08T09:00:00Z',
      });

      final c = page.items.single;
      expect(c.studentId, 'stu-N1');
      expect(c.matriculationNumber, 'ETL-2025-000042');
      // Une entrée PAR DEVISE. Le scalaire d'avant valait la somme de tous les
      // postes, étiquetée de la devise du premier : un élève devant 2 500,00 $
      // et 90 000 FC s'entendait annoncer « 92 500,00 $ ».
      expect(c.previousBalances, hasLength(2));
      expect(c.previousBalances.first.amountInCents, 250000);
      expect(c.previousBalances.first.currency, 'USD');
      expect(c.previousBalances.last.currency, 'CDF');
      // Pagination statique par studentId (ni watermark ni 304).
      expect(page.nextCursorId, 'stu-N1');
      expect(page.bootstrapComplete, isFalse);
      expect(page.totalCount, 120);
      expect(page.serverTime, '2026-07-08T09:00:00Z');
      // Fiche santé N-1 : une PROPOSITION. Elle ne vaudra pour le nouveau
      // dossier que si le poste la repousse dans son agrégat — sans quoi
      // l'enfant perd ses allergies à chaque changement d'année.
      expect(c.medicalNotes, 'Asthme — inhalateur dans le cartable.');
    });

    test('dernière page → bootstrapComplete=true, nextCursorId null', () {
      final page = ReenrollmentCohortPageDto.fromJson({
        'items': const [],
        'nextCursorId': null,
        'bootstrapComplete': true,
        'serverTime': 't',
      });
      expect(page.bootstrapComplete, isTrue);
      expect(page.nextCursorId, isNull);
    });

    test('bootstrapComplete/previousBalances absents → défauts sûrs', () {
      final page = ReenrollmentCohortPageDto.fromJson({
        'items': [
          {
            'studentId': 's',
            'matriculationNumber': 'M',
            'firstName': 'A',
            'lastName': 'B',
            'surname': 'C',
            'gender': 'MALE',
            'dateOfBirth': '2014-01-01',
            'birthPlace': 'X',
          },
        ],
        'serverTime': 't',
      });
      // Absent = ne doit rien. JAMAIS un `[Money(0, 'USD')]` de repli : personne
      // n'a choisi cette unité.
      expect(page.items.single.previousBalances, isEmpty);
      // Le dossier N-1 n'avait rien de renseigné : rien à proposer.
      expect(page.items.single.medicalNotes, isNull);
      // Absence de bootstrapComplete → false (ne JAMAIS marquer complet à tort).
      expect(page.bootstrapComplete, isFalse);
    });
  });

  group('PreEnrollmentsPageDto.fromJson', () {
    test('champs optionnels null-safe + updatedAt + enveloppe keyset', () {
      final dto = PreEnrollmentsPageDto.fromJson({
        'items': [
          {
            'id': 'pre-1',
            'firstName': 'Ndeye',
            'lastName': 'Sarr',
            'surname': 'F',
            'updatedAt': '2026-07-07T12:00:00Z',
          },
        ],
        'nextWatermark': 'WM-PRE',
        'hasMore': false,
        'serverTime': '2026-07-08T00:00:00Z',
      });
      final p = dto.items.single;
      expect(p.id, 'pre-1');
      expect(p.gender, isNull);
      expect(p.desiredSchoolLevelId, isNull);
      expect(p.updatedAt, '2026-07-07T12:00:00Z');
      expect(dto.page.serverTime, '2026-07-08T00:00:00Z');
      expect(dto.page.cursorToPersist, 'WM-PRE');
    });
  });

  group('EnrollmentDeltaPageDto.fromJson', () {
    test('distingue updatedAt (LWW) et serverUpdatedAt + enveloppe keyset', () {
      final dto = EnrollmentDeltaPageDto.fromJson({
        'items': [
          {
            'id': 'enr-1',
            'studentId': 'stu-1',
            'academicYearId': 'ay-1',
            'status': 'ACTIVE',
            'updatedAt': '2026-07-08T10:00:00Z',
            'serverUpdatedAt': '2026-07-08T12:00:00Z',
          },
        ],
        'nextCursor': 'CUR-2',
        'hasMore': true,
        'serverTime': '2026-07-08T12:00:00Z',
      });
      final d = dto.items.single;
      expect(d.updatedAt, '2026-07-08T10:00:00Z');
      expect(d.serverUpdatedAt, '2026-07-08T12:00:00Z');
      expect(d.matriculationNumber, isNull);
      expect(dto.page.serverTime, '2026-07-08T12:00:00Z');
      expect(dto.page.hasMore, isTrue);
      expect(dto.page.cursorToPersist, 'CUR-2');
    });
  });

  group('EnrollmentSnapshotPageDto.fromJson', () {
    test(
      'agrégat complet imbriqué (enrollment/student/parents) + enveloppe',
      () {
        final dto = EnrollmentSnapshotPageDto.fromJson({
          'items': [
            {
              'enrollment': {
                'id': 'enr-1',
                'studentId': 'stu-1',
                'academicYearId': 'ay-1',
                'status': 'IN_PROGRESS',
                'enrollmentType': 'RE_ENROLLMENT',
                'enrollmentCode': 'ETL-2026-0001',
                'enrollmentDate': '2026-07-01',
                'firstName': 'Grace',
                'lastName': 'Ilunga',
                'surname': 'Divine',
                'dateOfBirth': '2015-05-05',
                'gender': 'FEMALE',
                'previousRate': 82.5,
                'validatedPreviousYear': true,
                'formerStudent': true,
                'medicalNotes': 'Allergie aux arachides.',
                'updatedAt': '2026-07-08T09:00:00Z',
              },
              'student': {
                'id': 'stu-1',
                'matriculationNumber': 'KIN-2026-0001',
                'firstName': 'Grace',
                'lastName': 'Ilunga',
                'surname': 'Divine',
                'gender': 'FEMALE',
                'dateOfBirth': '2015-05-05',
                'email': 'grace@school.local',
              },
              'parents': [
                {
                  'id': 'par-1',
                  'firstName': 'Joseph',
                  'lastName': 'Ilunga',
                  'phoneNumber': '+243900000001',
                  'relationshipType': 'FATHER',
                  'emergencyContact': true,
                },
              ],
              'serverUpdatedAt': '2026-07-08T10:00:00Z',
            },
          ],
          'nextWatermark': 'WM-SNAP',
          'hasMore': false,
          'serverTime': '2026-07-08T10:00:01Z',
        });

        expect(dto.page.serverTime, '2026-07-08T10:00:01Z');
        expect(dto.page.cursorToPersist, 'WM-SNAP');
        final agg = dto.items.single;
        expect(agg.serverUpdatedAt, '2026-07-08T10:00:00Z');
        expect(agg.enrollment.enrollmentCode, 'ETL-2026-0001');
        expect(agg.enrollment.previousRate, 82.5);
        expect(agg.enrollment.validatedPreviousYear, isTrue);
        expect(agg.enrollment.updatedAt, '2026-07-08T09:00:00Z');
        expect(agg.student.matriculationNumber, 'KIN-2026-0001');
        // Le payload ci-dessus porte bien un `email` — le serveur l'envoie
        // toujours. Le DTO ne le décode plus (ADR-015 F8) et doit l'IGNORER
        // sans lever : un décodeur qui se braquerait sur une clé de trop
        // figerait la ressource entière au prochain champ ajouté côté back.
        // C'est le parsing tolérant exigé partout ici.
        expect(agg.parents.single.relationshipType, 'FATHER');
        expect(agg.enrollment.formerStudent, isTrue);
        expect(agg.enrollment.medicalNotes, 'Allergie aux arachides.');
        expect(agg.parents.single.emergencyContact, isTrue);
      },
    );

    test('champs optionnels absents → null / parents absent → [] défensif', () {
      final dto = EnrollmentSnapshotPageDto.fromJson({
        'items': [
          {
            'enrollment': {
              'id': 'enr-2',
              'studentId': 'stu-2',
              'academicYearId': 'ay-1',
              'status': 'IN_PROGRESS',
              'enrollmentType': 'NEW_ENROLLMENT',
              'enrollmentCode': 'ETL-2026-0002',
              'enrollmentDate': '2026-07-02',
              'firstName': 'A',
              'lastName': 'B',
              'surname': 'C',
              'dateOfBirth': '2016-01-01',
              'gender': 'MALE',
            },
            'student': {
              'id': 'stu-2',
              'firstName': 'A',
              'lastName': 'B',
              'surname': 'C',
              'gender': 'MALE',
              'dateOfBirth': '2016-01-01',
            },
            'serverUpdatedAt': '2026-07-08T10:00:00Z',
          },
        ],
        'hasMore': false,
        'serverTime': '2026-07-08T10:00:01Z',
      });
      final agg = dto.items.single;
      expect(agg.enrollment.previousRate, isNull);
      expect(agg.enrollment.updatedAt, isNull);
      expect(agg.enrollment.cancellationReason, isNull);
      expect(agg.student.matriculationNumber, isNull);
      expect(agg.parents, isEmpty); // 'parents' absent → [] (pullList défensif)
      // Le contrat donne `formerStudent` non nul, mais un back antérieur au
      // champ ne doit pas faire tomber le pull entier : repli sur le type,
      // ici NEW_ENROLLMENT.
      expect(agg.enrollment.formerStudent, isFalse);
      expect(agg.enrollment.medicalNotes, isNull);
    });

    test(
      'snapshot d\'une RÉINSCRIPTION sans formerStudent → replié sur le type',
      () {
        final dto = EnrollmentSnapshotPageDto.fromJson({
          'items': [
            {
              'enrollment': {
                'id': 'enr-3',
                'studentId': 'stu-3',
                'academicYearId': 'ay-1',
                'status': 'IN_PROGRESS',
                'enrollmentType': 'RE_ENROLLMENT',
                'enrollmentCode': 'ETL-2026-0003',
                'enrollmentDate': '2026-07-03',
                'firstName': 'A',
                'lastName': 'B',
                'surname': 'C',
                'dateOfBirth': '2016-01-01',
                'gender': 'MALE',
              },
              'student': {
                'id': 'stu-3',
                'firstName': 'A',
                'lastName': 'B',
                'surname': 'C',
                'gender': 'MALE',
                'dateOfBirth': '2016-01-01',
              },
              'serverUpdatedAt': '2026-07-08T10:00:00Z',
            },
          ],
          'hasMore': false,
          'serverTime': '2026-07-08T10:00:01Z',
        });

        expect(dto.items.single.enrollment.formerStudent, isTrue);
      },
    );

    /// Le drapeau décrit le couple (élève, tuteur) : le serveur le rend nul
    /// dans les vues sans élève de référence. Ici l'agrégat EN A un, mais un
    /// back antérieur au champ n'envoie rien — et `null` doit rester `null`,
    /// jamais devenir `false`, qui est une désignation retirée.
    test('tuteur sans emergencyContact → null, pas false', () {
      final dto = EnrollmentSnapshotPageDto.fromJson({
        'items': [
          {
            'enrollment': {
              'id': 'enr-4',
              'studentId': 'stu-4',
              'academicYearId': 'ay-1',
              'status': 'IN_PROGRESS',
              'enrollmentType': 'NEW_ENROLLMENT',
              'enrollmentCode': 'ETL-2026-0004',
              'enrollmentDate': '2026-07-04',
              'firstName': 'A',
              'lastName': 'B',
              'surname': 'C',
              'dateOfBirth': '2016-01-01',
              'gender': 'MALE',
            },
            'student': {
              'id': 'stu-4',
              'firstName': 'A',
              'lastName': 'B',
              'surname': 'C',
              'gender': 'MALE',
              'dateOfBirth': '2016-01-01',
            },
            'parents': [
              {
                'id': 'par-4',
                'firstName': 'Joseph',
                'lastName': 'Ilunga',
                'phoneNumber': '+243900000004',
                'relationshipType': 'FATHER',
              },
            ],
            'serverUpdatedAt': '2026-07-08T10:00:00Z',
          },
        ],
        'hasMore': false,
        'serverTime': '2026-07-08T10:00:01Z',
      });

      expect(dto.items.single.parents.single.emergencyContact, isNull);
    });

    /// Le prénom du tuteur est facultatif au serveur (V109). Un tuteur sans
    /// prénom levait au parse et emportait TOUTE la page : aucun dossier de
    /// l'école n'atterrissait plus, et la page se rejouait à l'infini.
    test('tuteur sans prénom → parse, firstName null', () {
      final dto = EnrollmentSnapshotPageDto.fromJson({
        'items': [
          {
            'enrollment': {
              'id': 'enr-5',
              'studentId': 'stu-5',
              'academicYearId': 'ay-1',
              'status': 'COMPLETED',
              'enrollmentType': 'NEW_ENROLLMENT',
              'enrollmentCode': 'CPL-2026-0005',
              'enrollmentDate': '2026-09-30',
              'firstName': 'Elisa',
              'lastName': 'KALOMBO',
              'surname': 'Yale',
              'dateOfBirth': '2021-01-01',
              'gender': 'FEMALE',
            },
            'student': {
              'id': 'stu-5',
              'firstName': 'Elisa',
              'lastName': 'KALOMBO',
              'surname': 'Yale',
              'gender': 'FEMALE',
              'dateOfBirth': '2021-01-01',
            },
            'parents': [
              {
                'id': 'par-5',
                'firstName': null,
                'lastName': 'KALOMBO',
                'phoneNumber': '+243812235955',
                'relationshipType': 'OTHER',
              },
            ],
            'serverUpdatedAt': '2026-09-30T10:00:00Z',
          },
        ],
        'hasMore': false,
        'serverTime': '2026-09-30T10:00:01Z',
      });

      final parent = dto.items.single.parents.single;
      expect(parent.firstName, isNull);
      expect(parent.lastName, 'KALOMBO');
    });
  });
}

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart' show HttpResponse;
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/staff/local/staff_document_type_local_model.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/expense/local/expense_type_local_model.dart';
import 'package:school_app_flutter/core/fees/local/fee_code_section_local_model.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_reconciliation_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_referential_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_seed_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/repositories/enrollment_pull_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_pull_api.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_pull_models.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_local_models.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/local/fee_item_local_model.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/finance_local_models.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/models/reduction_catalog_local_models.dart';

import '../../offline_full_db.dart';

class MockEnrollmentPullApi extends Mock implements EnrollmentPullApi {}

void main() {
  late Database db;
  late MockEnrollmentPullApi api;
  late SyncMetaDao syncMeta;
  late List<FeeTariffLocalModel> capturedTariffs;
  late List<String> capturedYears;
  late List<BoutiqueArticleLocalModel> capturedBoutiqueArticles;
  late List<String> capturedBoutiqueYears;
  late List<ReductionTypeLocalModel> capturedReductionTypes;
  late List<ReductionLineLocalModel> capturedReductionLines;
  late List<String> capturedReductionSchoolIds;
  late List<FeeCodeSectionLocalModel> capturedSections;
  late List<String> capturedSectionSchoolIds;
  late List<ExpenseTypeLocalModel> capturedExpenseTypes;
  late List<String> capturedExpenseTypeSchoolIds;
  late List<StaffDocumentTypeLocalModel> capturedStaffDocumentTypes;
  late List<String> capturedStaffDocumentTypeSchoolIds;

  /// Les empreintes de logo passées au seam, cycle par cycle. Sert à prouver
  /// que le tirage est **appelé** — un lot entier peut être vert et inerte.
  late List<({String? thermal, String? display})> syncedLogoRefs;
  late EnrollmentPullRepositoryImpl repo;
  late List<FeeItemLocalModel> capturedFeeItems;
  late List<String>? capturedFeeItemYears;

  const auth = <String, dynamic>{'requiresAuth': true};
  const limit = EnrollmentPullRepositoryImpl.pageLimit;
  var clock = 10000;

  setUp(() async {
    db = await openFullOfflineDb();
    api = MockEnrollmentPullApi();
    syncMeta = SyncMetaDao(db);
    capturedTariffs = [];
    capturedYears = [];
    capturedBoutiqueArticles = [];
    capturedBoutiqueYears = [];
    capturedReductionTypes = [];
    capturedReductionLines = [];
    capturedReductionSchoolIds = [];
    capturedSections = [];
    capturedSectionSchoolIds = [];
    capturedExpenseTypes = [];
    capturedExpenseTypeSchoolIds = [];
    capturedStaffDocumentTypes = [];
    capturedStaffDocumentTypeSchoolIds = [];
    syncedLogoRefs = [];
    capturedFeeItems = [];
    capturedFeeItemYears = null;
    clock = 10000;
    repo = EnrollmentPullRepositoryImpl(
      api: api,
      referentialDao: EnrollmentReferentialDao(db),
      seedDao: EnrollmentSeedDao(db),
      reconciliationDao: EnrollmentReconciliationDao(db),
      replaceTariffs: (tariffs, academicYearIds) async {
        capturedTariffs.addAll(tariffs);
        capturedYears = academicYearIds;
      },
      replaceFeeItems: (items, academicYearIds) async {
        capturedFeeItems.addAll(items);
        capturedFeeItemYears = academicYearIds;
      },
      replaceBoutiqueArticles: (articles, academicYearIds) async {
        capturedBoutiqueArticles.addAll(articles);
        capturedBoutiqueYears = academicYearIds;
      },
      // Capturé pour prouver que le fil EXISTE : sans cette assertion, tout le
      // lot logo pourrait être vert et n'être jamais appelé.
      syncSchoolLogo: (thermalSha, displaySha) async {
        syncedLogoRefs.add((thermal: thermalSha, display: displaySha));
      },
      replaceReductionCatalog: (types, lines, schoolId) async {
        capturedReductionTypes.addAll(types);
        capturedReductionLines.addAll(lines);
        capturedReductionSchoolIds.add(schoolId);
      },
      replaceFeeCodeSections: (sections, schoolId) async {
        capturedSections.addAll(sections);
        capturedSectionSchoolIds.add(schoolId);
      },
      replaceExpenseTypes: (types, schoolId) async {
        capturedExpenseTypes.addAll(types);
        capturedExpenseTypeSchoolIds.add(schoolId);
      },
      replaceStaffDocumentTypes: (types, schoolId) async {
        capturedStaffDocumentTypes.addAll(types);
        capturedStaffDocumentTypeSchoolIds.add(schoolId);
      },
      syncMetaDao: syncMeta,
      requiredAuth: auth,
      currentUser: CurrentUserContext()..set('u1', schoolId: 'school-1'),
      now: () => clock,
    );
  });

  tearDown(() async {
    await db.close();
  });

  HttpResponse<T> httpOk<T>(T body) => HttpResponse(
    body,
    Response(requestOptions: RequestOptions(path: '/'), statusCode: 200),
  );

  DioException notModified304() => DioException(
    requestOptions: RequestOptions(path: '/'),
    response: Response(
      requestOptions: RequestOptions(path: '/'),
      statusCode: 304,
    ),
  );

  DioException network() => DioException(
    requestOptions: RequestOptions(path: '/'),
    type: DioExceptionType.connectionError,
  );

  // Enveloppe keyset (ADR-008/009). `hasMore` → `nextCursor` (progression) ;
  // sinon `nextWatermark` (fin de cycle).
  KeysetPageEnvelope env({
    String? nextCursor,
    String? nextWatermark,
    bool hasMore = false,
    String serverTime = '2026-07-08T10:00:01Z',
  }) => KeysetPageEnvelope(
    nextCursor: nextCursor,
    nextWatermark: nextWatermark,
    hasMore: hasMore,
    serverTime: serverTime,
  );

  /// [withheldTariffs] simule la portion retirée par le serveur (ADR-014 §4) :
  /// `feeTariffs: null`, à ne pas confondre avec `tariffs: const []` qui, lui,
  /// dit que l'école n'a réellement aucun tarif.
  ReferentialBundleDto bundle({
    List<RefFeeTariffDto>? tariffs,
    ReferentialYearBundleDto? previous,
    bool withheldTariffs = false,
    List<RefBoutiqueArticleDto>? boutiqueArticles,
    bool withheldBoutique = true,
    List<RefReductionDto>? reductions,
    RefLogoRefsDto? logoRefs,
    List<RefFeeCodeSectionDto>? feeCodeSections,
    List<RefExpenseTypeDto>? expenseTypes,
    List<RefStaffDocumentTypeDto>? staffDocumentTypes,
    List<RefFeeItemDto>? feeItems,
  }) => ReferentialBundleDto(
    school: const RefSchoolDto(id: 'sch-1', name: 'Ecole Etoile'),
    logoRefs: logoRefs,
    current: ReferentialYearBundleDto(
      academicYear: const RefAcademicYearDto(
        id: 'ay-1',
        name: '2026',
        isCurrent: true,
      ),
      schoolLevelGroups: const [],
      schoolLevels: const [],
      feeTariffs: withheldTariffs
          ? null
          : tariffs ??
                const [
                  RefFeeTariffDto(
                    id: 'tar-1',
                    feeCode: 'INSCRIPTION',
                    schoolLevelGroupId: 'grp-1',
                    schoolLevelId: 'lvl-1',
                    amountInCents: 5000,
                    currency: 'USD',
                    academicYearId: 'ay-1',
                  ),
                ],
      boutiqueArticles: withheldBoutique
          ? null
          : (boutiqueArticles ?? const []),
      feeItems: feeItems,
    ),
    previous: previous,
    // Défaut `null` = section absente : c'est ce que répond un serveur qui
    // caviarde le barème, et le pull doit s'en accommoder sans rien faire.
    reductions: reductions,
    feeCodeSections: feeCodeSections,
    expenseTypes: expenseTypes,
    staffDocumentTypes: staffDocumentTypes,
    serverTime: '2026-07-08T10:00:00Z',
  );

  ReenrollmentCandidateDto candidate({
    required String studentId,
    String matriculationNumber = 'KIN-2025-0001',
  }) => ReenrollmentCandidateDto(
    studentId: studentId,
    matriculationNumber: matriculationNumber,
    firstName: 'Amina',
    lastName: 'Moke',
    surname: 'Junior',
    gender: 'FEMALE',
    dateOfBirth: '2015-04-02',
    birthPlace: 'Kinshasa',
  );

  ReenrollmentCohortPageDto cohortPage({
    required List<ReenrollmentCandidateDto> items,
    required bool bootstrapComplete,
    String? nextCursorId,
    String serverTime = '2026-07-08T10:00:00Z',
  }) => ReenrollmentCohortPageDto(
    items: items,
    nextCursorId: nextCursorId,
    bootstrapComplete: bootstrapComplete,
    serverTime: serverTime,
  );

  PreEnrollmentDto preItem({String updatedAt = '2026-07-08T09:30:00Z'}) =>
      PreEnrollmentDto(
        id: 'pre-1',
        firstName: 'Beni',
        lastName: 'Kabila',
        surname: 'Divin',
        updatedAt: updatedAt,
      );

  EnrollmentDeltaDto deltaItem({String id = 'e1', String status = 'ACTIVE'}) =>
      EnrollmentDeltaDto(
        id: id,
        studentId: 'stu-1',
        academicYearId: 'ay-1',
        status: status,
        updatedAt: '2026-07-08T10:00:00Z',
        serverUpdatedAt: '2026-07-08T10:00:01Z',
      );

  // ── Snapshot (pull hydratant) : fixtures d'agrégat complet ────────────────
  EnrollmentAggregateSnapshotDto aggregate({
    String enrollmentId = 'e-snap-1',
    String studentId = 'stu-snap-1',
    String status = 'IN_PROGRESS',
    String? updatedAt = '2026-07-08T09:00:00Z',
    String serverUpdatedAt = '2026-07-08T10:00:00Z',
    List<ParentSnapshotDto> parents = const [
      ParentSnapshotDto(
        id: 'par-snap-1',
        firstName: 'Joseph',
        lastName: 'Ilunga',
        phoneNumber: '+243900000001',
        relationshipType: 'FATHER',
      ),
    ],
  }) => EnrollmentAggregateSnapshotDto(
    enrollment: EnrollmentSnapshotDto(
      id: enrollmentId,
      studentId: studentId,
      academicYearId: 'ay-1',
      status: status,
      enrollmentType: 'NEW_ENROLLMENT',
      enrollmentCode: 'ETL-2026-0001',
      enrollmentDate: '2026-07-01',
      firstName: 'Grace',
      lastName: 'Ilunga',
      surname: 'Divine',
      dateOfBirth: '2015-05-05',
      gender: 'FEMALE',
      updatedAt: updatedAt,
    ),
    student: StudentSnapshotDto(
      id: studentId,
      matriculationNumber: 'KIN-2026-0001',
      firstName: 'Grace',
      lastName: 'Ilunga',
      surname: 'Divine',
      gender: 'FEMALE',
      dateOfBirth: '2015-05-05',
    ),
    parents: parents,
    serverUpdatedAt: serverUpdatedAt,
  );

  EnrollmentSnapshotPageDto snapshotPage({
    List<EnrollmentAggregateSnapshotDto>? items,
    KeysetPageEnvelope? page,
  }) => EnrollmentSnapshotPageDto(
    items: items ?? [aggregate()],
    page: page ?? env(nextWatermark: 'WM-SNAP'),
  );

  // ── Barème de réductions (ADR-021 V1) ─────────────────────────────────────
  //
  // Le barème descend à la RACINE du bundle : les deux tables n'ont pas
  // d'`academic_year_id`, donc la purge est scopée par ÉCOLE. C'est le seul
  // référentiel du module dans ce cas, et cela lui retire le filet des autres :
  // ailleurs, un pull qui range mal fait apparaître un référentiel VIDE (le
  // filtre d'année ne trouve rien) ; ici, il l'EFFACE.
  // Finances v2 · frais et échéances (contrat §1.4) : le bloc `feeItems[]`
  // et les champs de rang de chaque échéance descendent jusqu'au local.
  group('syncReferential — frais et échéances v2', () {
    test('bloc absent → le seam des frais n\'est pas appelé', () async {
      when(
        () => api.pullReferential(any()),
      ).thenAnswer((_) async => httpOk(bundle()));

      await repo.syncReferential();

      expect(capturedFeeItemYears, isNull);
    });

    test('frais et rangs descendent jusqu\'aux modèles locaux', () async {
      when(() => api.pullReferential(any())).thenAnswer(
        (_) async => httpOk(
          bundle(
            feeItems: const [
              RefFeeItemDto(
                id: 'fi-1',
                academicYearId: 'ay-1',
                name: 'Frais de scolarité',
                feeCode: 'TUITION',
                currency: 'USD',
                sortOrder: 2,
              ),
            ],
            tariffs: const [
              RefFeeTariffDto(
                id: 'tar-2',
                feeCode: 'TUITION',
                schoolLevelGroupId: 'grp-1',
                schoolLevelId: 'lvl-1',
                amountInCents: 8000,
                currency: 'USD',
                academicYearId: 'ay-1',
                feeItemId: 'fi-1',
                installmentRank: 2,
                installmentCount: 3,
                archived: true,
              ),
            ],
          ),
        ),
      );

      await repo.syncReferential();

      expect(capturedFeeItemYears, ['ay-1']);
      expect(capturedFeeItems.single.name, 'Frais de scolarité');
      expect(capturedFeeItems.single.sortOrder, 2);
      final tariff = capturedTariffs.single;
      expect(tariff.feeItemId, 'fi-1');
      expect(tariff.installmentRank, 2);
      expect(tariff.installmentCount, 3);
      expect(tariff.archived, isTrue);
    });

    test('le JSON du bundle se lit (bloc `feeItems`, champs de rang)', () {
      final dto = ReferentialYearBundleDto.fromJson({
        'academicYear': {'id': 'ay-1', 'name': '2026', 'isCurrent': true},
        'schoolLevelGroups': const [],
        'schoolLevels': const [],
        'feeTariffs': [
          {
            'id': 't',
            'feeCode': 'TUITION',
            'schoolLevelGroupId': 'g',
            'schoolLevelId': 'l',
            'amountInCents': 100,
            'currency': 'USD',
            'academicYearId': 'ay-1',
            'feeItemId': 'fi-1',
            'installmentRank': 1,
            'installmentCount': 1,
            'archived': false,
          },
        ],
        'feeItems': [
          {
            'id': 'fi-1',
            'academicYearId': 'ay-1',
            'name': 'Activités',
            'feeCode': 'OTHER',
            'currency': 'USD',
            'sortOrder': 4,
            'archived': false,
          },
        ],
      });
      expect(dto.feeItems!.single.sortOrder, 4);
      expect(dto.feeTariffs!.single.installmentCount, 1);
    });
  });

  group('syncReferential — barème de réductions', () {
    test('section absente → le seam n\'est pas appelé du tout', () async {
      when(
        () => api.pullReferential(any()),
      ).thenAnswer((_) async => httpOk(bundle()));

      await repo.syncReferential();

      // `null` dit « pas communiqué » — le serveur caviarde pour qui n'a pas
      // `finance.grid.read`. Appeler le seam avec des listes vides y lirait un
      // ordre de purge, et effacerait le barème dont dépend le guichet d'un
      // autre poste sur la même tablette.
      expect(capturedReductionSchoolIds, isEmpty);
    });

    test('section présente et vide → purge demandée', () async {
      when(
        () => api.pullReferential(any()),
      ).thenAnswer((_) async => httpOk(bundle(reductions: const [])));

      await repo.syncReferential();

      // `[]` est une information : cette école n'a pas de barème. Le seam est
      // appelé, il purgera.
      expect(capturedReductionSchoolIds, ['school-1']);
      expect(capturedReductionTypes, isEmpty);
      expect(capturedReductionLines, isEmpty);
    });

    test('barème descendu → stampé de l\'école de la SESSION', () async {
      when(() => api.pullReferential(any())).thenAnswer(
        (_) async => httpOk(
          bundle(
            reductions: const [
              RefReductionDto(
                code: 'STAFF_CHILD',
                label: 'Enfant du personnel',
                active: true,
                lines: [
                  RefReductionLineDto(feeCode: 'MINERVAL', percentage: 50),
                ],
              ),
            ],
          ),
        ),
      );

      await repo.syncReferential();

      // L'école vient de `CurrentUserContext`, JAMAIS du payload — le bundle
      // porte pourtant `school.id = 'sch-1'`, et c'est bien `school-1`, celle
      // de la session, qui sert de clé de purge.
      expect(capturedReductionSchoolIds, ['school-1']);
      expect(capturedReductionTypes.single.schoolId, 'school-1');
      expect(capturedReductionTypes.single.code, 'STAFF_CHILD');
      expect(capturedReductionLines.single.schoolId, 'school-1');
      expect(capturedReductionLines.single.percentage, 50.0);
      // Le code de rattachement ne vient pas de la ligne — elle n'en porte
      // pas : c'est l'aplatissement qui lui donne celui de son type.
      expect(capturedReductionLines.single.reductionCode, 'STAFF_CHILD');
    });

    test('un type sans barème descend quand même, sans ligne', () async {
      when(() => api.pullReferential(any())).thenAnswer(
        (_) async => httpOk(
          bundle(
            reductions: const [
              RefReductionDto(
                code: 'STAFF_CHILD',
                label: 'Enfant du personnel',
                active: true,
              ),
            ],
          ),
        ),
      );

      await repo.syncReferential();

      // Un type qui ne réduit encore rien se range tel quel : c'est le DAO qui
      // refuse de le proposer au guichet, pas le pull qui le jette. Le jour où
      // le serveur lui pose une ligne, elle arrive avec lui.
      expect(capturedReductionTypes, hasLength(1));
      expect(capturedReductionLines, isEmpty);
    });
  });

  group('syncReferential — titres de sections de frais', () {
    test('section absente → le seam n\'est pas appelé : serveur d\'avant, '
        'le cache reste', () async {
      when(
        () => api.pullReferential(any()),
      ).thenAnswer((_) async => httpOk(bundle()));

      await repo.syncReferential();

      expect(capturedSectionSchoolIds, isEmpty);
    });

    test('titres descendus → stampés de l\'école de la SESSION, rangés à leur '
        'POSITION', () async {
      when(() => api.pullReferential(any())).thenAnswer(
        (_) async => httpOk(
          bundle(
            feeCodeSections: const [
              RefFeeCodeSectionDto(
                code: 'tuition',
                label: ' Frais scolaires annuels ',
              ),
              RefFeeCodeSectionDto(
                code: 'BOARDING',
                label: 'Internat',
                active: false,
              ),
            ],
          ),
        ),
      );

      await repo.syncReferential();

      // L'école de la session, jamais `school.id` du bundle (`sch-1`) : c'est
      // la clé de purge.
      expect(capturedSectionSchoolIds, ['school-1']);
      expect(capturedSections.map((s) => s.schoolId).toSet(), {'school-1'});
      expect(capturedSections.map((s) => s.code), ['TUITION', 'BOARDING']);
      expect(capturedSections.first.label, 'Frais scolaires annuels');
      // Une nature masquée descend quand même : on la nomme encore.
      expect(capturedSections.last.active, isFalse);
      // L'ordre de la liste fait foi : le rang rangé est la position reçue.
      expect(capturedSections.map((s) => s.sortOrder), [0, 1]);
    });
  });

  group('les types de dépense (section `expenseTypes`)', () {
    test(
      'section absente → le seam n\'est jamais appelé, le cache reste',
      () async {
        when(
          () => api.pullReferential(any()),
        ).thenAnswer((_) async => httpOk(bundle()));

        await repo.syncReferential();

        expect(capturedExpenseTypeSchoolIds, isEmpty);
      },
    );

    test(
      'types descendus → école de la SESSION, rang = POSITION reçue',
      () async {
        when(() => api.pullReferential(any())).thenAnswer(
          (_) async => httpOk(
            bundle(
              expenseTypes: const [
                RefExpenseTypeDto(
                  id: 't-carb',
                  code: 'CARBURANT',
                  label: 'Carburant & transport',
                  shortLabel: 'Transport',
                  icon: 'arrow-right-left',
                  color: '#B85C2C',
                  softColor: '#F9EDE6',
                  defaultCurrency: 'CDF',
                ),
                RefExpenseTypeDto(
                  id: 't-div',
                  code: 'DIVERS',
                  label: 'Divers',
                  shortLabel: 'Divers',
                  icon: 'layers',
                  color: '#8C8478',
                  softColor: '#F1EFE9',
                  defaultCurrency: 'CDF',
                  active: false,
                ),
              ],
            ),
          ),
        );

        await repo.syncReferential();

        // L'école de la session, jamais `school.id` du bundle : clé de purge.
        expect(capturedExpenseTypeSchoolIds, ['school-1']);
        expect(capturedExpenseTypes.map((t) => t.id), ['t-carb', 't-div']);
        expect(capturedExpenseTypes.map((t) => t.sortOrder), [0, 1]);
        // Un type masqué descend quand même : il nomme encore ses dépenses.
        expect(capturedExpenseTypes.last.active, isFalse);
      },
    );
  });

  group('les pièces du dossier RH (section `staffDocumentTypes`)', () {
    test('section absente → le seam n\'est jamais appelé', () async {
      when(
        () => api.pullReferential(any()),
      ).thenAnswer((_) async => httpOk(bundle()));

      await repo.syncReferential();

      expect(capturedStaffDocumentTypeSchoolIds, isEmpty);
    });

    test('pièces descendues → école de la SESSION, rang = POSITION', () async {
      when(() => api.pullReferential(any())).thenAnswer(
        (_) async => httpOk(
          bundle(
            staffDocumentTypes: const [
              RefStaffDocumentTypeDto(
                code: 'ID',
                label: "Pièce d'identité",
                alwaysRequired: true,
                requiredFor: [],
              ),
              RefStaffDocumentTypeDto(
                code: 'CT',
                label: 'Contrat de travail',
                alwaysRequired: false,
                requiredFor: ['PERMANENT'],
              ),
            ],
          ),
        ),
      );

      await repo.syncReferential();

      expect(capturedStaffDocumentTypeSchoolIds, ['school-1']);
      expect(capturedStaffDocumentTypes.map((t) => t.code), ['ID', 'CT']);
      expect(capturedStaffDocumentTypes.map((t) => t.sortOrder), [0, 1]);
      expect(capturedStaffDocumentTypes.last.requiredFor, ['PERMANENT']);
    });

    test('une pièce sans code ni libellé est écartée, pas fatale', () {
      final parsed = RefStaffDocumentTypeDto.listOrNull([
        {'code': 'dp', 'label': 'Diplôme', 'alwaysRequired': true},
        {'code': '', 'label': 'Sans code'},
        'illisible',
      ]);

      expect(parsed?.map((t) => t.code), ['DP']);
      expect(parsed?.single.requiredFor, isEmpty);
    });
  });

  group('le logo de l\'école', () {
    /// ⚠️ **La preuve que le fil EXISTE.** Le cache, le tirage, le décodeur et
    /// le renderer peuvent tous être verts sans que rien ne les appelle — c'est
    /// le mode de défaillance nommé de ce dépôt, les gardes jamais branchées.
    /// Ce test regarde le seam, donc l'appel lui-même.
    test('un pull référentiel déclenche le tirage', () async {
      when(() => api.pullReferential(any())).thenAnswer(
        (_) async => httpOk(
          bundle(
            logoRefs: const RefLogoRefsDto(
              displaySha256: 'display-sha',
              thermalSha256: 'thermal-sha',
            ),
          ),
        ),
      );

      await repo.syncReferential();

      expect(syncedLogoRefs, hasLength(1));
      expect(syncedLogoRefs.single.thermal, 'thermal-sha');
      expect(syncedLogoRefs.single.display, 'display-sha');
    });

    /// Une école sans logo passe quand même par le seam, avec deux `null` : le
    /// tirage y lit un ordre de RETIRER la ligne. Ne pas appeler du tout
    /// laisserait une école imprimer indéfiniment un sceau qu'elle a retiré.
    test('sans logo, le seam est appelé avec deux nulls', () async {
      when(
        () => api.pullReferential(any()),
      ).thenAnswer((_) async => httpOk(bundle()));

      await repo.syncReferential();

      expect(syncedLogoRefs, hasLength(1));
      expect(syncedLogoRefs.single.thermal, isNull);
      expect(syncedLogoRefs.single.display, isNull);
    });

    /// ⚠️ **Le logo ne doit JAMAIS faire échouer un pull.** Ce cycle transporte
    /// l'identité de l'établissement, l'année courante et les niveaux ; une
    /// image qui ne descend pas est décorative à côté. Une école perdrait sinon
    /// sa grille tarifaire hors ligne parce que son sceau n'a pas pu être tiré.
    test('un tirage qui lève ne fait pas échouer le cycle', () async {
      final failing = EnrollmentPullRepositoryImpl(
        api: api,
        referentialDao: EnrollmentReferentialDao(db),
        seedDao: EnrollmentSeedDao(db),
        reconciliationDao: EnrollmentReconciliationDao(db),
        replaceTariffs: (_, _) async {},
        replaceBoutiqueArticles: (_, _) async {},
        replaceReductionCatalog: (_, _, _) async {},
        replaceFeeCodeSections: (_, _) async {},
        replaceExpenseTypes: (_, _) async {},
        replaceStaffDocumentTypes: (_, _) async {},
        syncSchoolLogo: (_, _) async => throw StateError('route en panne'),
        syncMetaDao: syncMeta,
        requiredAuth: const {},
        currentUser: CurrentUserContext()..set('u-1', schoolId: 'sch-1'),
        now: () => clock,
      );
      when(
        () => api.pullReferential(any()),
      ).thenAnswer((_) async => httpOk(bundle()));

      final result = await failing.syncReferential();

      expect(result.isRight(), isTrue, reason: 'le cycle a échoué sur un logo');
    });
  });

  group('syncReferential (bundle always-200)', () {
    test(
      '200 → upsert local + tarifs délégués + curseur = serverTime',
      () async {
        when(
          () => api.pullReferential(any()),
        ).thenAnswer((_) async => httpOk(bundle()));

        final result = await repo.syncReferential();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.notModified, isFalse);
        expect(outcome.upserted, 3); // 1 école + 1 année + 1 tarif
        // Horloge SERVEUR (serverTime du bundle), pas l'horloge locale.
        expect(
          outcome.serverTimeMs,
          DateTime.parse('2026-07-08T10:00:00Z').millisecondsSinceEpoch,
        );
        expect(await db.query('ref_school'), hasLength(1));
        expect(await db.query('ref_academic_years'), hasLength(1));
        expect(capturedTariffs, hasLength(1));
        expect(capturedTariffs.single.label, 'INSCRIPTION'); // repli fee_code
        expect(capturedTariffs.single.amountInCents, 5000);
        expect(capturedYears, ['ay-1']); // purge scopée aux années du bundle
        // Curseur = serverTime du bundle, plus de query param académique.
        verify(() => api.pullReferential(auth)).called(1);
        expect(
          await syncMeta.getCursor(
            EnrollmentPullRepositoryImpl.referentialResource,
          ),
          '2026-07-08T10:00:00Z',
        );
        expect(
          await syncMeta.getSyncedAt(
            EnrollmentPullRepositoryImpl.referentialResource,
          ),
          10000,
        );
      },
    );

    test(
      'previous non-null → tarifs des deux années agrégés et années scopées',
      () async {
        when(() => api.pullReferential(any())).thenAnswer(
          (_) async => httpOk(
            bundle(
              previous: const ReferentialYearBundleDto(
                academicYear: RefAcademicYearDto(
                  id: 'ay-0',
                  name: '2025',
                  isCurrent: false,
                ),
                schoolLevelGroups: [],
                schoolLevels: [],
                feeTariffs: [
                  RefFeeTariffDto(
                    id: 'tar-0',
                    feeCode: 'INSCRIPTION',
                    schoolLevelGroupId: 'grp-0',
                    schoolLevelId: 'lvl-0',
                    amountInCents: 4500,
                    currency: 'USD',
                    academicYearId: 'ay-0',
                  ),
                ],
              ),
            ),
          ),
        );

        final result = await repo.syncReferential();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.upserted, 5); // 1 école + 2 années + 2 tarifs
        expect(capturedTariffs, hasLength(2));
        expect(capturedYears, containsAll(['ay-1', 'ay-0']));
        expect(await db.query('ref_academic_years'), hasLength(2));
      },
    );

    // Le code d'un tarif traverse le pull jusqu'au modèle local (v39). Sans lui
    // en base, une créance ne peut être nommée que par sa nature, et sept
    // tranches de minerval s'affichent sept fois « Minerval ».
    test('le code d\'un tarif descend jusqu\'au modèle local', () async {
      when(() => api.pullReferential(any())).thenAnswer(
        (_) async => httpOk(
          bundle(
            tariffs: const [
              RefFeeTariffDto(
                id: 'tar-om2',
                feeCode: 'EXAMINATION',
                code: 'OM2',
                label: 'Organisation matériel examens — 2/3',
                schoolLevelGroupId: 'grp-1',
                schoolLevelId: 'lvl-1',
                amountInCents: 500000,
                currency: 'CDF',
                academicYearId: 'ay-1',
              ),
            ],
          ),
        ),
      );

      await repo.syncReferential();

      expect(capturedTariffs.single.code, 'OM2');
      expect(
        capturedTariffs.single.label,
        'Organisation matériel examens — 2/3',
      );
    });

    /// Un serveur qui ne sert pas le champ laisse le code à `null` — **jamais
    /// à la nature**. Le fabriquer ici ferait passer « l'école n'a pas saisi de
    /// code » pour « elle en a saisi un », et l'écran afficherait
    /// « Minerval (TUITION) » partout au lieu de se taire.
    test('code absent du fil → null, pas la nature', () async {
      when(() => api.pullReferential(any())).thenAnswer(
        (_) async => httpOk(
          bundle(
            tariffs: const [
              RefFeeTariffDto(
                id: 'tar-1',
                feeCode: 'TUITION',
                schoolLevelGroupId: 'grp-1',
                schoolLevelId: 'lvl-1',
                amountInCents: 450000,
                currency: 'CDF',
                academicYearId: 'ay-1',
              ),
            ],
          ),
        ),
      );

      await repo.syncReferential();

      expect(capturedTariffs.single.code, isNull);
      // Le libellé, lui, garde son repli historique sur la nature : il est
      // NOT NULL en base, là où le code est nullable.
      expect(capturedTariffs.single.label, 'TUITION');
    });

    // ADR-014 §4 — la grille tarifaire est retirée du bundle pour qui n'a pas
    // `finance.grid.read`. La purge scopée ne connaît que l'année, jamais le
    // compte : la déclencher sur une portion absente effacerait, sur une
    // tablette partagée, la grille dont dépend l'inscription hors ligne d'un
    // autre poste.
    test(
      'portion tarifaire retirée (null) → aucune purge, le reste s\'applique',
      () async {
        when(
          () => api.pullReferential(any()),
        ).thenAnswer((_) async => httpOk(bundle(withheldTariffs: true)));

        final result = await repo.syncReferential();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.upserted, 2); // 1 école + 1 année, aucun tarif
        expect(capturedTariffs, isEmpty);
        // Le point qui compte : `replaceTariffs` n'est pas appelé du tout.
        expect(capturedYears, isEmpty);
        // École, années et niveaux s'appliquent normalement — l'amorçage de
        // l'application ne dépend pas de la portion réservée.
        expect(await db.query('ref_school'), hasLength(1));
        expect(await db.query('ref_academic_years'), hasLength(1));
      },
    );

    test(
      'portion présente mais vide ([]) → purge légitime de l\'année',
      () async {
        when(
          () => api.pullReferential(any()),
        ).thenAnswer((_) async => httpOk(bundle(tariffs: const [])));

        final result = await repo.syncReferential();

        expect(result.isRight(), isTrue);
        expect(capturedTariffs, isEmpty);
        // « Cette école n'a plus aucun tarif » est une information : les
        // lignes locales de l'année doivent disparaître.
        expect(capturedYears, ['ay-1']);
      },
    );

    // ── section `boutiqueArticles` (ADR-020 F4) ───────────────────────────
    //
    // Même caviardage que la grille tarifaire, même piège, et une conséquence
    // qui porte de l'argent : purger sur une section ABSENTE effacerait, sur
    // une tablette partagée, le catalogue dont dépend la caisse d'un autre
    // poste — qui vendrait alors sans savoir à quel prix.
    test(
      'catalogue retiré (null) → le seam boutique n\'est pas appelé',
      () async {
        when(
          () => api.pullReferential(any()),
        ).thenAnswer((_) async => httpOk(bundle()));

        final result = await repo.syncReferential();

        expect(result.isRight(), isTrue);
        expect(capturedBoutiqueArticles, isEmpty);
        // Le point qui compte : AUCUNE année transmise, donc aucune purge.
        expect(capturedBoutiqueYears, isEmpty);
      },
    );

    test(
      'catalogue présent mais vide ([]) → purge légitime de l\'année',
      () async {
        when(
          () => api.pullReferential(any()),
        ).thenAnswer((_) async => httpOk(bundle(withheldBoutique: false)));

        final result = await repo.syncReferential();

        expect(result.isRight(), isTrue);
        expect(capturedBoutiqueArticles, isEmpty);
        // « La boutique n'a aucun article » est une information, à la
        // différence de « je ne te montre pas le catalogue ».
        expect(capturedBoutiqueYears, ['ay-1']);
      },
    );

    test('un article descend avec sa grille et son mode déclaré', () async {
      when(() => api.pullReferential(any())).thenAnswer(
        (_) async => httpOk(
          bundle(
            withheldBoutique: false,
            boutiqueArticles: const [
              RefBoutiqueArticleDto(
                id: 'art-polo',
                academicYearId: 'ay-1',
                code: 'POLO',
                label: 'Polo Lacoste',
                family: 'UNIFORME',
                pricingMode: 'PRIX_PAR_NIVEAU',
                levelPrices: [
                  RefBoutiqueLevelPriceDto(
                    schoolLevelId: 'lvl-1',
                    priceInCents: 1000,
                  ),
                  RefBoutiqueLevelPriceDto(
                    schoolLevelId: 'lvl-2',
                    priceInCents: 1500,
                  ),
                ],
                currency: 'USD',
              ),
            ],
          ),
        ),
      );

      final result = await repo.syncReferential();

      expect(result.isRight(), isTrue);
      final article = capturedBoutiqueArticles.single;
      expect(article.id, 'art-polo');
      // Le mode descend EN CLAIR : c'est la seule chose qui dira à la caisse
      // qu'elle doit demander un niveau.
      expect(article.pricingMode, 'PRIX_PAR_NIVEAU');
      expect(article.levelPrices, {'lvl-1': 1000, 'lvl-2': 1500});
    });

    test('un article d\'une autre année est ignoré, jamais reclassé', () async {
      // La purge est scopée par année. Ranger d'office cet article sous
      // l'année du bundle rendrait invisible le catalogue de la sienne, sans
      // qu'aucune requête n'échoue.
      when(() => api.pullReferential(any())).thenAnswer(
        (_) async => httpOk(
          bundle(
            withheldBoutique: false,
            boutiqueArticles: const [
              RefBoutiqueArticleDto(
                id: 'art-vieux',
                academicYearId: 'ay-INTRUSE',
                code: 'OLD',
                label: 'Article d\'une autre année',
                family: 'UNIFORME',
                pricingMode: 'PRIX_UNIQUE',
                unitPriceInCents: 500,
                currency: 'USD',
              ),
            ],
          ),
        ),
      );

      final result = await repo.syncReferential();

      expect(result.isRight(), isTrue);
      expect(capturedBoutiqueArticles, isEmpty);
      expect(capturedBoutiqueYears, ['ay-1']);
    });

    test(
      'portion retirée sur `current` seulement → seule l\'année de `previous` '
      'est purgée',
      () async {
        when(() => api.pullReferential(any())).thenAnswer(
          (_) async => httpOk(
            bundle(
              withheldTariffs: true,
              previous: const ReferentialYearBundleDto(
                academicYear: RefAcademicYearDto(
                  id: 'ay-0',
                  name: '2025',
                  isCurrent: false,
                ),
                schoolLevelGroups: [],
                schoolLevels: [],
                feeTariffs: [
                  RefFeeTariffDto(
                    id: 'tar-0',
                    feeCode: 'INSCRIPTION',
                    schoolLevelGroupId: 'grp-0',
                    schoolLevelId: 'lvl-0',
                    amountInCents: 4500,
                    currency: 'USD',
                    academicYearId: 'ay-0',
                  ),
                ],
              ),
            ),
          ),
        );

        await repo.syncReferential();

        expect(capturedTariffs, hasLength(1));
        expect(capturedYears, ['ay-0']);
      },
    );

    test('curseur mémorisé n\'empêche pas le re-fetch (always-200)', () async {
      await syncMeta.setCursor(
        EnrollmentPullRepositoryImpl.referentialResource,
        cursor: '2026-07-01T00:00:00Z',
        syncedAt: 1,
      );
      when(
        () => api.pullReferential(any()),
      ).thenAnswer((_) async => httpOk(bundle()));

      await repo.syncReferential();

      // Toujours re-fetché (jamais de conditionnel), curseur avancé au serverTime.
      verify(() => api.pullReferential(auth)).called(1);
      expect(
        await syncMeta.getCursor(
          EnrollmentPullRepositoryImpl.referentialResource,
        ),
        '2026-07-08T10:00:00Z',
      );
    });

    test('erreur réseau → NetworkFailure', () async {
      when(() => api.pullReferential(any())).thenThrow(network());

      final result = await repo.syncReferential();

      expect(result.fold((f) => f, (_) => null), isA<NetworkFailure>());
    });

    test('DioException portant une Failure (interceptor) → relayée telle '
        'quelle', () async {
      const failure = ServerFailure('Session expirée');
      when(() => api.pullReferential(any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/'),
          error: failure,
        ),
      );

      final result = await repo.syncReferential();

      expect(result.fold((f) => f, (_) => null), same(failure));
    });

    test('échec du seam tarifs → Left(ServerFailure) et curseur NON '
        'avancé', () async {
      final failingRepo = EnrollmentPullRepositoryImpl(
        api: api,
        referentialDao: EnrollmentReferentialDao(db),
        seedDao: EnrollmentSeedDao(db),
        reconciliationDao: EnrollmentReconciliationDao(db),
        replaceTariffs: (_, _) async =>
            throw StateError('ref_fee_tariffs indisponible'),
        replaceBoutiqueArticles: (_, _) async {},
        replaceReductionCatalog: (_, _, _) async {},
        replaceFeeCodeSections: (_, _) async {},
        replaceExpenseTypes: (_, _) async {},
        replaceStaffDocumentTypes: (_, _) async {},
        syncSchoolLogo: (_, _) async {},
        syncMetaDao: syncMeta,
        requiredAuth: auth,
        currentUser: CurrentUserContext()..set('u1', schoolId: 'school-1'),
        now: () => clock,
      );
      when(
        () => api.pullReferential(any()),
      ).thenAnswer((_) async => httpOk(bundle()));

      final result = await failingRepo.syncReferential();

      expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
      expect(
        await syncMeta.getCursor(
          EnrollmentPullRepositoryImpl.referentialResource,
        ),
        isNull, // rejoué intégralement au prochain pull
      );
    });
  });

  group('syncReenrollmentCohort (statique, paginé par cursorId)', () {
    test(
      'page unique complète → snapshot remplacé + curseur serverTime',
      () async {
        when(
          () => api.pullReenrollmentCohort(any(), any(), any(), any()),
        ).thenAnswer(
          (_) async => httpOk(
            cohortPage(
              items: [candidate(studentId: 'stu-1')],
              bootstrapComplete: true,
            ),
          ),
        );

        final result = await repo.syncReenrollmentCohort();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.upserted, 1);
        expect(await db.query('ref_previous_year_students'), hasLength(1));
        expect(
          outcome.serverTimeMs,
          DateTime.parse('2026-07-08T10:00:00Z').millisecondsSinceEpoch,
        );
        expect(
          await syncMeta.getCursor(EnrollmentPullRepositoryImpl.cohortResource),
          '2026-07-08T10:00:00Z',
        );
        // 1re page : cursorId & previousAcademicYearId absents, limit envoyé.
        verify(
          () => api.pullReenrollmentCohort(auth, null, null, limit),
        ).called(1);
      },
    );

    test(
      'roster complet, année non résolue → skip via clé de repli non scopée',
      () async {
        // Aucune année courante en base (référentiel non pullé) → marqueur de repli
        // = clé non scopée [cohortResource]. Sa présence court-circuite le pull.
        await syncMeta.setCursor(
          EnrollmentPullRepositoryImpl.cohortResource,
          cursor: '2026-07-08T10:00:00Z',
          syncedAt: 1,
        );

        final result = await repo.syncReenrollmentCohort();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.notModified, isTrue);
        // Aucun appel réseau : la cohorte figée n'est pas re-scannée.
        verifyNever(
          () => api.pullReenrollmentCohort(any(), any(), any(), any()),
        );
      },
    );

    test(
      'roster complet pour l\'année courante → skip (marqueur scopé saison)',
      () async {
        await db.insert('ref_academic_years', {
          'id': 'ay-1',
          'name': '2025-2026',
          'is_current': 1,
        });
        await syncMeta.setCursor(
          '${EnrollmentPullRepositoryImpl.cohortResource}:ay-1',
          cursor: '2026-07-08T10:00:00Z',
          syncedAt: 1,
        );

        final result = await repo.syncReenrollmentCohort();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.notModified, isTrue);
        verifyNever(
          () => api.pullReenrollmentCohort(any(), any(), any(), any()),
        );
      },
    );

    test(
      'rollover d\'année : marqueur de l\'ancienne saison → re-pull + nouveau '
      'marqueur',
      () async {
        // Nouvelle saison active = ay-2, mais marqueur seulement pour ay-1.
        await db.insert('ref_academic_years', {
          'id': 'ay-2',
          'name': '2026-2027',
          'is_current': 1,
        });
        await syncMeta.setCursor(
          '${EnrollmentPullRepositoryImpl.cohortResource}:ay-1',
          cursor: '2025-07-08T10:00:00Z',
          syncedAt: 1,
        );
        when(
          () => api.pullReenrollmentCohort(any(), any(), any(), any()),
        ).thenAnswer(
          (_) async => httpOk(
            cohortPage(
              items: [candidate(studentId: 'stu-new')],
              bootstrapComplete: true,
            ),
          ),
        );

        final result = await repo.syncReenrollmentCohort();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.upserted, 1);
        // L'ancien marqueur ay-1 n'empêche pas le re-pull de la nouvelle saison…
        verify(
          () => api.pullReenrollmentCohort(auth, null, null, limit),
        ).called(1);
        // …et le nouveau roster est marqué sous ay-2.
        expect(
          await syncMeta.getCursor(
            '${EnrollmentPullRepositoryImpl.cohortResource}:ay-2',
          ),
          '2026-07-08T10:00:00Z',
        );
      },
    );

    test(
      'multi-pages : accumule jusqu\'à bootstrapComplete puis swap',
      () async {
        var call = 0;
        when(
          () => api.pullReenrollmentCohort(any(), any(), any(), any()),
        ).thenAnswer((_) async {
          call++;
          return call == 1
              ? httpOk(
                  cohortPage(
                    items: [candidate(studentId: 'stu-1')],
                    bootstrapComplete: false,
                    nextCursorId: 'stu-1',
                  ),
                )
              : httpOk(
                  cohortPage(
                    items: [candidate(studentId: 'stu-2')],
                    bootstrapComplete: true,
                  ),
                );
        });

        final result = await repo.syncReenrollmentCohort();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.upserted, 2); // les 2 pages remplacées d'un bloc
        expect(await db.query('ref_previous_year_students'), hasLength(2));
        // 2e page tirée avec cursorId = studentId du dernier item de la page 1.
        final captured = verify(
          () => api.pullReenrollmentCohort(any(), captureAny(), any(), any()),
        ).captured;
        expect(captured, [null, 'stu-1']);
      },
    );

    test(
      'page vide COMPLÈTE après cohorte locale → wipe rapporté updated',
      () async {
        await db.insert('ref_previous_year_students', {
          'student_id': 'stu-radie',
          'matriculation_number': 'KIN-2025-0009',
          'first_name': 'Radié',
          'last_name': 'Moke',
          'gender': 'MALE',
          'date_of_birth': '2014-01-01',
          'synced_at': 1,
        });
        when(
          () => api.pullReenrollmentCohort(any(), any(), any(), any()),
        ).thenAnswer(
          (_) async =>
              httpOk(cohortPage(items: const [], bootstrapComplete: true)),
        );

        final result = await repo.syncReenrollmentCohort();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.notModified, isFalse); // le wipe EST un changement local
        expect(outcome.upserted, 1);
        expect(await db.query('ref_previous_year_students'), isEmpty);
      },
    );

    test(
      'interruption réseau mi-roster → roster préservé, curseur NON avancé',
      () async {
        await db.insert('ref_previous_year_students', {
          'student_id': 'stu-existant',
          'matriculation_number': 'KIN-2024-0001',
          'first_name': 'Ancien',
          'last_name': 'Roster',
          'gender': 'MALE',
          'date_of_birth': '2013-01-01',
          'synced_at': 1,
        });
        var call = 0;
        when(
          () => api.pullReenrollmentCohort(any(), any(), any(), any()),
        ).thenAnswer((_) async {
          call++;
          if (call == 1) {
            return httpOk(
              cohortPage(
                items: [candidate(studentId: 'stu-1')],
                bootstrapComplete: false,
                nextCursorId: 'stu-1',
              ),
            );
          }
          throw network();
        });

        final result = await repo.syncReenrollmentCohort();

        expect(result.fold((f) => f, (_) => null), isA<NetworkFailure>());
        // Jamais un demi-roster : l'ancien snapshot est intact, curseur non posé.
        final rows = await db.query('ref_previous_year_students');
        expect(rows, hasLength(1));
        expect(rows.single['student_id'], 'stu-existant');
        expect(
          await syncMeta.getCursor(EnrollmentPullRepositoryImpl.cohortResource),
          isNull,
        );
      },
    );

    test('serveur non-avançant (même nextCursorId, jamais complete) → arrêt '
        'sûr, roster jeté', () async {
      // Le serveur ré-émet le même cursorId sans jamais compléter : la garde
      // anti-boucle doit stopper (sinon `all` gonfle à l'infini en mémoire).
      when(
        () => api.pullReenrollmentCohort(any(), any(), any(), any()),
      ).thenAnswer(
        (_) async => httpOk(
          cohortPage(
            items: [candidate(studentId: 'stu-1')],
            bootstrapComplete: false,
            nextCursorId: 'stu-1',
          ),
        ),
      );

      final result = await repo.syncReenrollmentCohort().timeout(
        const Duration(seconds: 5),
      );

      // Pas de progrès → roster incomplet : jamais un demi-roster remplacé.
      expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
      expect(await db.query('ref_previous_year_students'), isEmpty);
      expect(
        await syncMeta.getCursor(EnrollmentPullRepositoryImpl.cohortResource),
        isNull,
      );
    });

    test('roster incomplet (contrat violé : ni complete ni nextCursorId) → '
        'ServerFailure sans remplacement', () async {
      when(
        () => api.pullReenrollmentCohort(any(), any(), any(), any()),
      ).thenAnswer(
        (_) async => httpOk(
          cohortPage(
            items: [candidate(studentId: 'stu-1')],
            bootstrapComplete: false,
            nextCursorId: null,
          ),
        ),
      );

      final result = await repo.syncReenrollmentCohort();

      expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
      expect(await db.query('ref_previous_year_students'), isEmpty);
      expect(
        await syncMeta.getCursor(EnrollmentPullRepositoryImpl.cohortResource),
        isNull,
      );
    });
  });

  group('syncPreEnrollments (keyset)', () {
    // Le curseur des préinscriptions vit sous une clé SCOPÉE PAR ÉCOLE — le
    // nom de ressource plat, lui, ne sert plus qu'à nommer le flux devant le
    // coordinateur. Le `repo` du `setUp` est monté sur `school-1`.
    final preKey = preEnrollmentsCursorKey('school-1');

    test('page terminale → upsert + curseur = nextWatermark', () async {
      await syncMeta.setCursor(preKey, cursor: 'CUR-PREV', syncedAt: 1);
      when(() => api.pullPreEnrollments(any(), any(), any())).thenAnswer(
        (_) async => httpOk(
          PreEnrollmentsPageDto(
            items: [preItem()],
            page: env(nextWatermark: 'WM-PRE'),
          ),
        ),
      );

      final result = await repo.syncPreEnrollments();

      final outcome = result.getOrElse(() => throw StateError('left'));
      expect(outcome.upserted, 1);
      // Horloge SERVEUR (page.serverTime), pas l'horloge locale.
      expect(
        outcome.serverTimeMs,
        DateTime.parse('2026-07-08T10:00:01Z').millisecondsSinceEpoch,
      );
      // Curseur mémorisé renvoyé verbatim en `cursor`.
      verify(() => api.pullPreEnrollments(auth, 'CUR-PREV', limit)).called(1);
      expect(await syncMeta.getCursor(preKey), 'WM-PRE');
    });

    test(
      'bootstrap (aucun curseur) → cursor null, jamais l\'horloge locale',
      () async {
        when(() => api.pullPreEnrollments(any(), any(), any())).thenAnswer(
          (_) async =>
              httpOk(PreEnrollmentsPageDto(items: const [], page: env())),
        );

        await repo.syncPreEnrollments();

        verify(() => api.pullPreEnrollments(auth, null, limit)).called(1);
      },
    );

    test(
      'page vide de fin (sans watermark) → notModified, curseur conservé',
      () async {
        await syncMeta.setCursor(preKey, cursor: 'CUR-KEEP', syncedAt: 1);
        when(() => api.pullPreEnrollments(any(), any(), any())).thenAnswer(
          (_) async =>
              httpOk(PreEnrollmentsPageDto(items: const [], page: env())),
        );

        final result = await repo.syncPreEnrollments();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.notModified, isTrue);
        expect(
          await syncMeta.getCursor(preKey),
          'CUR-KEEP', // pas de watermark → curseur inchangé
        );
      },
    );

    test('updatedAt illisible → PAS de blocage : ligne appliquée (repli) et '
        'curseur AVANCE (anti poison-page, #21)', () async {
      // Régression : avant #21, un seul horodatage malformé levait FormatException
      // → Left(ServerFailure) → curseur figé → la MÊME page rejouée à l'infini,
      // ressource bloquée en silence. Désormais la page s'applique et avance.
      when(() => api.pullPreEnrollments(any(), any(), any())).thenAnswer(
        (_) async => httpOk(
          PreEnrollmentsPageDto(
            items: [preItem(updatedAt: 'pas-une-date')],
            page: env(nextWatermark: 'WM-PRE'),
          ),
        ),
      );

      final result = await repo.syncPreEnrollments();

      expect(result.isRight(), isTrue);
      expect(
        await syncMeta.getCursor(preKey),
        'WM-PRE', // curseur avancé : plus de rejeu infini de la page empoisonnée
      );
    });

    test('304 → notModified, curseur conservé', () async {
      await syncMeta.setCursor(preKey, cursor: 'CUR-304', syncedAt: 1);
      when(
        () => api.pullPreEnrollments(any(), any(), any()),
      ).thenThrow(notModified304());

      final result = await repo.syncPreEnrollments();

      final outcome = result.getOrElse(() => throw StateError('left'));
      expect(outcome.notModified, isTrue);
      expect(outcome.serverTimeMs, isNull);
      expect(await syncMeta.getCursor(preKey), 'CUR-304');
    });
  });

  // ── Le scope école du curseur des préinscriptions ─────────────────────────
  //
  // LE CURSEUR NE FRANCHIT JAMAIS CE QUI N'A PAS ÉTÉ GARDÉ. La clé était plate
  // (`enrollment_pre_enrollments`) : sur une tablette réaffectée, le second
  // établissement héritait du curseur du premier, le serveur répondait « rien
  // de neuf », et ses propres préinscriptions ne descendaient JAMAIS.
  group('syncPreEnrollments — scope école du curseur', () {
    /// Un second repository, même base, mais monté sur une AUTRE école : c'est
    /// la tablette réaffectée.
    EnrollmentPullRepositoryImpl repoOfSchool(String schoolId) =>
        EnrollmentPullRepositoryImpl(
          api: api,
          referentialDao: EnrollmentReferentialDao(db),
          seedDao: EnrollmentSeedDao(db),
          reconciliationDao: EnrollmentReconciliationDao(db),
          replaceTariffs: (_, _) async {},
          replaceBoutiqueArticles: (_, _) async {},
          replaceReductionCatalog: (_, _, _) async {},
          replaceFeeCodeSections: (_, _) async {},
          replaceExpenseTypes: (_, _) async {},
          replaceStaffDocumentTypes: (_, _) async {},
          syncSchoolLogo: (_, _) async {},
          syncMetaDao: syncMeta,
          requiredAuth: auth,
          currentUser: CurrentUserContext()..set('u2', schoolId: schoolId),
          now: () => clock,
        );

    test('la clé du curseur porte l\'école courante', () async {
      when(() => api.pullPreEnrollments(any(), any(), any())).thenAnswer(
        (_) async => httpOk(
          PreEnrollmentsPageDto(
            items: [preItem()],
            page: env(nextWatermark: 'WM-S1'),
          ),
        ),
      );

      await repo.syncPreEnrollments();

      expect(
        await syncMeta.getCursor(preEnrollmentsCursorKey('school-1')),
        'WM-S1',
      );
      // La clé plate héritée n'est plus jamais écrite.
      expect(
        await syncMeta.getCursor(
          EnrollmentPullRepositoryImpl.preEnrollmentsResource,
        ),
        isNull,
      );
    });

    test('la tablette réaffectée : la seconde école ne reprend pas le curseur '
        'de la première, elle bootstrape', () async {
      // Bout à bout, sans poser le curseur à la main : c'est le pull de
      // l'école 1 qui l'écrit, là où l'implémentation décide de l'écrire. Une
      // clé plate ferait donc bien hériter l'école 2 — ce test tomberait.
      when(() => api.pullPreEnrollments(any(), any(), any())).thenAnswer(
        (_) async => httpOk(
          PreEnrollmentsPageDto(
            items: [preItem()],
            page: env(nextWatermark: 'WM-S1'),
          ),
        ),
      );
      await repo.syncPreEnrollments(); // école 1, cycle complet
      clearInteractions(api);

      // La tablette est réaffectée : nouveau porteur, nouvelle école.
      when(() => api.pullPreEnrollments(any(), any(), any())).thenAnswer(
        (_) async =>
            httpOk(PreEnrollmentsPageDto(items: const [], page: env())),
      );
      await repoOfSchool('school-2').syncPreEnrollments();

      // Avant le scope : `WM-S1` repartait au serveur, qui répondait « rien de
      // neuf » — et l'école 2 ne voyait JAMAIS ses préinscriptions.
      verify(() => api.pullPreEnrollments(auth, null, limit)).called(1);
      // Le jeton de l'école 1 est intact : chaque école avance pour son compte.
      expect(
        await syncMeta.getCursor(preEnrollmentsCursorKey('school-1')),
        'WM-S1',
      );
    });

    test('le curseur hérité sous la clé plate n\'est jamais relu', () async {
      // Le parc migre avec cette ligne en base : elle doit être ignorée, pas
      // adoptée — rien ne dit à quelle école elle appartenait.
      await syncMeta.setCursor(
        EnrollmentPullRepositoryImpl.preEnrollmentsResource,
        cursor: 'WM-HERITE',
        syncedAt: 1,
      );
      when(() => api.pullPreEnrollments(any(), any(), any())).thenAnswer(
        (_) async =>
            httpOk(PreEnrollmentsPageDto(items: const [], page: env())),
      );

      await repo.syncPreEnrollments();

      // Rebootstrap assumé : c'est le seul comportement correct.
      verify(() => api.pullPreEnrollments(auth, null, limit)).called(1);
    });

    test(
      'aucune école courante → ni appel réseau ni écriture de curseur',
      () async {
        // `set` traite une chaîne vide comme absente : schoolId reste `null`.
        final result = await repoOfSchool('').syncPreEnrollments();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.notModified, isTrue);
        expect(outcome.cursor, isNull);
        verifyNever(() => api.pullPreEnrollments(any(), any(), any()));
        // Surtout : aucune ligne `sync_meta`. Se rabattre sur la clé plate
        // rétablirait mot pour mot le défaut refermé ici.
        expect(await syncMeta.getCursor(preEnrollmentsCursorKey('')), isNull);
        expect(
          await syncMeta.getCursor(
            EnrollmentPullRepositoryImpl.preEnrollmentsResource,
          ),
          isNull,
        );
      },
    );
  });

  group('syncEnrollmentDelta (keyset, UPDATE-only)', () {
    setUp(() async {
      // PRÉCONDITION DU DELTA : la base a déjà été hydratée. Le curseur de
      // l'hydratant en est le témoin, et le delta refuse désormais de partir
      // sans lui — sans quoi il consommerait son backlog sur une base vide,
      // en silence (cf. le groupe « garde d'hydratation » plus bas).
      await syncMeta.setCursor(
        EnrollmentPullRepositoryImpl.snapshotsResource,
        cursor: 'WM-SNAP',
        syncedAt: 1000,
      );
      await db.insert('enrollments', {
        'id': 'e1',
        'student_id': 'stu-1',
        'enrollment_type': 'NEW_ENROLLMENT',
        'status': 'IN_PROGRESS',
        'academic_year_id': 'ay-1',
        'enrollment_date': '2026-07-01',
        'sync_status': 'SYNCED',
        'updated_at': 1000,
      });
    });

    test(
      'applique le delta sur une ligne SYNCED + curseur = watermark',
      () async {
        when(
          () => api.pullEnrollmentDelta(any(), any(), any(), any()),
        ).thenAnswer(
          (_) async => httpOk(
            EnrollmentDeltaPageDto(
              items: [deltaItem()],
              page: env(nextWatermark: 'WM-DELTA'),
            ),
          ),
        );

        final result = await repo.syncEnrollmentDelta();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.upserted, 1);
        expect(
          outcome.serverTimeMs,
          DateTime.parse('2026-07-08T10:00:01Z').millisecondsSinceEpoch,
        );
        final row = (await db.query('enrollments')).single;
        expect(row['status'], 'ACTIVE');
        expect(
          await syncMeta.getCursor(EnrollmentPullRepositoryImpl.deltaResource),
          'WM-DELTA',
        );
      },
    );

    test('delta sans effet local (id inconnu) → notModified', () async {
      when(
        () => api.pullEnrollmentDelta(any(), any(), any(), any()),
      ).thenAnswer(
        (_) async => httpOk(
          EnrollmentDeltaPageDto(
            items: [deltaItem(id: 'inconnu')],
            page: env(nextWatermark: 'WM-DELTA'),
          ),
        ),
      );

      final result = await repo.syncEnrollmentDelta();

      final outcome = result.getOrElse(() => throw StateError('left'));
      expect(outcome.notModified, isTrue);
      // ADR-008 : le delta est consommé même sans effet local → curseur avancé.
      expect(
        await syncMeta.getCursor(EnrollmentPullRepositoryImpl.deltaResource),
        'WM-DELTA',
      );
    });

    test(
      'bootstrap (aucun curseur) → cursor null (jamais academicYearId)',
      () async {
        when(
          () => api.pullEnrollmentDelta(any(), any(), any(), any()),
        ).thenAnswer(
          (_) async =>
              httpOk(EnrollmentDeltaPageDto(items: const [], page: env())),
        );

        await repo.syncEnrollmentDelta();

        verify(
          () => api.pullEnrollmentDelta(auth, null, null, limit),
        ).called(1);
      },
    );

    test('reprend depuis le curseur mémorisé', () async {
      await syncMeta.setCursor(
        EnrollmentPullRepositoryImpl.deltaResource,
        cursor: 'CUR-DELTA',
        syncedAt: 1,
      );
      when(
        () => api.pullEnrollmentDelta(any(), any(), any(), any()),
      ).thenAnswer(
        (_) async =>
            httpOk(EnrollmentDeltaPageDto(items: const [], page: env())),
      );

      await repo.syncEnrollmentDelta();

      verify(
        () => api.pullEnrollmentDelta(auth, 'CUR-DELTA', null, limit),
      ).called(1);
    });
  });

  // Le delta est maigre : il ne fait qu'UPDATE des lignes que seul l'hydratant
  // INSERT. Sur une base jamais hydratée il n'est donc pas seulement inutile —
  // il est DESTRUCTEUR : `_keysetPull` mémorise le jeton à chaque page sans
  // regarder `upserted`, donc le backlog serveur est consommé et le curseur
  // avancé au-delà de dossiers que plus rien ne redemandera. Et zéro ligne
  // appliquée est replié en `notModified`, exactement comme un cycle sain :
  // aucune erreur, aucun compteur, rien qui trahisse la perte.
  group('syncEnrollmentDelta — garde d\'hydratation', () {
    test('base jamais hydratée : aucun appel réseau', () async {
      final result = await repo.syncEnrollmentDelta();

      verifyNever(() => api.pullEnrollmentDelta(any(), any(), any(), any()));
      expect(result.isRight(), isTrue);
    });

    test('base jamais hydratée : le curseur du delta NE BOUGE PAS — c\'est '
        'l\'invariant du lot, tout le reste n\'est que confort', () async {
      await syncMeta.setCursor(
        EnrollmentPullRepositoryImpl.deltaResource,
        cursor: 'CUR-INTACT',
        syncedAt: 500,
      );

      await repo.syncEnrollmentDelta();

      expect(
        await syncMeta.getCursor(EnrollmentPullRepositoryImpl.deltaResource),
        'CUR-INTACT',
      );
      // Ni la fraîcheur : bumper `syncedAt` ferait lire « à jour » à une
      // ressource qu'on vient délibérément de ne pas demander.
      expect(
        await syncMeta.getSyncedAt(EnrollmentPullRepositoryImpl.deltaResource),
        500,
      );
    });

    test(
      'base jamais hydratée : rend notModified, jamais une erreur',
      () async {
        final result = await repo.syncEnrollmentDelta();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.notModified, isTrue);
        expect(outcome.upserted, 0);
        // Pas d'échec : le cycle qui hydrate tourne dans la même passe, et
        // compter ceci en panne ferait virer la pastille de synchro au motif
        // d'une précondition qui se lèvera d'elle-même.
        expect(outcome.serverTimeMs, isNull);
      },
    );

    test(
      'CONTRE-ÉPREUVE — dès que l\'hydratant a posé son curseur, le delta part',
      () async {
        await syncMeta.setCursor(
          EnrollmentPullRepositoryImpl.snapshotsResource,
          cursor: 'WM-SNAP',
          syncedAt: 1000,
        );
        when(
          () => api.pullEnrollmentDelta(any(), any(), any(), any()),
        ).thenAnswer(
          (_) async => httpOk(
            EnrollmentDeltaPageDto(
              items: const [],
              page: env(nextWatermark: 'WM-DELTA'),
            ),
          ),
        );

        await repo.syncEnrollmentDelta();

        verify(
          () => api.pullEnrollmentDelta(any(), any(), any(), any()),
        ).called(1);
      },
    );
  });

  group('syncEnrollmentSnapshots (keyset, hydratant)', () {
    test(
      'base vide → hydrate enrollment+student+parents SYNCED + watermark',
      () async {
        when(
          () => api.pullEnrollmentSnapshots(any(), any(), any(), any()),
        ).thenAnswer((_) async => httpOk(snapshotPage()));

        final result = await repo.syncEnrollmentSnapshots();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.upserted, 1);
        expect(
          outcome.serverTimeMs,
          DateTime.parse('2026-07-08T10:00:01Z').millisecondsSinceEpoch,
        );
        final e = (await db.query('enrollments')).single;
        expect(e['id'], 'e-snap-1');
        expect(e['sync_status'], 'SYNCED');
        expect(e['enrollment_code'], 'ETL-2026-0001');
        final s = (await db.query('students')).single;
        expect(s['sync_status'], 'SYNCED');
        expect(s['matriculation_number'], 'KIN-2026-0001');
        // Le snapshot porte bien un e-mail, et il n'est PLUS recopié (ADR-015
        // F8) : l'attente s'inverse volontairement. Le matricule juste au-dessus
        // reste écrit — lui remonte jusqu'au ticket imprimé.
        expect(s['email'], isNull);
        expect(s['phone_number'], isNull);
        expect(await db.query('parents'), hasLength(1));
        final link = (await db.query('student_parent')).single;
        expect(link['relationship_type'], 'FATHER');
        expect(
          await syncMeta.getCursor(
            EnrollmentPullRepositoryImpl.snapshotsResource,
          ),
          'WM-SNAP',
        );
      },
    );

    test(
      'pagination multi-pages : suit nextCursor puis mémorise le watermark',
      () async {
        final agg1 = aggregate(enrollmentId: 'e-p1', studentId: 'stu-p1');
        final agg2 = aggregate(
          enrollmentId: 'e-p2',
          studentId: 'stu-p2',
          parents: const [],
        );
        var call = 0;
        when(
          () => api.pullEnrollmentSnapshots(any(), any(), any(), any()),
        ).thenAnswer((_) async {
          call++;
          return call == 1
              ? httpOk(
                  snapshotPage(
                    items: [agg1],
                    page: env(nextCursor: 'CUR-2', hasMore: true),
                  ),
                )
              : httpOk(
                  snapshotPage(
                    items: [agg2],
                    page: env(nextWatermark: 'WM-END'),
                  ),
                );
        });

        final result = await repo.syncEnrollmentSnapshots();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.upserted, 2); // les 2 pages appliquées
        expect(await db.query('enrollments'), hasLength(2));
        // Bootstrap (null) puis nextCursor de la page 1.
        final captured = verify(
          () => api.pullEnrollmentSnapshots(any(), captureAny(), any(), any()),
        ).captured;
        expect(captured, [null, 'CUR-2']);
        expect(
          await syncMeta.getCursor(
            EnrollmentPullRepositoryImpl.snapshotsResource,
          ),
          'WM-END', // watermark de fin de cycle
        );
      },
    );

    test(
      'interruption réseau mi-cycle : curseur de page mémorisé → reprise',
      () async {
        final agg1 = aggregate(enrollmentId: 'e-p1', studentId: 'stu-p1');
        final agg2 = aggregate(
          enrollmentId: 'e-p2',
          studentId: 'stu-p2',
          parents: const [],
        );

        // Run 1 : page 1 OK (hasMore), page 2 tombe en erreur réseau.
        var call = 0;
        when(
          () => api.pullEnrollmentSnapshots(any(), any(), any(), any()),
        ).thenAnswer((_) async {
          call++;
          if (call == 1) {
            return httpOk(
              snapshotPage(
                items: [agg1],
                page: env(nextCursor: 'CUR-2', hasMore: true),
              ),
            );
          }
          throw network();
        });

        final r1 = await repo.syncEnrollmentSnapshots();
        expect(r1.fold((f) => f, (_) => null), isA<NetworkFailure>());
        expect(await db.query('enrollments'), hasLength(1)); // page 1 appliquée
        // Curseur de progression mémorisé malgré l'échec → reprise possible.
        expect(
          await syncMeta.getCursor(
            EnrollmentPullRepositoryImpl.snapshotsResource,
          ),
          'CUR-2',
        );

        // Run 2 : reprend depuis 'CUR-2' et termine.
        when(
          () => api.pullEnrollmentSnapshots(any(), any(), any(), any()),
        ).thenAnswer(
          (_) async => httpOk(
            snapshotPage(
              items: [agg2],
              page: env(nextWatermark: 'WM-END'),
            ),
          ),
        );

        final r2 = await repo.syncEnrollmentSnapshots();
        expect(r2.isRight(), isTrue);
        expect(await db.query('enrollments'), hasLength(2));
        final captured = verify(
          () => api.pullEnrollmentSnapshots(any(), captureAny(), any(), any()),
        ).captured;
        // null (bootstrap) + CUR-2 (échec) + CUR-2 (reprise run 2).
        expect(captured, [null, 'CUR-2', 'CUR-2']);
        expect(
          await syncMeta.getCursor(
            EnrollmentPullRepositoryImpl.snapshotsResource,
          ),
          'WM-END',
        );
      },
    );

    test('n\'écrase pas une écriture locale non synchronisée (draft '
        'préservé, agrégat sauté)', () async {
      await db.insert('enrollments', {
        'id': 'e-snap-1',
        'student_id': 'stu-snap-1',
        'enrollment_type': 'NEW_ENROLLMENT',
        'status': 'DRAFTED',
        'academic_year_id': 'ay-1',
        'enrollment_date': '2026-07-01',
        'sync_status': 'DRAFT',
        'updated_at': 1,
      });
      when(
        () => api.pullEnrollmentSnapshots(any(), any(), any(), any()),
      ).thenAnswer((_) async => httpOk(snapshotPage()));

      final result = await repo.syncEnrollmentSnapshots();

      final outcome = result.getOrElse(() => throw StateError('left'));
      expect(outcome.notModified, isTrue); // agrégat entièrement sauté
      final e = (await db.query('enrollments')).single;
      expect(e['sync_status'], 'DRAFT'); // préservé
      expect(e['status'], 'DRAFTED');
      expect(await db.query('students'), isEmpty); // rien d'autre écrit
      expect(await db.query('parents'), isEmpty);
    });

    test('rejeu idempotent de la même page → pas de doublon', () async {
      when(
        () => api.pullEnrollmentSnapshots(any(), any(), any(), any()),
      ).thenAnswer((_) async => httpOk(snapshotPage()));

      await repo.syncEnrollmentSnapshots();
      await repo.syncEnrollmentSnapshots();

      expect(await db.query('enrollments'), hasLength(1));
      expect(await db.query('students'), hasLength(1));
      expect(await db.query('parents'), hasLength(1));
      expect(await db.query('student_parent'), hasLength(1));
    });

    test(
      'snapshot plus ancien qu\'une ligne SYNCED locale → ignoré (LWW)',
      () async {
        await db.insert('enrollments', {
          'id': 'e-snap-1',
          'student_id': 'stu-snap-1',
          'enrollment_type': 'NEW_ENROLLMENT',
          'status': 'ACTIVE_RECENT',
          'academic_year_id': 'ay-1',
          'enrollment_date': '2026-07-01',
          'sync_status': 'SYNCED',
          'updated_at': 99999999999999, // très postérieur au snapshot
        });
        when(
          () => api.pullEnrollmentSnapshots(any(), any(), any(), any()),
        ).thenAnswer((_) async => httpOk(snapshotPage()));

        final result = await repo.syncEnrollmentSnapshots();

        final outcome = result.getOrElse(() => throw StateError('left'));
        expect(outcome.notModified, isTrue);
        final e = (await db.query('enrollments')).single;
        expect(
          e['status'],
          'ACTIVE_RECENT',
        ); // ligne locale plus récente conservée
      },
    );

    test('bootstrap (aucun curseur) → cursor null en requête', () async {
      when(
        () => api.pullEnrollmentSnapshots(any(), any(), any(), any()),
      ).thenAnswer(
        (_) async => httpOk(snapshotPage(items: const [], page: env())),
      );

      await repo.syncEnrollmentSnapshots();

      verify(
        () => api.pullEnrollmentSnapshots(auth, null, null, limit),
      ).called(1);
    });

    test('304 → notModified, curseur conservé', () async {
      await syncMeta.setCursor(
        EnrollmentPullRepositoryImpl.snapshotsResource,
        cursor: 'WM-304',
        syncedAt: 1,
      );
      when(
        () => api.pullEnrollmentSnapshots(any(), any(), any(), any()),
      ).thenThrow(notModified304());

      final result = await repo.syncEnrollmentSnapshots();

      final outcome = result.getOrElse(() => throw StateError('left'));
      expect(outcome.notModified, isTrue);
      expect(outcome.serverTimeMs, isNull);
      expect(
        await syncMeta.getCursor(
          EnrollmentPullRepositoryImpl.snapshotsResource,
        ),
        'WM-304',
      );
    });

    test('serveur non-avançant (hasMore + même nextCursor) → arrêt sûr', () async {
      // Le serveur renvoie toujours le même jeton avec hasMore=true : la garde
      // anti-boucle doit stopper le cycle au lieu de rejouer la page à l'infini.
      when(
        () => api.pullEnrollmentSnapshots(any(), any(), any(), any()),
      ).thenAnswer(
        (_) async => httpOk(
          snapshotPage(
            items: [aggregate()],
            page: env(nextCursor: 'STUCK', hasMore: true),
          ),
        ),
      );

      final result = await repo.syncEnrollmentSnapshots().timeout(
        const Duration(seconds: 5),
      );

      expect(result.isRight(), isTrue);
      expect(
        await syncMeta.getCursor(
          EnrollmentPullRepositoryImpl.snapshotsResource,
        ),
        'STUCK',
      );
    });
  });
}

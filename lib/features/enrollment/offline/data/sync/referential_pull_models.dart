import 'package:school_app_flutter/core/staff/local/payroll_settings_seed.dart';
import 'package:school_app_flutter/core/staff/local/staff_attendance_settings_seed.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/ref_staff_document_type_dto.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/pull_json_support.dart';

export 'package:school_app_flutter/features/enrollment/offline/data/sync/ref_staff_document_type_dto.dart';

// Pull du socle référentiel — `GET /api/v1/sync/referential`
// (miroir `openApi.yaml`, amendé par `PLAN_referential_current_previous_FRONT.md`).
// Bundle always-200, gelé sur la saison (D2). Lecture seule → `fromJson`.

/// Bundle racine : identité de l'école + deux slots année (`current`/`previous`).
/// Bundle full **always-200** (jamais 304), gelé sur la saison. `previous` est
/// `null` quand l'école n'a pas d'année antérieure (première année) — jamais un
/// slot vide.
class ReferentialBundleDto {
  final RefSchoolDto school;
  final ReferentialYearBundleDto current;
  final ReferentialYearBundleDto? previous;

  /// Barème de réductions (ADR-021) — **à la racine, pas dans un slot année**.
  /// `reduction_type`/`reduction_line` n'ont pas d'`academic_year_id` : les
  /// loger dans `current`/`previous` les dupliquerait à l'identique. Ils vont
  /// à côté de [school], qui est là pour la même raison.
  ///
  /// **Une seule section, et les lignes du barème dedans.** Le serveur imbrique
  /// (`reductions[].lines[]`) plutôt que de servir une seconde liste à plat :
  /// personne n'a besoin d'une ligne sans son type, et deux listes à joindre
  /// côté client sont deux occasions de les désynchroniser.
  ///
  /// **Nullable, et la nuance porte de l'argent**, comme [ReferentialYearBundleDto.feeTariffs] :
  /// le serveur retire la section pour qui n'a pas `finance.grid.read` et
  /// l'envoie à `null` plutôt qu'à `[]`. `null` = non communiqué,
  /// `[]` = cette école n'a pas de barème. Replier l'un sur l'autre ferait
  /// lire à la purge un ordre de tout supprimer — et ici elle est scopée par
  /// ÉCOLE, donc sur une tablette partagée un pull sans ce droit effacerait le
  /// barème dont dépend le guichet d'un autre poste.
  final List<RefReductionDto>? reductions;

  /// Empreintes du logo de l'école — **frère de [school], jamais dedans**.
  ///
  /// La place n'est pas un détail de rangement. `SchoolDto` est aussi le corps
  /// du `PUT` côté serveur, et tous ses champs y sont obligatoires : y loger des
  /// valeurs **dérivées** et nullables ouvrirait un chemin pour déposer une
  /// empreinte forgée, que le mapping recopierait par nom. Un champ frère est en
  /// lecture pure par construction.
  ///
  /// **`null` = cette école n'a pas de logo**, et la clé est alors PRÉSENTE et
  /// nulle, jamais absente. Le projet serveur n'a aucune politique globale
  /// d'inclusion, donc « absente » et « nulle » ne se déduisent d'aucune règle
  /// générale : c'est constaté sur la charge utile, et c'est pour ça que la
  /// désérialisation teste la valeur et non la présence de la clé.
  final RefLogoRefsDto? logoRefs;

  /// Les titres que l'école donne à ses natures de frais — **toutes** les
  /// natures, masquées comprises, dans l'ordre de l'école. À la racine, comme
  /// [reductions] : la table n'a pas d'année, et renommer y est rétroactif.
  ///
  /// **`null` = serveur d'avant**, et c'est le seul sens possible : le serveur
  /// ne caviarde jamais cette section — un titre n'est ni un prix ni un élève.
  /// Le cache local reste alors tel quel.
  ///
  /// Le contrat la dit **jamais vide** (`minItems: 1`) : une liste vide, ou
  /// dont aucun élément ne se lit, ne peut être qu'un défaut. Elle est lue
  /// comme une absence plutôt que comme un ordre de purger les titres.
  ///
  /// **L'ordre de la liste fait foi** : `sortOrder` peut porter des ex æquo, et
  /// le départage du serveur ne se refait pas ici. C'est la POSITION reçue qui
  /// sera rangée.
  final List<RefFeeCodeSectionDto>? feeCodeSections;

  /// Les types de dépense de l'école — **masqués compris**, dans l'ordre de
  /// l'école. À la racine : un type n'appartient à aucune année.
  ///
  /// Le contrat les dit **jamais caviardés, jamais `null`**. `null` ne peut
  /// donc venir que d'un serveur d'avant le module ; une liste vide, que d'une
  /// école pas encore semée. Dans les deux cas le cache reste tel quel — même
  /// lecture que [feeCodeSections].
  final List<RefExpenseTypeDto>? expenseTypes;

  /// Les pièces du dossier d'un agent RH et les contrats qui les exigent. À la
  /// racine, comme les types de dépense ; `null` = serveur d'avant le module,
  /// le cache reste tel quel.
  final List<RefStaffDocumentTypeDto>? staffDocumentTypes;

  /// Début des cours et tolérance du Pointage RH. À la racine ; `null` =
  /// serveur d'avant le module ou section illisible, le cache reste.
  final StaffAttendanceSettingsSeed? staffAttendanceSettings;

  /// Les réglages de la Paie RH. À la racine ; `null` = serveur d'avant le
  /// module ou section illisible, le cache reste.
  final PayrollSettingsSeed? payrollSettings;

  final String serverTime; // ISO-8601

  const ReferentialBundleDto({
    required this.school,
    required this.current,
    this.previous,
    this.reductions,
    this.logoRefs,
    this.feeCodeSections,
    this.expenseTypes,
    this.staffDocumentTypes,
    this.staffAttendanceSettings,
    this.payrollSettings,
    required this.serverTime,
  });

  factory ReferentialBundleDto.fromJson(
    Map<String, dynamic> j,
  ) => ReferentialBundleDto(
    // `formerStudentSource` (Inscriptions v1, R9) : lu sur l'école, ou au
    // niveau du lot s'il y est servi.
    school: RefSchoolDto.fromJson({
      ...(j['school'] as Map<String, dynamic>),
      if ((j['school'] as Map<String, dynamic>)['formerStudentSource'] ==
              null &&
          j['formerStudentSource'] != null)
        'formerStudentSource': j['formerStudentSource'],
      // Recouvrement v3 (§ 1.5) : `recoverySettings` est servi à la racine du
      // lot ; la règle se range avec l'école, comme la source ci-dessus.
      if (j['recoverySettings'] is Map)
        'defaultRecoveryRule': (j['recoverySettings'] as Map)['defaultRule'],
    }),
    current: ReferentialYearBundleDto.fromJson(
      j['current'] as Map<String, dynamic>,
    ),
    previous: j['previous'] == null
        ? null
        : ReferentialYearBundleDto.fromJson(
            j['previous'] as Map<String, dynamic>,
          ),
    // Volontairement hors de `pullList`, qui replie `null` sur la liste
    // vide : c'est exactement la distinction à préserver ici.
    reductions: j['reductions'] == null
        ? null
        : pullList(j['reductions'], RefReductionDto.fromJson),
    // Testé sur la VALEUR, pas sur la présence de la clé : le serveur envoie
    // `"logoRefs": null` pour une école sans logo, il ne retire pas le champ.
    logoRefs: j['logoRefs'] == null
        ? null
        : RefLogoRefsDto.fromJson(j['logoRefs'] as Map<String, dynamic>),
    // Hors de `pullList` lui aussi : `null` doit rester `null`.
    feeCodeSections: RefFeeCodeSectionDto.listOrNull(j['feeCodeSections']),
    expenseTypes: RefExpenseTypeDto.listOrNull(j['expenseTypes']),
    staffDocumentTypes: RefStaffDocumentTypeDto.listOrNull(
      j['staffDocumentTypes'],
    ),
    staffAttendanceSettings: StaffAttendanceSettingsSeed.tryParse(
      j['staffAttendanceSettings'],
    ),
    payrollSettings: PayrollSettingsSeed.tryParse(j['payrollSettings']),
    serverTime: j['serverTime'] as String,
  );
}

/// Une nature de frais telle que l'école la nomme (`FeeCodeDto` côté serveur).
///
/// Lue **élément par élément, sans lever** : un titre illisible ne doit pas
/// faire tomber le socle entier — c'est lui qui porte l'année, les niveaux et
/// la grille. Un élément sans code est écarté ; un titre blanc, lui, l'est à
/// l'écriture par le DAO, et la nature retombe sur son nom localisé.
///
/// Pas de `sortOrder` ici : le rang rangé est la position dans la liste.
class RefFeeCodeSectionDto {
  final String code;
  final String label;
  final bool active;

  const RefFeeCodeSectionDto({
    required this.code,
    required this.label,
    this.active = true,
  });

  /// L'élément, ou `null` s'il ne se lit pas.
  static RefFeeCodeSectionDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final code = raw['code'];
    if (code is! String || code.trim().isEmpty) return null;
    final label = raw['label'];
    final active = raw['active'];
    return RefFeeCodeSectionDto(
      code: code,
      label: label is String ? label : '',
      // Un serveur qui ne porterait pas le drapeau décrit une nature encore
      // proposée : `true` est le repli sûr, et il ne filtre rien à la lecture.
      active: active is bool ? active : true,
    );
  }

  /// La section entière, ou `null` quand elle n'est pas communiquée : clé
  /// absente, valeur nulle, ou rien de lisible dedans.
  static List<RefFeeCodeSectionDto>? listOrNull(Object? raw) {
    if (raw is! List) return null;
    final sections = [for (final item in raw) ?tryParse(item)];
    return sections.isEmpty ? null : sections;
  }
}

/// Un type de dépense tel que l'école le nomme (`ExpenseTypeDto` côté
/// serveur).
///
/// Lu **élément par élément, sans lever**, comme [RefFeeCodeSectionDto] : un
/// type illisible ne doit pas faire tomber le socle, qui porte l'année et les
/// niveaux. Un élément sans identifiant ou sans libellé est écarté ; les
/// champs de présentation manquants retombent sur un repli neutre (le module
/// sait dessiner une icône inconnue et une couleur illisible).
///
/// Pas de `sortOrder` : le rang rangé est la **position** dans la liste.
class RefExpenseTypeDto {
  final String id;
  final String code;
  final String label;
  final String shortLabel;
  final String icon;
  final String color;
  final String softColor;
  final String defaultCurrency;
  final bool active;

  /// La famille de charges (Dépenses v2 §1.4), absente d'un serveur v1.
  final String? familyCode;
  final String? familyLabel;
  final String? familyShortLabel;
  final String? familyAccounts;
  final int familySortOrder;

  const RefExpenseTypeDto({
    required this.id,
    required this.code,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.color,
    required this.softColor,
    required this.defaultCurrency,
    this.active = true,
    this.familyCode,
    this.familyLabel,
    this.familyShortLabel,
    this.familyAccounts,
    this.familySortOrder = 0,
  });

  /// L'élément, ou `null` s'il ne se lit pas.
  static RefExpenseTypeDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    String text(String key) {
      final value = raw[key];
      return value is String ? value.trim() : '';
    }

    final id = text('id');
    final label = text('label');
    if (id.isEmpty || label.isEmpty) return null;
    final shortLabel = text('shortLabel');
    final active = raw['active'];
    String? optional(String key) {
      final value = text(key);
      return value.isEmpty ? null : value;
    }

    final familyOrder = raw['familySortOrder'];
    return RefExpenseTypeDto(
      id: id,
      code: text('code').toUpperCase(),
      label: label,
      shortLabel: shortLabel.isEmpty ? label : shortLabel,
      icon: text('icon'),
      color: text('color'),
      softColor: text('softColor'),
      // Normalisée, jamais rejetée : une devise ajoutée un jour au serveur ne
      // doit pas faire écarter le type qui la propose.
      defaultCurrency: text('defaultCurrency').toUpperCase(),
      // Sans drapeau, le type est encore proposé : le repli sûr, qui ne masque
      // rien.
      active: active is bool ? active : true,
      familyCode: optional('familyCode')?.toUpperCase(),
      familyLabel: optional('familyLabel'),
      familyShortLabel: optional('familyShortLabel'),
      familyAccounts: optional('familyAccounts'),
      familySortOrder: familyOrder is num ? familyOrder.toInt() : 0,
    );
  }

  /// La section entière, ou `null` quand elle n'est pas communiquée : clé
  /// absente, valeur nulle, liste vide ou rien de lisible dedans.
  static List<RefExpenseTypeDto>? listOrNull(Object? raw) {
    if (raw is! List) return null;
    final types = [for (final item in raw) ?tryParse(item)];
    return types.isEmpty ? null : types;
  }
}

/// Les deux empreintes du logo de l'école, telles que le lot les porte.
///
/// **Deux états seulement, jamais trois.** Ou bien l'objet est absent — l'école
/// n'a pas de logo — ou bien il porte ses **deux** clés, garanties non nulles :
/// les colonnes d'empreinte sont `NOT NULL` côté serveur et les variantes sont
/// dérivées ensemble, en une seule transaction. Il n'y a donc aucun chemin à
/// coder pour un objet à moitié rempli, et en voir un serait un défaut serveur,
/// pas un cas à absorber ici.
///
/// Les valeurs sont des SHA-256 en **hexadécimal minuscule, 64 caractères**,
/// sans préfixe ni guillemets. Ce sont les mêmes chaînes que les routes d'octets
/// acceptent en `If-None-Match`.
///
/// ⚠️ Ces empreintes disent ce que l'école **A**, jamais ce que la tablette
/// **DÉTIENT**. Elles ne doivent jamais construire un `If-None-Match` : après un
/// tirage raté, le serveur répondrait `304` sur une empreinte qu'on n'a pas, et
/// les octets ne descendraient jamais. Cf. `school_logo_cache`.
class RefLogoRefsDto {
  final String displaySha256;
  final String thermalSha256;

  const RefLogoRefsDto({
    required this.displaySha256,
    required this.thermalSha256,
  });

  factory RefLogoRefsDto.fromJson(Map<String, dynamic> j) => RefLogoRefsDto(
    displaySha256: j['displaySha256'] as String,
    thermalSha256: j['thermalSha256'] as String,
  );
}

/// Une nature de réduction du barème de l'école, **et son barème avec elle**
/// (`ReductionSummaryDto` côté serveur).
///
/// Pas d'`id` sur le fil : l'identité d'un type est son [code] dans son école,
/// et le serveur a posé sa contrainte sur ce couple. Rien à fabriquer ici.
class RefReductionDto {
  final String code;
  final String label;
  final bool active;

  /// Les rubriques que ce type réduit. Une section peut n'en porter aucune —
  /// un type sans barème ne réduit rien, et le guichet ne le proposera pas.
  final List<RefReductionLineDto> lines;

  const RefReductionDto({
    required this.code,
    required this.label,
    required this.active,
    this.lines = const [],
  });

  factory RefReductionDto.fromJson(Map<String, dynamic> j) => RefReductionDto(
    code: j['code'] as String,
    label: j['label'] as String,
    // Un serveur qui ne porterait pas le drapeau décrit un barème dont tout
    // est utilisable : `true` est le repli sûr, `false` masquerait tout.
    active: (j['active'] as bool?) ?? true,
    // `pullList` replie `null` sur la liste vide, et c'est ce qu'on veut ici :
    // contrairement à la section racine, une absence de lignes ne signifie
    // rien d'autre que « ce type ne réduit encore rien ».
    lines: pullList(j['lines'], RefReductionLineDto.fromJson),
  );
}

/// Une ligne du barème : ce qu'une nature réduit, sur quelle rubrique.
///
/// Ni id ni code de rattachement : la ligne est **imbriquée dans son type**, et
/// ne se lit jamais seule. C'est l'aplatissement local qui lui donne le code de
/// son parent.
///
/// `percentage` est un pourcentage (0–100), pas de l'argent. Rien ne le calcule
/// en V1 ; il descend, il se range, il attend la V2.
class RefReductionLineDto {
  final String feeCode;
  final double percentage;

  const RefReductionLineDto({required this.feeCode, required this.percentage});

  factory RefReductionLineDto.fromJson(Map<String, dynamic> j) =>
      RefReductionLineDto(
        feeCode: j['feeCode'] as String,
        percentage: (j['percentage'] as num).toDouble(),
      );
}

/// Identité du tenant (école) — racine du bundle, pas rattachée à une année
/// (D5). Réutilisable tel quel si un `SchoolDto` équivalent existe déjà
/// ailleurs côté serveur ; ici greenfield côté front (D6).
class RefSchoolDto {
  final String id;
  final String name;
  final String? country;
  final String? city;
  final String? district;
  final String? municipality;
  final String? address;
  final String? phone;

  /// Le numéro que la famille appelle pour une question de PAIEMENT, distinct
  /// de [phone] qui est celui de l'établissement.
  ///
  /// Additif et facultatif (contrat back du 2026-09-24) : il arrive `null` tant
  /// que le serveur ne le sert pas, et personne ne s'en trouve mal — le ticket
  /// tait la ligne, l'écran laisse le champ vide.
  final String? tillPhone;

  /// Le nombre d'exemplaires qu'imprime d'office l'école, par ticket.
  ///
  /// Facultatif (contrat demandé au back le 2026-09-25) : `null` tant que le
  /// serveur ne le sert pas, et le poste applique alors un exemplaire. Lu comme
  /// un `num` : un décodeur JSON peut rendre `2.0` pour un entier.
  final int? ticketCopies;

  /// Source de « Ancien élève » (R9, réglage D4) : `CHECKBOX` ou
  /// `REENROLLMENT_MODULE`. `null` = serveur d'avant la v1 (case).
  final String? formerStudentSource;

  /// Règle « en ordre » présélectionnée par l'école (Recouvrement v3) :
  /// `FULLY_SETTLED` ou `EXIGIBLE_SETTLED`. `null` = serveur d'avant la v3.
  final String? defaultRecoveryRule;

  /// Carnet de reçus activé par la plateforme (audit FAC-01). Absent = faux.
  final bool receiptBookNumbering;

  /// La base de la page de vérification des QR signés (audit FAC-13), sans
  /// `/` final, propre à l'environnement. Absente : pas de QR signé.
  final String? receiptVerifyBaseUrl;

  final String? email;

  const RefSchoolDto({
    required this.id,
    required this.name,
    this.country,
    this.city,
    this.district,
    this.municipality,
    this.address,
    this.phone,
    this.tillPhone,
    this.ticketCopies,
    this.email,
    this.formerStudentSource,
    this.defaultRecoveryRule,
    this.receiptBookNumbering = false,
    this.receiptVerifyBaseUrl,
  });

  factory RefSchoolDto.fromJson(Map<String, dynamic> j) => RefSchoolDto(
    id: j['id'] as String,
    name: j['name'] as String,
    country: j['country'] as String?,
    city: j['city'] as String?,
    district: j['district'] as String?,
    municipality: j['municipality'] as String?,
    address: j['address'] as String?,
    phone: j['phone'] as String?,
    tillPhone: j['tillPhone'] as String?,
    ticketCopies: (j['ticketCopies'] as num?)?.toInt(),
    email: j['email'] as String?,
    formerStudentSource: j['formerStudentSource'] as String?,
    defaultRecoveryRule: j['defaultRecoveryRule'] as String?,
    receiptBookNumbering: j['receiptBookNumbering'] == true,
    receiptVerifyBaseUrl: j['receiptVerifyBaseUrl'] as String?,
  );
}

/// Socle d'une année (`current` ou `previous`) : année + cycles/niveaux/tarifs
/// de CETTE année. `current`/`previous` partagent exactement cette forme (D2).
class ReferentialYearBundleDto {
  final RefAcademicYearDto academicYear;
  final List<RefSchoolLevelGroupDto> schoolLevelGroups;
  final List<RefSchoolLevelDto> schoolLevels;

  /// Grille tarifaire — **nullable, et la nuance porte de l'argent** (ADR-014
  /// §4). Le serveur retire cette portion du bundle pour qui ne détient pas
  /// `finance.grid.read` et l'envoie à `null` plutôt qu'à `[]`, précisément
  /// pour ne pas laisser croire que l'école n'a pas de tarifs. `null` = non
  /// communiquée, `[]` = réellement aucune. La purge scopée du côté local
  /// dépend de cette distinction : voir `_applyReferential`.
  final List<RefFeeTariffDto>? feeTariffs;

  /// Catalogue boutique **vendable** de l'année — nullable pour exactement la
  /// même raison que [feeTariffs], et avec la même conséquence sur la purge
  /// (ADR-020, décision F4). Le serveur le retire du bundle pour qui ne détient
  /// pas `boutique.catalog.read` et l'envoie à `null` plutôt qu'à `[]`.
  ///
  /// La nuance décide de deux écrans distincts : `null` → « catalogue non
  /// communiqué », `[]` → « la boutique n'a pas encore d'article ». Les replier
  /// l'un sur l'autre ferait conclure au guichet que l'école n'a rien
  /// paramétré, alors qu'il lui manque un droit.
  ///
  /// Les articles retirés de la vente n'y descendent pas : le poste reçoit ce
  /// qu'il peut vendre.
  final List<RefBoutiqueArticleDto>? boutiqueArticles;

  /// Les frais de l'année (Finances v2, contrat §1.4) — nullable pour la même
  /// raison que [feeTariffs] : `null` = non communiqués (droit absent ou
  /// serveur d'avant le lot B1), `[]` = aucun frais.
  final List<RefFeeItemDto>? feeItems;

  const ReferentialYearBundleDto({
    required this.academicYear,
    required this.schoolLevelGroups,
    required this.schoolLevels,
    required this.feeTariffs,
    this.boutiqueArticles,
    this.feeItems,
  });

  factory ReferentialYearBundleDto.fromJson(Map<String, dynamic> j) =>
      ReferentialYearBundleDto(
        academicYear: RefAcademicYearDto.fromJson(
          j['academicYear'] as Map<String, dynamic>,
        ),
        schoolLevelGroups: pullList(
          j['schoolLevelGroups'],
          RefSchoolLevelGroupDto.fromJson,
        ),
        schoolLevels: pullList(j['schoolLevels'], RefSchoolLevelDto.fromJson),
        // Volontairement hors de `pullList`, qui replie `null` sur la liste
        // vide : c'est exactement la distinction à préserver ici.
        feeTariffs: j['feeTariffs'] == null
            ? null
            : pullList(j['feeTariffs'], RefFeeTariffDto.fromJson),
        // `boutiqueCatalog` (Boutique v2) porte le stock, les tailles et les
        // articles retirés ; un serveur d'avant ne sert que `boutiqueArticles`.
        // Les deux absents ou `null` : section non communiquée.
        boutiqueArticles: switch (j['boutiqueCatalog'] ??
            j['boutiqueArticles']) {
          null => null,
          final raw => pullList(raw, RefBoutiqueArticleDto.fromJson),
        },
        feeItems: j['feeItems'] == null
            ? null
            : pullList(j['feeItems'], RefFeeItemDto.fromJson),
      );
}

/// Un article du catalogue boutique, tel qu'il descend dans le bundle.
///
/// `pricingMode` descend **en clair**, et c'est indispensable : c'est la seule
/// chose qui dise à la caisse si elle doit demander un niveau. Le déduire de la
/// forme des prix conclurait « c'est plat » d'un article dont les cases
/// coïncident aujourd'hui — chez La Fontaine, la Lacoste vaut 10 en primaire et
/// 10 en CTEB — puis la vendrait au tarif primaire en humanités, où elle vaut
/// 15.
///
/// Les deux enum restent en `String` ici : la traduction vers le domaine se fait
/// au mapping, où l'inconnu se décide (`ArticleFamily.fromWire`,
/// `PricingMode.fromWire`). Un DTO qui refuserait une valeur inédite ferait
/// échouer tout le bundle sur un seul article servi par un serveur plus récent.
class RefBoutiqueArticleDto {
  final String id;
  final String academicYearId;
  final String code;
  final String label;
  final String? family;
  final String? pricingMode;

  /// Renseigné ssi `PRIX_UNIQUE`.
  final int? unitPriceInCents;

  /// Renseignée ssi `PRIX_PAR_NIVEAU`.
  final List<RefBoutiqueLevelPriceDto> levelPrices;

  final String currency;

  /// Les champs de la Boutique v2, absents de `boutiqueArticles`.
  final String? productId;
  final bool active;
  final bool stockTracked;
  final String? sizeScheme;
  final int? alertThreshold;

  const RefBoutiqueArticleDto({
    required this.id,
    required this.academicYearId,
    required this.code,
    required this.label,
    this.family,
    this.pricingMode,
    this.unitPriceInCents,
    this.levelPrices = const [],
    required this.currency,
    this.productId,
    this.active = true,
    this.stockTracked = false,
    this.sizeScheme,
    this.alertThreshold,
  });

  factory RefBoutiqueArticleDto.fromJson(Map<String, dynamic> j) =>
      RefBoutiqueArticleDto(
        id: j['id'] as String,
        academicYearId: j['academicYearId'] as String,
        code: j['code'] as String,
        label: j['label'] as String,
        family: j['family'] as String?,
        pricingMode: j['pricingMode'] as String?,
        unitPriceInCents: (j['unitPriceInCents'] as num?)?.toInt(),
        levelPrices: pullList(
          j['levelPrices'],
          RefBoutiqueLevelPriceDto.fromJson,
        ),
        currency: (j['currency'] as String?) ?? 'USD',
        productId: j['productId'] as String?,
        active: j['active'] != false,
        stockTracked: j['stockTracked'] == true,
        sizeScheme: j['sizeScheme'] as String?,
        alertThreshold: (j['alertThreshold'] as num?)?.toInt(),
      );
}

/// Une case de la grille : un niveau, un prix en cents.
class RefBoutiqueLevelPriceDto {
  final String schoolLevelId;
  final int priceInCents;

  const RefBoutiqueLevelPriceDto({
    required this.schoolLevelId,
    required this.priceInCents,
  });

  factory RefBoutiqueLevelPriceDto.fromJson(Map<String, dynamic> j) =>
      RefBoutiqueLevelPriceDto(
        schoolLevelId: j['schoolLevelId'] as String,
        priceInCents: (j['priceInCents'] as num).toInt(),
      );
}

/// Année scolaire. `isCurrent` pré-sélectionne l'année active hors-ligne. La
/// clé wire est `current` (contrat `openApi.yaml`) — le champ Dart reste
/// `isCurrent`. `startDate`/`endDate` sont des `date-time` ISO-8601.
class RefAcademicYearDto {
  final String id;
  final String name;
  final String? startDate; // ISO-8601 (date-time)
  final String? endDate; // ISO-8601 (date-time)
  final bool isCurrent;

  const RefAcademicYearDto({
    required this.id,
    required this.name,
    this.startDate,
    this.endDate,
    required this.isCurrent,
  });

  factory RefAcademicYearDto.fromJson(Map<String, dynamic> j) =>
      RefAcademicYearDto(
        id: j['id'] as String,
        name: j['name'] as String,
        startDate: j['startDate'] as String?,
        endDate: j['endDate'] as String?,
        isCurrent: (j['current'] as bool?) ?? false,
      );
}

/// Cycle (`SchoolLevelGroup`). `periodType` = pont vers l'Académique.
class RefSchoolLevelGroupDto {
  final String id;
  final String name;
  final String code;
  final String? periodType;
  final String academicYearId;
  final int displayOrder;

  const RefSchoolLevelGroupDto({
    required this.id,
    required this.name,
    required this.code,
    this.periodType,
    required this.academicYearId,
    required this.displayOrder,
  });

  factory RefSchoolLevelGroupDto.fromJson(Map<String, dynamic> j) =>
      RefSchoolLevelGroupDto(
        id: j['id'] as String,
        name: j['name'] as String,
        code: j['code'] as String,
        periodType: j['periodType'] as String?,
        academicYearId: j['academicYearId'] as String,
        displayOrder: (j['displayOrder'] as num?)?.toInt() ?? 0,
      );
}

/// Niveau (`SchoolLevel`). `splitIntoClassrooms` pilote la répartition (Classe).
class RefSchoolLevelDto {
  final String id;
  final String name;
  final String code;
  final String levelGroupId;
  final int displayOrder;
  final bool splitIntoClassrooms;

  /// Code du niveau dans le catalogue national (`P6`, `CTEB7`…), `null` hors
  /// catalogue : un élément national du calendrier vise ce code (A2).
  final String? catalogLevelCode;

  const RefSchoolLevelDto({
    required this.id,
    required this.name,
    required this.code,
    required this.levelGroupId,
    required this.displayOrder,
    required this.splitIntoClassrooms,
    this.catalogLevelCode,
  });

  factory RefSchoolLevelDto.fromJson(Map<String, dynamic> j) =>
      RefSchoolLevelDto(
        id: j['id'] as String,
        name: j['name'] as String,
        code: j['code'] as String,
        levelGroupId: j['levelGroupId'] as String,
        displayOrder: (j['displayOrder'] as num?)?.toInt() ?? 0,
        splitIntoClassrooms: (j['splitIntoClassrooms'] as bool?) ?? false,
        catalogLevelCode: j['catalogLevelCode'] as String?,
      );
}

/// Ligne de la grille tarifaire. Montant en centimes entiers.
class RefFeeTariffDto {
  final String id;
  final String feeCode;

  /// Ce qui distingue deux lignes de **même nature** sur un niveau : « T1 » et
  /// « T2 » d'un minerval étalé. Le serveur le sert depuis V94 et n'en écrit
  /// jamais de vide — il retombe sur la nature quand l'école ne saisit rien.
  ///
  /// Nullable ici quand même : un serveur d'avant V94 ne le porte pas, et une
  /// section absente doit rester un non-événement, jamais une file bloquée.
  final String? code;

  final String? label;
  final String schoolLevelGroupId;
  final String schoolLevelId;
  final int amountInCents;
  final String currency;
  final String academicYearId;
  final String? dueAt; // ISO-8601

  /// Finances v2 (contrat §1.4) : le frais qui regroupe cette échéance, son
  /// rang (1..n) et le nombre d'échéances vivantes de (frais, niveau).
  /// `null` sur un serveur d'avant le lot B1 : la ligne reste lisible.
  final String? feeItemId;
  final int? installmentRank;
  final int? installmentCount;

  /// Le couple (frais, niveau) est archivé (§1.5) : l'écran barème le cache,
  /// l'encaissement continue de lire les créances qui en sont issues.
  final bool archived;

  const RefFeeTariffDto({
    required this.id,
    required this.feeCode,
    this.code,
    this.label,
    required this.schoolLevelGroupId,
    required this.schoolLevelId,
    required this.amountInCents,
    required this.currency,
    required this.academicYearId,
    this.dueAt,
    this.feeItemId,
    this.installmentRank,
    this.installmentCount,
    this.archived = false,
  });

  factory RefFeeTariffDto.fromJson(Map<String, dynamic> j) => RefFeeTariffDto(
    id: j['id'] as String,
    feeCode: j['feeCode'] as String,
    code: j['code'] as String?,
    label: j['label'] as String?,
    schoolLevelGroupId: j['schoolLevelGroupId'] as String,
    schoolLevelId: j['schoolLevelId'] as String,
    amountInCents: (j['amountInCents'] as num).toInt(),
    currency: j['currency'] as String,
    academicYearId: j['academicYearId'] as String,
    dueAt: j['dueAt'] as String?,
    feeItemId: j['feeItemId'] as String?,
    installmentRank: (j['installmentRank'] as num?)?.toInt(),
    installmentCount: (j['installmentCount'] as num?)?.toInt(),
    archived: j['archived'] == true,
  );
}

/// Un **frais** de l'année (contrat Finances v2 §1.4, bloc `feeItems[]` du
/// bundle) : nom, nature, devise unique. Ses échéances sont les lignes de
/// `feeTariffs[]` qui portent son id.
class RefFeeItemDto {
  final String id;
  final String academicYearId;
  final String name;
  final String feeCode;
  final String currency;
  final int sortOrder;
  final bool archived;

  const RefFeeItemDto({
    required this.id,
    required this.academicYearId,
    required this.name,
    required this.feeCode,
    required this.currency,
    this.sortOrder = 0,
    this.archived = false,
  });

  factory RefFeeItemDto.fromJson(Map<String, dynamic> j) => RefFeeItemDto(
    id: j['id'] as String,
    academicYearId: j['academicYearId'] as String,
    name: j['name'] as String,
    feeCode: j['feeCode'] as String,
    currency: j['currency'] as String,
    sortOrder: (j['sortOrder'] as num?)?.toInt() ?? 0,
    archived: j['archived'] == true,
  );
}

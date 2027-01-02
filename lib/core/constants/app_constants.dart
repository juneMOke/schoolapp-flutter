class AppConstants {
  const AppConstants._();

  static const String appEnvironmentDefineKey = 'APP_ENV';
  static const String apiBaseUrlDefineKey = 'API_BASE_URL';
  static const String showEnvironmentBannerDefineKey =
      'SHOW_ENVIRONMENT_BANNER';
  static const String enableVerboseNetworkLoggingDefineKey =
      'ENABLE_VERBOSE_NETWORK_LOGGING';
  static const String defaultAppEnvironment = 'dev';

  static const String loginEndpoint = '/api/v1/auth/login';
  static const String refreshEndpoint = '/api/v1/auth/refresh';
  static const String switchSchoolEndpoint = '/api/v1/auth/switch-school';
  static const String mySchoolsEndpoint = '/api/v1/my-schools';
  static const String mySchoolsDashboardEndpoint =
      '/api/v1/my-schools/dashboard';
  static const String generateOtpEndpoint = '/api/v1/auth/otp/generate';
  static const String validateOtpEndpoint = '/api/v1/auth/otp/validate';
  static const String resetPasswordEndpoint = '/api/v1/auth/reset-password';

  static const String enrollmentEndpoint = '/api/v1/enrollments';

  static const String studentPersonalInfoEndpoint =
      '/api/v1/students/{studentId}/personal-info';

  static const String studentAddressEndpoint =
      '/api/v1/students/{studentId}/address';

  static const String studentAcademicInfoEndpoint =
      '/api/v1/students/{studentId}/academic-info';

  static const String parentUpdateEndpoint = '/api/v1/parents/{parentId}';
  static const String parentCreateEndpoint = '/api/v1/parents';
  static const String parentUnlinkEndpoint =
      '/api/v1/parents/students/{studentId}/{parentId}';

  /// Désignation du tuteur à appeler en urgence pour UN élève.
  ///
  /// Route distincte de [parentUpdateEndpoint] parce qu'elle porte un
  /// `studentId`, que l'autre n'a pas : un tuteur est partagé par une fratrie
  /// (rapproché par téléphone côté serveur), et `PUT /parents/{id}` applique
  /// donc ce qu'il reçoit à TOUS les enfants de ce tuteur.
  static const String parentEmergencyContactEndpoint =
      '/api/v1/parents/students/{studentId}/emergency-contact';

  static const String enrollmentAcademicInfoEndpoint =
      '/api/v1/enrollments/{enrollmentId}/previous-school-info';

  static const String enrollmentDetailEndpoint =
      '/api/v1/enrollments/{enrollmentId}/detail';
  static const String enrollmentSearchByStudentInfoEndpoint =
      '/api/v1/enrollments/search/by-names';
  static const String enrollmentSearchByStudentInfoWithDateOfBirthEndpoint =
      '/api/v1/enrollments/search/by-names-and-dob';

  static const String enrollmentSearchByDateOfBirthEndpoint =
      '/api/v1/enrollments/search/by-date-of-birth';

  static const String enrollmentPreviewByStudentEndpoint =
      '/api/v1/enrollments/students/{studentId}/preview';

  /// Liste nominative du tableau de bord et ses exports (Inscriptions v1).
  static const String enrollmentDirectoryEndpoint =
      '/api/v1/enrollment-stats/students';
  static const String enrollmentDirectoryXlsxEndpoint =
      '/api/v1/enrollment-stats/students.xlsx';
  static const String enrollmentDirectoryPdfEndpoint =
      '/api/v1/enrollment-stats/students.pdf';

  /// Tableau de bord v2 des inscriptions (contrat INSCRIPTIONS_TDB_V2) :
  /// vue d'ensemble de l'année, rythme d'une période, réinscription par
  /// classe, et le tableau « Effectif par classe » imprimé.
  static const String enrollmentOverviewEndpoint =
      '/api/v1/enrollment-stats/overview';
  static const String enrollmentRhythmEndpoint =
      '/api/v1/enrollment-stats/rhythm';
  static const String enrollmentReenrollmentEndpoint =
      '/api/v1/enrollment-stats/reenrollment';
  static const String enrollmentClassesPdfEndpoint =
      '/api/v1/enrollment-stats/classes.pdf';
  static const String enrollmentClassesXlsxEndpoint =
      '/api/v1/enrollment-stats/classes.xlsx';

  /// Première inscription v2 (contrat `INSCRIPTION_PREMIERE_V2_CONTRAT_BACK`,
  /// §3-§4) : la liste entière sur les critères de l'écran, l'Excel de la
  /// sélection (avenant 2, un POST), et les fiches en série (un seul PDF).
  static const String firstEnrollmentXlsxEndpoint =
      '/api/v1/enrollments/first-enrollment.xlsx';
  static const String firstEnrollmentPdfEndpoint =
      '/api/v1/enrollments/first-enrollment.pdf';
  static const String firstEnrollmentSelectionXlsxEndpoint =
      '/api/v1/enrollments/first-enrollment/selection.xlsx';
  static const String enrollmentSheetsEndpoint = '/api/v1/enrollments/sheets';

  /// Assistant d'inscription v2, R5 : les élèves désactivés qui reviennent
  /// (même nom + post-nom, et prénom s'il est saisi), au plus 10.
  static const String returningCandidatesEndpoint =
      '/api/v1/students/returning-candidates';

  /// Plafonds du contrat : au-delà, le bouton est grisé, rien n'est découpé.
  static const int firstEnrollmentSelectionExportMax = 500;
  static const int enrollmentSheetsMax = 100;

  /// Date du passage en « Non réinscrit » d'une année (R25, Q4).
  static String academicYearReenrollmentDeadlineEndpoint(String yearId) =>
      '/api/v1/academic-years/$yearId/reenrollment-deadline';

  /// Élèves de l'an dernier en attente de réinscription (R31).
  static const String enrollmentReenrollmentPendingEndpoint =
      '/api/v1/enrollment-stats/reenrollment/pending';
  static const String enrollmentReenrollmentPendingXlsxEndpoint =
      '/api/v1/enrollment-stats/reenrollment/pending.xlsx';

  /// Délai de réception du registre PDF.
  ///
  /// Le délai de guichet du client ne suffit pas : composer une année prend
  /// plusieurs secondes, et une expiration côté client laisserait le serveur
  /// finir pour rien.
  static const Duration enrollmentEntriesReportTimeout = Duration(seconds: 60);

  /// L'attente retenue quand un 429 du registre n'annonce pas la sienne —
  /// celle que le serveur pose en `Retry-After`.
  ///
  /// Dictée par le protocole, pas par la motion : c'est pourquoi elle vit ici
  /// et non avec les jetons d'animation (le contrôle `check_motion_tokens.sh`
  /// interdit les `Duration()` sous `features/*/presentation`), qui
  /// l'exposeraient à être réglée pour la fluidité et à diverger du serveur.
  static const Duration enrollmentEntriesReportRetryFallback = Duration(
    seconds: 60,
  );

  static const String classroomsEndpoint = '/api/v1/classrooms';
  static const String classroomMembersEndpoint =
      '/api/v1/classrooms/{classroomId}/members';

  /// **POST** = les listes d'élèves de plusieurs classes, composées par le
  /// serveur (Classes v2).
  static const String classListsPdfEndpoint = '/api/v1/classrooms/lists.pdf';
  static const String classListsXlsxEndpoint = '/api/v1/classrooms/lists.xlsx';

  /// **PUT** `{teacherId}` = le titulaire d'une classe ; `null` le retire.
  static String homeroomTeacherEndpoint(String classroomId) =>
      '/api/v1/classrooms/$classroomId/homeroom-teacher';
  static const String classroomDistributionOverviewEndpoint =
      '/api/v1/classrooms/distribution-overview';
  static const String classroomStatsEndpoint = '/api/v1/classroom-stats';
  static const String classroomsDistributeEndpoint =
      '/api/v1/classrooms/distribute';

  static const String academicYearBySchoolEndpoint =
      '/api/v1/academic-years/current';

  static const String bootstrapEndpoint = '/api/v1/bootstrap';
  static const String bootstrapCurrentYearEndpoint =
      '/api/v1/bootstrap/current-year';
  static const String bootstrapPreviousYearEndpoint =
      '/api/v1/bootstrap/previous-year';
  static const String feeTariffsEndpoint = '/api/v1/finance/tariffs';

  // ─── Finances v2 · frais et échéances (contrat §1.3) ─────────────────────
  /// Frais de l'année : écriture EN LIGNE seulement (U3), sous
  /// `finance.grid.write`. La lecture de l'écran est locale (référentiel).
  static const String feeItemsEndpoint = '/api/v1/finance/fee-items';
  static const String feeItemEndpoint = '/api/v1/finance/fee-items/{id}';

  /// Pièce BC « Barème de la classe » (`?academicYearId=&schoolLevelId=`).
  static const String feeItemsClassSheetEndpoint =
      '/api/v1/finance/fee-items/print';

  /// Pièce BG « Grille tarifaire » de l'école (`?academicYearId=`).
  static const String feeItemsGridPdfEndpoint =
      '/api/v1/finance/fee-items/grid.pdf';

  // ─── Configuration — mise en service de l'école ──────────────────────────
  /// Catalogue du système éducatif. Référentiel figé, identique pour toutes les
  /// écoles : sans paramètre, et gardé par une simple lecture.
  static const String provisioningCatalogEndpoint =
      '/api/v1/provisioning/catalog';

  /// Simulation **et** activation : même route, même corps, même calcul. Seul
  /// `?dryRun=true` décide si le résultat est écrit.
  static const String provisioningApplyEndpoint = '/api/v1/provisioning/apply';

  /// Catalogue des types de frais. Servi par le serveur, jamais figé côté
  /// client : un code ajouté doit apparaître sans release de l'application.
  static const String feeCodesEndpoint = '/api/v1/finance/fee-codes';

  /// Identité de l'établissement. L'identifiant du chemin est confronté à celui
  /// du jeton : un écart rend **403**, pas 404 — toujours passer le `schoolId`
  /// de la session en cours.
  static const String schoolsEndpoint = '/api/v1/schools';
  static const String schoolByIdEndpoint = '/api/v1/schools/{schoolId}';

  /// La règle « en ordre » présélectionnée par l'école (Recouvrement v3,
  /// § 1.5), sous `school.write`, sur sa propre école ; le PUT se rejoue.
  static const String schoolRecoverySettingsEndpoint =
      '/api/v1/schools/{schoolId}/recovery-settings';
  static const String initializeStudentChargesEndpoint =
      '/api/v1/finance/student-charges/{studentId}/initialize-charges';
  static const String listStudentChargesByStudentAndAcademicYearEndpoint =
      '/api/v1/finance/student-charges/student/{studentId}/academic-year/{academicYearId}';
  static const String listPaymentsByStudentAndAcademicYearEndpoint =
      '/api/v1/finance/payments/student/{studentId}/academic-year/{academicYearId}';
  static const String createPaymentEndpoint = '/api/v1/finance/payments';

  /// Série des taux de guichet de l'école — `GET`, historique complet, le plus
  /// récent d'abord. Le `schoolId` vient du jeton, jamais du corps.
  ///
  /// L'écran de **direction**, pas le guichet : le poste hors ligne reçoit son
  /// taux par le flux de synchro ci-dessous.
  static const String exchangeRatesEndpoint = '/api/v1/finance/exchange-rates';

  /// Le taux de guichet du poste hors ligne — **bundle conditionnel**, pas un
  /// keyset : rien à paginer, rien à reprendre, le client remplace en bloc.
  ///
  /// Réponse **enveloppée** (`{points, serverTime}`), et `304` quand l'`ETag`
  /// renvoyé en `If-None-Match` concorde. Jamais 404 sur une école sans taux :
  /// une liste vide est une réponse complète — « cette école ne publie aucun
  /// taux » — et le guichet doit alors refuser la devise étrangère plutôt que
  /// d'en fabriquer une.
  static const String exchangeRatesSyncEndpoint = '/api/v1/sync/exchange-rates';
  static const String listPaymentAllocationsByPaymentIdEndpoint =
      '/api/v1/finance/payments/{paymentId}/allocations';
  static const String listPaymentAllocationsByChargeIdEndpoint =
      '/api/v1/finance/student-charges/{chargeId}/allocations';
  static const String updateStudentChargeExpectedAmountEndpoint =
      '/api/v1/finance/student-charges/{studentChargeId}';
  // ── Pilotage financier : deux routes, deux natures ────────────────────────
  //
  // `/api/v1/finance-stats` a porté les deux et n'existe plus côté serveur : il
  // mêlait un ÉTAT — où en est l'école de l'argent qu'elle doit encaisser cette
  // année — et un FLUX — combien est entré dans le tiroir. Le sélecteur
  // `period=week` demandait alors un attendu à la semaine ; les échéances
  // tombant en fin de mois, il valait zéro, et l'écran annonçait « 0 attendu »
  // un jour de guichet chargé.
  //
  // La permission ne les distingue pas : `finance.stats.read` ouvre les deux.

  /// L'état : attendu, encaissé, reste dû et taux de l'année scolaire courante,
  /// par devise et par poste de frais. **Aucun paramètre de requête** — l'école
  /// vient du jeton, l'année est la courante. Un `period` envoyé par habitude
  /// est ignoré, la réponse dira toujours `"year"`.
  static const String financeRecoveryStatsEndpoint =
      '/api/v1/finance-stats/recovery';

  /// Recouvrement v2 ▸ Tableau de bord : les chiffres (blocs B à F), calculés
  /// par le serveur sur la question posée, sous `finance.stats.read`.
  static const String recoveryDashboardEndpoint =
      '/api/v1/finance-stats/recovery/dashboard';

  /// La liste nominative du tableau de bord (bloc E, fiche de classe O2).
  /// ⚠️ **Deux permissions** : `finance.stats.read` **et**
  /// `finance.charge.read` — des noms d'élèves et leurs créances.
  static const String recoveryStudentsEndpoint =
      '/api/v1/finance-stats/recovery/students';

  /// Export PDF de la liste (pièce `ER`, numérotée à CHAQUE appel, scellée,
  /// non archivée) et export Excel (non numéroté). Mêmes droits que la liste.
  static const String recoveryStudentsPdfEndpoint =
      '/api/v1/finance-stats/recovery/students.pdf';
  static const String recoveryStudentsXlsxEndpoint =
      '/api/v1/finance-stats/recovery/students.xlsx';

  /// **GET** = la courbe du taux (Recouvrement v3, § 4.3), pas choisi par le
  /// serveur.
  static const String recoveryEvolutionEndpoint =
      '/api/v1/finance-stats/recovery/evolution';

  /// `Accept` de l'export Excel : le classeur, ou le JSON d'un refus.
  static const String xlsxAcceptHeader =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet, '
      'application/json';

  /// Simulation de renvoi (R12) : classe « ingérable » sous ce pourcentage de
  /// l'effectif conservé — défaut 60, de 30 à 90 par pas de 5 ; « fragile »
  /// jusqu'à 15 points au-dessus.
  static const int recoveryUnmanageableDefault = 60;
  static const int recoveryUnmanageableMin = 30;
  static const int recoveryUnmanageableMax = 90;
  static const int recoveryUnmanageableStep = 5;
  static const int recoveryFragileBand = 15;

  /// Encre du taux de recouvrement d'un frais (bloc C, `FinBarRows`) : vert
  /// dès ce taux…
  static const int recoveryRateHealthyFromPercent = 80;

  /// … ambre dès celui-ci, rouge en deçà.
  static const int recoveryRateWatchFromPercent = 45;

  /// Pause après la dernière frappe du montant « a payé au moins » avant de
  /// relire le tableau de bord (I8 : le compteur suit sans un calcul serveur
  /// par chiffre).
  static const Duration recoveryAmountDebounce = Duration(milliseconds: 400);

  /// Recherche de la liste nominative du tableau de bord des inscriptions.
  static const Duration enrollmentDirectorySearchDebounce = Duration(
    milliseconds: 400,
  );

  /// Taille d'une page de la liste nominative (R9).
  static const int recoveryStudentsPageSize = 10;

  // ── Frais scolaires ▸ Tableau de bord — ce qui a été PERÇU ────────────────
  //
  // Frais seuls (jamais la boutique), en devise REÇUE, sans aucune conversion,
  // paiements non annulés, toutes années scolaires confondues : un arriéré N-1
  // payé aujourd'hui compte aujourd'hui. `/finance-stats/till` reste la lecture
  // du tiroir (Trésorerie, résumé quotidien) et peut donc différer d'un jour.
  // Contrat : `eteelo-backend/FRAIS_SCOLAIRES_TABLEAU_CONTRAT_BACK.md`.

  /// Tuiles, tendance, série et « par rubrique », sous `finance.stats.read`.
  /// Les filtres de la liste ne s'y appliquent pas.
  static const String feesDashboardEndpoint =
      '/api/v1/finance-stats/fees/dashboard';

  /// La liste des lignes d'encaissement, filtrée. ⚠️ **Deux permissions** :
  /// `finance.stats.read` et `finance.payment.read` — elle porte des noms.
  static const String feesPaymentsEndpoint =
      '/api/v1/finance-stats/fees/payments';

  /// Pièce RP numérotée, non archivée, sur les mêmes filtres que la liste ;
  /// 429 pendant un rendu, 400 `REPORT_LINE_CAP` au-delà de 5 000 lignes.
  static const String feesPaymentsPdfEndpoint =
      '/api/v1/finance-stats/fees/payments.pdf';

  /// Classeur, un onglet par devise, sans plafond de lignes.
  static const String feesPaymentsXlsxEndpoint =
      '/api/v1/finance-stats/fees/payments.xlsx';

  /// Taille de page de la liste : ce que la maquette pagine (« 1–8 sur 34 »).
  /// Le serveur borne de 1 à 100 et refuse au-delà, sans écrêter.
  static const int feesPaymentsPageSize = 8;

  /// L'attente annoncée quand un 429 de l'export n'a pas de `Retry-After` :
  /// celle que le serveur pose lui-même. Dictée par le protocole, pas par la
  /// motion — d'où sa place ici, hors des jetons d'animation.
  static const Duration feesExportRetryFallback = Duration(seconds: 60);

  /// Pause après la dernière frappe de la recherche avant de relire la liste.
  static const Duration feesPaymentsSearchDebounce = Duration(
    milliseconds: 400,
  );

  // ── Continuité des tickets RC — l'attente du numéro définitif ──────────────

  /// Intervalle de relecture du reçu après un encaissement ou une annulation :
  /// un ticket ne sort qu'avec le numéro définitif, que l'accusé du serveur
  /// apporte en quelques secondes quand le poste est en ligne. Pas une
  /// animation : un rythme d'interrogation de la base locale.
  static const Duration receiptNumberPollInterval = Duration(seconds: 2);

  /// Au-delà, on renonce : le ticket attendra dans « Tickets à imprimer ».
  static const Duration receiptNumberWaitLimit = Duration(seconds: 30);

  // ── Recouvrement — la liste de relance ────────────────────────────────────

  /// `POST` de la **liste de relance** : la tablette envoie les lignes, le
  /// serveur imprime. Sous `finance.charge.read` **seule** — c'est la
  /// permission des créances qu'elle sert, et celle du secrétariat qui relance.
  ///
  /// ⚠️ **Pièce numérotée et scellée, mais NON archivée** — comme le rapport de
  /// caisse et le registre d'inscriptions. Rien à mettre en cache, aucun
  /// « re-téléchargement » à offrir : redemander la même liste en produit une
  /// nouvelle sous un nouveau numéro.
  ///
  /// ⚠️ **Plafonnée à 5 000 lignes**, refusée en `400` `REPORT_LINE_CAP`
  /// au-delà plutôt que tronquée. Le compte est connu AVANT l'envoi : la garde
  /// est locale, et ce refus-ci est un dernier recours.
  ///
  /// ⚠️ **C'est la RÉPONSE qui coûte, pas la requête.** Au plafond le PDF pèse
  /// 2 050 Ko contre 257 Ko pour le corps compressé — huit fois plus — et il
  /// n'y a pas de remède symétrique : un PDF est déjà compressé, aucune
  /// négociation de contenu ne l'entamera. Un tirage de 5 000 lignes met
  /// 5 min 28 à descendre sur une liaison à 50 kbit/s, et aucun réglage ne
  /// rendra cela praticable. L'écran n'en propose pas : le clic porte sur une
  /// ligne de **groupe**, donc un niveau — 228 Ko et 3 s de rendu à 500 élèves,
  /// qui est l'usage réel.
  ///
  /// ⚠️ **Un rendu à la fois côté serveur**, et le permis est **partagé** avec
  /// le rapport de caisse et le registre d'inscriptions : un `429` peut donc
  /// venir d'un document lancé par quelqu'un d'autre. Le message doit le dire.
  static const String recouvrementRelanceListEndpoint =
      '/api/v1/finance/relance-list';

  /// Plafond de lignes, tel que le serveur le pose. Vérifié **localement** avant
  /// l'envoi : on connaît le compte sans faire le voyage, et téléverser un
  /// mégaoctet pour se faire refuser serait absurde.
  static const int recouvrementRelanceListLineCap = 5000;

  /// Délai de réception de la liste de relance — **mesuré, pas recopié**.
  ///
  /// Le back a chronométré la chaîne réelle le 2026-09-10 : le serveur rend
  /// **entièrement en mémoire avant d'émettre**, donc il y a un silence de
  /// 1,1 s (100 lignes) à 7,1 s (plafond) avant le premier octet. Trente
  /// secondes, c'est deux fois le pire mesuré plus la marge d'un serveur
  /// chargé — ces 7,1 s viennent d'une machine de développement, pas du
  /// matériel de staging.
  ///
  /// ⚠️ **`receiveTimeout` joue DEUX rôles dans Dio, et un seul est contraint
  /// ici.** Sur `request.close()`, c'est un **budget total** : l'attente avant
  /// les en-têtes, donc ce silence de rendu. Sur le flux du corps, c'est un
  /// **intervalle entre chunks**, réarmé à chaque paquet
  /// (`handleResponseStream`). Le PDF du plafond pèse 2 050 Ko et met 5 min 28
  /// à descendre sur une liaison à 50 kbit/s — il ne coupe pas pour autant,
  /// tant que les paquets arrivent. C'est le rendu qu'on borne, pas le
  /// transfert.
  static const Duration recouvrementRelanceListTimeout = Duration(seconds: 30);

  /// Fiches d'inscription en série : ~0,4 s par fiche neuve au serveur, soit
  /// ~40 s pour 100 (mesure du 15/12) ; marge comprise.
  static const Duration enrollmentSheetsTimeout = Duration(seconds: 90);

  /// Le PDF de classe des bulletins : le serveur compose jusqu'à ~30 s
  /// (contrat Bulletins v1 §3.2) avant de passer en tâche de fond.
  static const Duration bulletinsClassePdfTimeout = Duration(seconds: 90);

  /// Délai d'**envoi** de la liste de relance.
  ///
  /// ⚠️ **Celui-ci est bien un budget TOTAL** : l'adaptateur l'applique à
  /// `request.addStream`, qui ne se complète qu'une fois tout le corps écrit.
  /// Il se dérive donc du lien, pas du serveur.
  ///
  /// Le corps gzippé pèse 26 Ko pour un niveau de 500 élèves — 8 s sur une
  /// liaison à 50 kbit/s — et 257 Ko au plafond, soit 41 s sur la même liaison.
  /// Soixante secondes couvrent les deux avec de la marge, et détectent un fil
  /// mort en une minute. Descendre à trente couperait un envoi **sain** au
  /// plafond depuis un guichet étroit.
  static const Duration recouvrementRelanceListSendTimeout = Duration(
    seconds: 60,
  );

  // ── Éditique (documents PDF scellés) ──────────────────────────────────────
  // Toutes ces routes répondent `application/pdf` en corps binaire, sans body
  // de requête, et posent un `Content-Disposition: attachment; filename="<n°>.pdf"`
  // (non contractualisé dans le swagger — il est lu en best-effort, cf.
  // `ContentDispositionParser`).
  //
  // ⚠️ Deux régimes très différents côté serveur, portés par
  // `EditiqueDocumentType.isReplayable` :
  //  - AI / NP / RC sont **archivés et idempotents** : réémettre re-sert les
  //    mêmes octets sous le même numéro — **tant que la pièce est en vigueur**.
  //    Depuis le lot back B5, une pièce ANNULÉE ne satisfait plus cette
  //    promesse : le serveur la traite comme absente et en scelle une
  //    remplaçante, sous un autre identifiant. Depuis le back v0.17.0, une AI,
  //    une NP ou une FI remplaçante reprend le NUMÉRO de celle qu'elle remplace,
  //    en édition suivante (`X-Document-Edition`), dans toutes les écoles ; un
  //    reçu ne le fait que dans une école passée à la numérotation par édition
  //    (sinon un nouveau numéro est consommé), et `payment.receiptId` est
  //    repointé sur le remplaçant. Une pièce se désigne donc par son
  //    identifiant, jamais par son seul numéro. Pour ressortir une pièce annulée
  //    il faut la RESTITUTION (`GET .../editique/documents/{id}`), qui ne filtre
  //    pas l'annulation et n'écrit rien — jamais une réémission ;
  //  - RL / QT ne sont **jamais archivés** et consomment un numéro de séquence
  //    à CHAQUE appel. Un rejeu après échec crée une seconde pièce numérotée.
  static const String emitEnrollmentAttestationEndpoint =
      '/api/v1/enrollments/{enrollmentId}/attestation';

  /// Fiche d'inscription scellée (`FI`) : une seule en vigueur par (élève,
  /// année). Contenu inchangé ⇒ le serveur ressert la même pièce ; changé ⇒ il
  /// annule l'ancienne et en scelle une nouvelle (« Annule et remplace »), sous
  /// le même numéro en édition suivante depuis le back v0.17.0.
  static const String emitEnrollmentSheetEndpoint =
      '/api/v1/enrollments/{enrollmentId}/sheet';
  static const String emitNotePerceptionEndpoint =
      '/api/v1/finance/students/{studentId}/note-perception';
  static const String emitPaymentReceiptEndpoint =
      '/api/v1/finance/payments/{paymentId}/receipt';
  static const String emitAccountStatementEndpoint =
      '/api/v1/finance/students/{studentId}/releve';
  static const String emitFinancialClearanceEndpoint =
      '/api/v1/finance/students/{studentId}/quitus';

  /// Re-téléchargement d'une pièce **archivée**, par son identifiant d'archive.
  ///
  /// Ressert les octets gelés à l'identique (RG-012-3 : un reçu retéléchargé six
  /// mois plus tard est identique au bit près). C'est un `GET` : il ne produit
  /// rien, ne consomme aucun numéro de séquence, et se rejoue librement — à
  /// l'inverse des cinq routes d'émission ci-dessus.
  ///
  /// N'existe que pour les pièces que le serveur conserve : un relevé ou un
  /// quitus n'a pas d'identifiant à désigner.
  static const String downloadEditiqueDocumentEndpoint =
      '/api/v1/editique/documents/{documentId}';

  /// Réémission d'une pièce corrigée (AI, NP, FI) : le serveur annule la pièce
  /// et la remplace **sous le même numéro**, en édition suivante, composée
  /// depuis l'état du jour (niveau, classe, créances). Motif obligatoire,
  /// garde `editique.cancel`. Rejouable : sur une pièce déjà annulée, il rend
  /// la remplaçante en vigueur au lieu d'en sceller une autre.
  static const String reissueEditiqueDocumentEndpoint =
      '/api/v1/editique/documents/{documentId}/reissue';

  /// Delta de synchronisation des pièces scellées — **métadonnées seules**.
  ///
  /// Apprend à la tablette ce qui existe ailleurs (une pièce émise depuis un
  /// autre poste, ou scellée par la clôture d'une période) ; les octets restent
  /// tirés un par un par [downloadEditiqueDocumentEndpoint]. Cadré par école,
  /// pas par année : l'année est nullable sur ces pièces, la demander laisserait
  /// ces lignes hors de portée.
  static const String syncEditiqueDocumentsEndpoint =
      '/api/v1/sync/editique-documents';

  /// Type MIME attendu en réponse des routes d'éditique. Sert de **garde de
  /// contenu** : un corps qui n'est pas un PDF ne doit jamais être présenté
  /// comme un document.
  static const String pdfContentType = 'application/pdf';

  /// En-tête `Accept` des routes d'éditique — volontairement **plus large** que
  /// [pdfContentType].
  ///
  /// Le succès est un PDF, mais le corps d'erreur du serveur est en JSON
  /// (schéma `ApiError`). Avec `application/pdf` seul, Spring ne trouve plus de
  /// converter capable d'écrire `ApiError` dans un type acceptable et lève
  /// `HttpMediaTypeNotAcceptableException` : le 404 « Aucune charge pour
  /// l'élève » ressort en 500 au corps vide, et tout le décodage d'erreur du
  /// module devient inopérant. Le chemin nominal n'est pas affecté — les
  /// contrôleurs posent explicitement `contentType(APPLICATION_PDF)`, ce qui
  /// court-circuite la négociation de contenu.
  static const String pdfAcceptHeader = '$pdfContentType, application/json';

  static const String bootstrapPayloadKey = 'bootstrap_payload';
  static const String bootstrapSchemaVersionKey =
      'bootstrap_local_schema_version';
  static const String bootstrapSchemaVersion = '1';

  static const String accessTokenKey = 'access_token';
  static const String tokenTypeKey = 'token_type';
  static const String expiresInKey = 'expires_in';
  // ADR-010 — secrets de session offline (jamais en base : survivent au wipe).
  static const String refreshTokenKey = 'refresh_token';
  // Consigne du refresh token (V1.1) : au logout ORDINAIRE, le refresh token
  // n'est pas détruit mais consigné avec l'uid de son propriétaire ; il n'est
  // ressorti QUE par un login offline du même compte (preuve par mot de passe,
  // vérificateur Argon2id) → resynchronisation silencieuse au retour réseau.
  // Slot unique (dernier consigné gagne) ; brûlé sur révocation du compte.
  static const String parkedRefreshTokenKey = 'parked_refresh_token';
  static const String parkedRefreshUidKey = 'parked_refresh_uid';
  static const String accessExpiresAtKey = 'access_expires_at';
  static const String refreshExpiresAtKey = 'refresh_expires_at';
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';
  static const String userFirstNameKey = 'user_first_name';
  static const String userLastNameKey = 'user_last_name';
  static const String userRoleKey = 'user_role';
  static const String userSchoolIdKey = 'user_school_id';
  static const String userCreatedAtKey = 'user_created_at';
  // ADR-014 §4 — permissions effectives de la session ACTIVE, en JSON. Copie de
  // travail : elle est effacée au logout comme le reste de la session. La copie
  // durable par compte vit dans `auth_local_user.permissions` (elle, survit au
  // logout pour servir le login offline).
  static const String userPermissionsKey = 'user_permissions';

  static const String bootstrapPreviousYearPayloadKey =
      'bootstrap_previous_year_payload';

  // ─── Support / Contact ───────────────────────────────────────────────────────
  /// Adresse de contact de l'administration (actions « Contacter l'administrateur »
  /// des etats d'erreur 403). Centralisee ici pour eviter la duplication.
  static const String supportEmail = 'support@school.local';

  // ─── Attendance ────────────────────────────────────────────────────────────
  static const String attendanceByClassroomEndpoint =
      '/api/v1/attendances/classes/{classroomId}';
  static const String attendanceOverviewEndpoint =
      '/api/v1/attendance-stats/overview';
  static const String disciplinaryCasesEndpoint = '/api/v1/disciplinary-cases';
  static const String disciplinaryCaseByIdEndpoint =
      '/api/v1/disciplinary-cases/{caseId}';

  // ─── Academics ───────────────────────────────────────────────────────────
  /// Cours de l'enseignant connecté, regroupés par classe (résolu via le JWT).
  static const String myCoursesEndpoint = '/api/v1/academics/cours/mes-cours';

  /// Détail de notation d'un cours par période (semestre/trimestre) puis
  /// sous-période. `{coursId}` est résolu via `@Path`.
  static const String coursNotationDetailEndpoint =
      '/api/v1/academics/cours/{coursId}/notation';

  /// Création d'une évaluation (interro/devoir/examen) sous un cours.
  /// `{coursId}` est résolu via `@Path` ; l'école vient du JWT (multi-tenant).
  static const String createEvaluationEndpoint =
      '/api/v1/academics/cours/{coursId}/evaluations';

  /// Grille de saisie : chaque élève de la classe du cours + sa note pour
  /// l'évaluation `{evaluationId}` (résolu via `@Path`).
  static const String notesElevesEndpoint =
      '/api/v1/academics/evaluations/{evaluationId}/notes/eleves';

  /// Saisie/rattrapage (upsert idempotent) de la note d'un élève pour
  /// l'évaluation `{evaluationId}` (résolu via `@Path`).
  static const String saisirNoteEndpoint =
      '/api/v1/academics/evaluations/{evaluationId}/notes';

  // ─── Résultats : grandes périodes d'une classe ─────────────────────────────
  /// Grandes périodes (trimestres/semestres) **d'une classe**, chaque entrée
  /// portant le `periodeScolaireId` exigé par la vue classe / focus, la période
  /// `courant` marquée, et un `libelle` déjà synthétisé côté serveur.
  ///
  /// Scopé **classe** (`classroomId` requis) : le backend résout l'année × cycle
  /// depuis la classe. Trié par `ordre` asc. Auth JWT (`@Extras() requiredAuth`).
  static const String resultatsPeriodesEndpoint =
      '/api/v1/academics/resultats/periodes';

  /// Le palmarès d'une classe (`classroomId`, `portee` ANNEE | PERIODE |
  /// SOUS_PERIODE, `id` hors année), calculé par le serveur, en ligne
  /// seulement. `academics.result.read`.
  static const String palmaresEndpoint = '/api/v1/academics/palmares';

  /// La grille d'une classe en PDF (pièce `GN` depuis le palmarès v1,
  /// numérotée à CHAQUE appel, non archivée) ; `affichage` NOTES |
  /// POURCENTAGES | LES_DEUX.
  static const String palmaresPdfEndpoint = '/api/v1/academics/palmares.pdf';

  /// La proclamation au périmètre (`academicYearId`, `scope`, `scopeId`,
  /// `cibleKey`) : un bloc par classe. `academics.result.read`.
  static const String palmaresProclamationEndpoint =
      '/api/v1/academics/palmares/proclamation';

  /// Pièce `PA` (une feuille par classe), numérotée à CHAQUE appel.
  static const String palmaresProclamationPdfEndpoint =
      '/api/v1/academics/palmares/proclamation.pdf';

  /// Un onglet par classe, non numéroté.
  static const String palmaresProclamationXlsxEndpoint =
      '/api/v1/academics/palmares/proclamation.xlsx';

  /// Lauréats et classement par branche ; périmètres classe et niveau
  /// seulement (`422 SCOPE_NOT_OFFERED` ailleurs).
  static const String palmaresBranchesEndpoint =
      '/api/v1/academics/palmares/branches';

  /// Les meilleurs élèves du périmètre, cibles provisoires comprises.
  /// Les prix par branche (pièce `PA`), classe ou niveau, sous
  /// `academics.stats.read`, numérotée à CHAQUE appel.
  static const String palmaresBranchesPdfEndpoint =
      '/api/v1/academics/palmares/branches.pdf';

  /// `academics.stats.read`.
  static const String palmaresLeadersEndpoint =
      '/api/v1/academics/palmares/meilleurs';

  /// Pièce `PE` étendue au périmètre, numérotée à CHAQUE appel.
  static const String palmaresLeadersPdfEndpoint =
      '/api/v1/academics/palmares/meilleurs.pdf';

  /// La fiche centralisatrice d'un cours (pièce `FC`) ; `vierge=true` : les
  /// noms seuls, à remettre à l'enseignant, horodatée sans numéro.
  static const String ficheCentralisatriceCoursEndpoint =
      '/api/v1/academics/cours/{coursId}/fiche-centralisatrice.pdf';

  /// Le recueil des fiches de tous les cours d'une classe, une page par cours.
  static const String fichesCentralisatricesClasseEndpoint =
      '/api/v1/academics/classes/{classroomId}/fiches-centralisatrices.pdf';

  /// La fiche centralisatrice d'une étape (pièce `FC`) : élèves × cours, total
  /// et %. Exactement un paramètre : `sousPeriodeId`, ou `periodeScolaireId`
  /// pour l'examen de cette période.
  static const String ficheEtapeEndpoint =
      '/api/v1/academics/classes/{classroomId}/fiche-etape.pdf';

  /// Les bulletins d'une classe (`classroomId`, puis `sousPeriodeId` ou
  /// `periodeScolaireId`) : un par élève, scellé si `editiqueDocumentId` est
  /// posé. `academics.result.read`.
  static const String bulletinsEndpoint = '/api/v1/academics/bulletins';

  /// Clôture d'une étape ou d'une période (sans corps) : un bulletin scellé
  /// et numéroté par élève actif. `academics.grade.seal` + `editique.write`.
  static const String bulletinsClotureEndpoint =
      '/api/v1/academics/bulletins/cloturer';

  /// La pièce scellée d'un bulletin, octet pour octet.
  static const String bulletinPdfEndpoint =
      '/api/v1/academics/bulletins/{id}/pdf';

  /// Les cours d'un bulletin scellé, chiffres figés (l'aperçu).
  static const String bulletinCoursEndpoint =
      '/api/v1/academics/bulletins/{id}/cours';

  /// Toutes les pièces d'une étape ou d'une période, assemblées (pas de
  /// nouveau numéro).
  static const String bulletinsClassePdfEndpoint =
      '/api/v1/academics/bulletins/classe.pdf';

  /// Une clôture lancée (`POST …/cloturer` rend 202 et l'id de la tâche) :
  /// l'écran suit sa progression ici.
  static const String bulletinsClotureTaskEndpoint =
      '/api/v1/academics/bulletins/clotures/{id}';

  /// « Avant de sceller » : ce qui manque sur la cible, cours et élèves.
  static const String bulletinsPreparationEndpoint =
      '/api/v1/academics/bulletins/preparation';

  /// Marquer des bulletins comme remis (≤ 100), puis annuler le jour même.
  static const String bulletinsRemisesEndpoint =
      '/api/v1/academics/bulletins/remises';
  static const String bulletinsRemisesAnnulationsEndpoint =
      '/api/v1/academics/bulletins/remises/annulations';

  /// Les pièces d'un bulletin (rectificatifs), et les octets de chacune.
  static const String bulletinEditionsEndpoint =
      '/api/v1/academics/bulletins/{id}/editions';
  static const String bulletinEditionPdfEndpoint =
      '/api/v1/academics/bulletins/{id}/editions/{documentId}/pdf';

  /// Les bulletins provisoires (filigrane) d'une cible non scellée, assemblés.
  static const String bulletinsClasseProvisoirePdfEndpoint =
      '/api/v1/academics/bulletins/classe-provisoire.pdf';

  /// Résultats ▸ Documents : l'historique (GET) et la génération (POST), son
  /// aperçu, son suivi et ses fichiers.
  static const String resultDocumentsEndpoint = '/api/v1/academics/documents';
  static const String resultDocumentsPreviewEndpoint =
      '/api/v1/academics/documents/apercu';
  static const String resultDocumentEndpoint =
      '/api/v1/academics/documents/{id}';
  static const String resultDocumentFileEndpoint =
      '/api/v1/academics/documents/{id}/fichiers/{rang}.pdf';

  /// Les lignes d'historique lues à la fois.
  static const int resultDocumentsPageSize = 20;

  /// Pause après la dernière frappe de la recherche avant de relire la liste.
  static const Duration resultDocumentsSearchDebounce = Duration(
    milliseconds: 350,
  );

  /// Au plus 100 bulletins par lot (remise, sélection imprimée).
  static const int bulletinsBatchMax = 100;

  /// L'intervalle de suivi d'une clôture quand le serveur n'envoie pas de
  /// `Retry-After`, et le plafond quand le réseau manque.
  static const Duration bulletinsCloturePoll = Duration(seconds: 2);
  static const Duration bulletinsCloturePollMax = Duration(seconds: 30);

  // ─── Résultats ▸ Résultats par classe (contrat RESULTATS_CLASSE, 2026-12-10) ───
  /// La page d'une classe sur une cible (`classroomId`, `cibleKey` opaque,
  /// facultative : le serveur choisit la cible par défaut). ETag/304.
  static const String classResultsEndpoint =
      '/api/v1/academics/resultats-classe';

  /// La fiche d'un élève de la classe sur la même cible.
  static const String classResultsStudentEndpoint =
      '/api/v1/academics/resultats-classe/eleves/{studentId}';

  /// Le classement imprimé (pièce CL, numérotée) et le même tableau en .xlsx.
  static const String classResultsPdfEndpoint =
      '/api/v1/academics/resultats-classe.pdf';
  static const String classResultsXlsxEndpoint =
      '/api/v1/academics/resultats-classe.xlsx';

  /// Le bulletin de l'élève : scellé s'il en existe un, sinon provisoire
  /// (`X-Document-Status`).
  static const String classResultsBulletinEndpoint =
      '/api/v1/academics/resultats-classe/eleves/{studentId}/bulletin.pdf';

  /// La feuille d'évolution de l'année (pièce FE, numérotée).
  static const String classResultsEvolutionEndpoint =
      '/api/v1/academics/resultats-classe/eleves/{studentId}/evolution.pdf';

  // ─── Résultats ▸ Tableau de bord (contrat RESULTATS_TABLEAU, 2026-12-08) ───
  /// La page entière, calculée par le serveur : `academicYearId`, `cibleKey`
  /// (clé opaque, jamais décodée), `scope`, `scopeId`. ETag/304.
  static const String resultsDashboardEndpoint =
      '/api/v1/academics/tableau-de-bord';

  /// Les listes des modales (`filtre` TRANCHE:…, SOUS_SEUIL, EN_BAISSE,
  /// NON_CLASSES), paginées.
  static const String resultsDashboardStudentsEndpoint =
      '/api/v1/academics/tableau-de-bord/eleves';

  /// Tous les cours du périmètre, du plus faible au plus fort (lot 2, v2).
  static const String resultsDashboardCoursesEndpoint =
      '/api/v1/academics/tableau-de-bord/cours';

  /// La saisie des notes d'une étape, par niveau puis par classe. ETag/304.
  static const String resultsDashboardFillingEndpoint =
      '/api/v1/academics/tableau-de-bord/remplissage';
  static const String resultsDashboardClassFillingEndpoint =
      '/api/v1/academics/tableau-de-bord/remplissage/classes/{id}';

  /// Relance les enseignants d'une classe à qui il manque des notes.
  static const String resultsDashboardRemindersEndpoint =
      '/api/v1/academics/tableau-de-bord/relances';

  /// La préparation de la clôture, toujours pour toute l'école.
  static const String resultsDashboardClosureEndpoint =
      '/api/v1/academics/tableau-de-bord/cloture';

  /// Lance la clôture d'école d'une cible : 202 et la tâche.
  static const String resultsDashboardCloseEndpoint =
      '/api/v1/academics/tableau-de-bord/cloturer';

  /// Le suivi de la tâche d'école.
  static const String resultsDashboardTaskEndpoint =
      '/api/v1/academics/tableau-de-bord/clotures/{id}';

  /// Rouvre la dernière cible close d'un rythme, avec un motif.
  static const String resultsDashboardReopenEndpoint =
      '/api/v1/academics/tableau-de-bord/rouvrir';

  /// Les meilleurs élèves de l'école sur une cible close, et leur PDF (PE).
  /// Déclare (ou annule) qu'un cours n'a pas d'examen sur une période.
  static const String courseWithoutExamEndpoint =
      '/api/v1/academics/cours/{coursId}/sans-examen';

  static const String resultsDashboardLeadersEndpoint =
      '/api/v1/academics/tableau-de-bord/meilleurs-eleves';
  static const String resultsDashboardLeadersPdfEndpoint =
      '/api/v1/academics/tableau-de-bord/meilleurs-eleves.pdf';

  /// La taille d'une page de liste d'élèves (≤ 200 côté serveur).
  static const int resultsDashboardStudentsPageSize = 50;

  /// Le motif d'une réouverture : 5 caractères au moins après trim.
  static const int resultsDashboardReopenMotifMin = 5;

  /// Rouvrir une cible défait les bulletins de toute l'école, en une seule
  /// transaction : 15 s mesurées pour 19 classes sur un poste de
  /// développement, au-delà des 12 s de l'application.
  static const Duration resultsReopenTimeout = Duration(seconds: 60);
  static const int resultsDashboardReopenMotifMax = 500;

  // ─── Schedule (emploi du temps) ────────────────────────────────────────────
  /// Emploi du temps de l'enseignant connecté (résolu via le JWT).
  static const String myTimetableEndpoint = '/api/v1/schedule/my-timetable';

  /// Grille d'une classe (conseil pédagogique / admin).
  static const String classroomGridEndpoint = '/api/v1/schedule/grid';

  /// Création d'un créneau de sonnerie (une ligne de la grille).
  static const String timeSlotsEndpoint = '/api/v1/schedule/time-slots';

  /// Placement d'un cours à l'emploi du temps.
  static const String sessionsEndpoint = '/api/v1/schedule/sessions';

  /// Retrait d'une séance. `{id}` est résolu via `@Path`.
  static const String sessionByIdEndpoint = '/api/v1/schedule/sessions/{id}';

  // ─── Pagination ────────────────────────────────────────────────────────────
  /// Taille de page par défaut pour les listes d'enrollments.
  static const int enrollmentDefaultPageSize = 10;

  // ─── Offline / Socle local chiffré ───────────────────────────────────────────
  /// Nom du fichier de la base locale chiffrée (SQLCipher).
  ///
  /// Depuis la v49 (MULTI_ECOLE_PLAN.md), c'est la base unique HÉRITÉE : elle
  /// devient le fichier de l'école qui l'adopte, et aucune n'est plus créée.
  static const String offlineDbName = 'school_offline.db';

  /// Nom du fichier de base de l'APPAREIL : comptes vus sur la tablette,
  /// session locale, index du cache éditique.
  static const String offlineDeviceDbName = 'device.db';

  /// Préfixe du fichier de base d'une école : `school_<id>.db`.
  static const String offlineSchoolDbPrefix = 'school_';

  /// Version du schéma sqflite local. Bump = nouvelle étape de migration
  /// (onUpgrade dans AppDatabase). V1 = création greenfield.
  // v2 (2026-07-08) : tables de référence Inscription (cohorte RE
  // `ref_previous_year_students`, `ref_pre_enrollments`, socle référentiel).
  // v3 (2026-07-08) : `enrollments.source_ref` (matricule RE / id préinscription
  // PRE, contrat agrégat).
  // v4 (2026-07-16) : Présence — modèle session-agrégat (`attendance_sessions`).
  // v5 (2026-07-18) : Classe — événement `classroom_transfers` (transfert offline).
  // v6 (2026-07-18) : Discipline — agrégat {case, comments[]} : table
  // `disciplinary_case_comments` (append-only) + `disciplinary_cases.server_updated_at`
  // (visibilité serveur, base du pull keyset). Table neuve → aucun backfill.
  // v7 (2026-07-19) : Auth/session offline (ADR-010) — tables `auth_local_user`,
  // `auth_local_session`, `auth_clock_guard`. Tables neuves → aucun backfill.
  // v8 (2026-07-19) : Notes / Cours (academics + schedule, ADR-006) — réf
  // `ref_time_slots`/`ref_recurring_sessions`/`ref_cours` + écriture `evaluation`
  // (régime A) et `note_evaluation` (régime C). Tables neuves → aucun backfill.
  // v9 (2026-07-19) : Notes / Cours — cache `ref_cours_notation` (squelette
  // période/sous-période + statut + effectif). Table neuve → aucun backfill.
  // v10 (2026-07-20) : Auth (ADR-010, amendement m4) — borne offline par
  // utilisateur `auth_local_user.refresh_expires_at` (survit au logout, brûlée
  // sur révocation). Backfill depuis la session active vers son propriétaire.
  // v11 (2026-07-22) : Notes / Cours — purge + rebootstrap forcé après le
  // passage au contrat back scopé enseignant (commit `1ec6be3`, DF-K/DF-L) :
  // les pulls antérieurs n'étaient pas scopés au prof connecté, la base locale
  // pouvait porter des cours/évaluations/notes/séances d'autres enseignants.
  // v12 (2026-07-23) : Notes / Cours — bundle `grades-referential` (ETag,
  // cadré prof) : 5 tables réf neuves (branches, lignes de barème + plafonds,
  // chapitres, périodes/sous-périodes), devient la seule source du statut de
  // clôture (retire le squelette `ref_cours_notation`, workaround online v9).
  // `evaluation.chapitre_ids_json`/`rejection_code`, `note_evaluation.rejection_reason`.
  // v13 (2026-07-26) : Inscription — `ref_academic_years.school_id` (bootstrap
  // remplacé par le référentiel scopé école). Backfill best-effort depuis
  // `auth_local_user` (mono-école sur device connu) ; sinon vide, réécrit au
  // prochain pull référentiel.
  // v14 (2026-07-26) : Inscription — `ref_school` (identité du tenant), le
  // bundle référentiel renvoyant désormais `school` + `current`/`previous`
  // au lieu d'une liste plate d'années. Table neuve, aucun backfill (réécrite
  // au prochain pull référentiel).
  // v15 (2026-07-26) : Inscription — `enrollments.previous_school_level_id`,
  // id référentiel du niveau N-1 (distinct du texte libre
  // `previous_school_level`), utilisé par le calcul auto de la classe cible
  // en réinscription. Renseigné uniquement au seed RE ; aucun backfill.
  // v16 (2026-07-27) : Classe — re-contrat CB-2 en pull KEYSET (`classrooms`
  // bundlé → deux flux indépendants `classrooms`/`classroom-members`, curseur
  // opaque au lieu de l'ancien `updatedSince` ISO). La clé `sync_meta.classrooms`
  // est réutilisée mais change de nature de curseur : purge du curseur hérité
  // (comme v11) pour repartir d'un bootstrap propre, sans dépendre d'un rejet
  // 400 serveur pour s'auto-guérir.
  // v17 (2026-07-30) : Inscription — recherche de tuteur existant (étape
  // Tuteurs). Index composé (nom, prénom) pour accélérer le LIKE de
  // recherche. L'unicité du téléphone reste APPLICATIVE (DAO), pas de UNIQUE
  // INDEX SQL (risque de casser la migration sur des doublons hérités).
  // v19 (2026-08-04) : Éditique offline (ADR-012 D-3) — le reçu provisoire est
  // une PROJECTION de lignes locales, il faut donc que ces lignes portent tout
  // ce que le ticket imprime. `payments` gagne le caissier (uid + nom
  // dénormalisé : `OutboxAuthorDirectory.identityOf` peut rendre null, et
  // l'entrée d'outbox qui portait l'auteur est supprimée à l'ACK) et
  // l'identifiant d'appareil. `generated_documents` gagne `provisional_number`,
  // conservé après scellement : c'est le seul lien entre le papier détenu par
  // un parent et le reçu définitif. `payments.receipt_id` capte l'UUID que le
  // serveur envoie déjà (ACK et delta) et que le client jetait.
  // v20 (2026-08-04) : Éditique offline (ADR-012 D-5, amendé) — table
  // `payment_anomalies`. L'issue terminale d'un encaissement offline n'est pas
  // un REJET (le contrat garantit qu'un paiement n'est jamais rejeté pour motif
  // métier) mais une ANOMALIE de trop-perçu, à arbitrer. Table dédiée et non
  // l'outbox : une entrée acquittée y est supprimée au flush, et son motif
  // effacé par un clic sur « Réessayer ».
  // v21 (2026-08-05) : Éditique offline (ADR-012 D-2/D-7, AM-10) — table
  // `editique_cache_entries`, INDEX du cache de restitution. Aucun octet n'y
  // entre : les PDF scellés vivront dans des fichiers chiffrés hors base (le
  // `CursorWindow` de 16 Ko d'Android fait lever la RELECTURE d'un blob, et le
  // défaut est invisible en CI qui tourne en ffi). Index seul d'abord, pour
  // éprouver éviction LRU, mesure et purge avant toute volumétrie.
  // v22 (2026-08-05) : Éditique offline (ADR-012 RG-012-6/18) — l'index du cache
  // doit pouvoir décrire une pièce dont la tablette n'a PAS les octets. Le delta
  // de synchronisation lui apprend ce qui existe ailleurs ; les octets restent
  // tirés à la demande. `content_sha256` devient nullable et porte cette
  // différence : renseigné = octets détenus, NULL = connaissance seule. Sans
  // elle, le budget compterait des octets absents et l'éviction évincerait du
  // vide. Reconstruction AVEC copie — vider la table ferait perdre l'accès aux
  // fichiers chiffrés déjà détenus, donc des pièces qu'un guichet hors ligne ne
  // pourrait plus ressortir.
  // v23 (2026-08-06) : Éditique offline (ADR-012, lot back B5) — `cancelled_at`
  // et `cancellation_reason` sur `editique_cache_entries`. Le delta descend
  // l'annulation depuis B5 ; le front la jetait, et une pièce retirée par le
  // serveur continuait d'être proposée hors ligne. L'axe est ORTHOGONAL à
  // `content_sha256` : une pièce annulée garde ses octets, parce qu'un guichet
  // doit pouvoir ressortir le papier qu'une famille lui présente pour lui
  // expliquer pourquoi il n'a plus cours. Deux `ALTER` nullables, sans backfill
  // — une pièce déjà en cache n'a jamais connu son annulation, et le prochain
  // cycle la lui apprendra.
  // v24 : NUMÉRO BRÛLÉ, aucune migration ne le porte. Il avait été réservé aux
  // permissions, livrées d'abord sous ce numéro ; l'impression (v25) ayant
  // fusionné en premier, elles ont renuméroté en v26. Ne jamais le réattribuer :
  // des tablettes de dev portent une base estampillée 24, un palier posé là leur
  // serait invisible.
  // v25 (2026-08-11) : Impression thermique (ADR-013) — `payments
  // .ticket_printed_at`. Colonne strictement LOCALE, jamais poussée ni
  // descendue : « ce poste a sorti le papier » est un fait d'appareil. Sans
  // elle, aucune trace d'impression pour un encaissement pas encore scellé,
  // donc pas de rattrapage possible sans rouvrir la réimpression qu'interdit
  // l'ADR-013.
  // v26 (2026-08-10, renumérotée depuis la v24 au rebase) : Auth (ADR-014 §4) —
  // `auth_local_user.permissions`. L'ensemble des permissions arrive au
  // login/refresh et ne repasse jamais par les pages de sync ; sans copie
  // durable par compte, un login OFFLINE reconstruit une session sans aucun
  // droit (fail-closed) et l'agent ne voit plus un seul module hors ligne. Un
  // `ALTER` nullable, sans backfill — les comptes déjà connus n'ont jamais reçu
  // d'ensemble, et NULL vaut exactement « aucune permission connue » jusqu'au
  // prochain contact serveur.
  // v27 (2026-08-15) : hygiène (ADR-015 F8), deux gestes sans rapport réunis —
  // aucun ne justifie seul de faire monter tout le parc.
  //   1. `students.phone_number`/`email` remis à NULL + `idx_students_phone`
  //      supprimé. De la PII qui descendait du pull hydratant, qu'aucune requête
  //      ne lisait et que le mapper vers l'écran abandonnait (`StudentDetail` ne
  //      les déclare pas) : elle dormait sur chaque tablette. Les DAO cessent de les écrire au même commit — sans
  //      cet effacement, seul le flux futur aurait maigri, et les tablettes déjà
  //      en service auraient gardé leurs numéros indéfiniment. `UPDATE`, jamais
  //      `DROP COLUMN` : `students` est la source de Facturation, du Contrôle des
  //      frais, de Documents et du ticket imprimé (tout y arrive par
  //      `JOIN students`), et SQLite ne retire pas une colonne sans reconstruire
  //      la table. Les colonnes restent déclarées, inertes.
  //   2. `DROP TABLE ref_cours_notation` — squelette de notation remplacé par le
  //      bundle `grades-referential` dès la v12, mais toujours CRÉÉ sur chaque
  //      base neuve. Son DDL est désormais inliné dans l'étape v9, qui le lisait
  //      dans le schéma vivant.
  // v28 (2026-08-24) : Facturation — `payments.payer_phone_number`. Le guichet
  // exige désormais le numéro du payeur à la saisie, et l'écran propose les
  // payeurs déjà venus ; sans colonne, le numéro serait poussé au serveur sans
  // jamais revenir, et l'annuaire local n'aurait rien à rapprocher. Nullable
  // sans backfill : le tuteur de l'élève n'est PAS le payeur (c'est ce que la
  // saisie établit), donc rien de fiable à recopier dans le passé — NULL s'y
  // lit « on ne sait pas », et l'annuaire propose alors par l'identité seule.
  // v30 (2026-08-28) : Configuration — `provisioning_drafts`, le brouillon de
  // mise en service. Création pure, sans backfill : rien dans la base ne s'y
  // rattachait, et une école déjà paramétrée n'a pas de brouillon — c'est son
  // état nominal. Scopé `(school_id, user_id)` : la conception « une tablette,
  // une école » a déjà produit dix flux à curseur nu, et celui-ci aboutit à une
  // écriture irréversible.
  // v31 (2026-08-29) : Boutique (ADR-020) — quatre tables, deux de référentiel
  // (`ref_boutique_articles` + sa grille, remplacées en bloc par le bundle) et
  // deux d'argent (`boutique_sales`, `boutique_sale_lines`). Création pure, sans
  // backfill : le module n'existait pas. `catalog_price_in_cents` est nullable
  // et JAMAIS zéro — `null` dit « le catalogue ne disait plus rien », zéro
  // dirait « il disait gratuit ».
  // v32 (2026-08-30) : Inscription — les quatre champs que le guichet saisit et
  // que le dossier ne savait pas porter. `enrollments.former_student` (NOT NULL,
  // backfillé depuis `enrollment_type = 'RE_ENROLLMENT'` — la seule information
  // que l'existant porte, pas un synonyme) et `enrollments.medical_notes` ;
  // `student_parent.emergency_contact` avec son index unique PARTIEL, miroir de
  // `ux_emergency_contact_per_student` (V101 back) ; et
  // `ref_previous_year_students.medical_notes`, la fiche santé N-1 proposée à la
  // réinscription. Rien à faire ici pour rendre le bloc « école précédente »
  // facultatif : ses colonnes sont nullables depuis toujours côté local — la
  // contrainte vivait dans l'écran, pas en base.
  // v36 (2026-08-31) : Réductions par élève (ADR-021 V1) — `ref_reduction_types`,
  // `ref_reduction_lines` et `enrollment_reductions`. Création pure, sans
  // backfill et sans toucher `student_charges` : la V1 ne calcule rien, aucun
  // montant ne change. Les deux tables de barème portent un `school_id` et PAS
  // d'`academic_year_id` — le barème descend à la racine du bundle, sa purge au
  // pull est donc scopée par école et non par année.
  // v37 (2026-08-31) : les deux tables du barème alignées sur le contrat livré
  // (ADR-021 côté back) — plus d'`id`, la clé est `(school_id, code)` puis
  // `(school_id, reduction_code, fee_code)`, et `value` devient `percentage`.
  // Tables de cache refaites plutôt que migrées : le pull du bundle les réécrit
  // en entier, et aucune base de terrain n'a jamais porté la v36.
  // v38 (2026-08-31) : `payment_allocations.fee_tariff_id` — l'imputation
  // désigne la LIGNE DE GRILLE payée, plus seulement la nature du frais. Un
  // niveau porte plusieurs lignes d'une même nature (minerval en tranches)
  // depuis V94 côté serveur, qui refuse alors d'imputer au hasard. Nullable
  // (créance ad hoc) et sans backfill : renseigner le passé est la reprise des
  // versements en attente, pas un geste de schéma.
  // v39 (2026-08-31) : `ref_fee_tariffs.code` — ce qui distingue deux lignes de
  // MÊME NATURE sur un niveau (« T1 »/« T2 » d'un minerval étalé). Le serveur le
  // sert déjà dans le bundle référentiel, le front le jetait : une créance ne
  // pouvait être nommée que par sa nature. Nullable et sans backfill — le pull
  // suivant réécrit la grille des années du bundle.
  // v40 (2026-09-01) : le taux de guichet — `ref_exchange_rates`. La V2 de
  // l'encaissement sépare ce qui est PERÇU (devise reçue) de ce qui est IMPUTÉ
  // (devise de la créance) ; le nombre qui relie les deux doit être écrit
  // quelque part, et lisible hors ligne. Table de cache référentiel, en SÉRIE
  // (`effective_from`) : on lit le taux qui valait à `paid_at`, pas celui du
  // jour du push. Aucun backfill — une table de cache se remplit au pull, elle
  // ne se rattrape pas.
  // v41 (2026-09-01) : `payment_tenders` — ce qui est entré dans le tiroir, à
  // côté de ce qui a été imputé. Append-only, sœur de `payment_allocations`.
  // **Backfill identité** (perçu = imputé, taux 1) sur tout l'historique local :
  // le pull des paiements est un delta, il ne redescendra jamais les versements
  // déjà en base, et un repli « pas de tender ⇒ lire les allocations » ferait
  // deux voies de lecture — celles-là divergent toujours une fois.
  // v42 (2026-09-02) : `boutique_sale_tenders` — ce qui est entré dans le
  // tiroir pour une vente, à côté de ce qui a été vendu. Symétrique de la v41,
  // avec le même **backfill identité** (perçu = vendu, taux 1) : le pull des
  // ventes est un delta, il ne redescendra jamais celles déjà en base.
  // v43 (2026-09-02) : le payeur devient FACULTATIF des deux côtés du guichet
  // (contrepartie de la V114 serveur). `payments.payer_first_name` /
  // `payer_last_name` et `boutique_sales.payer_last_name` perdent leur
  // `NOT NULL`, et les `''` hérités du repli de pull sont normalisés en `NULL` :
  // « pas de payeur » est un fait, pas un nom de longueur zéro.
  // v44 (2026-09-02) : `ref_fee_code_sections` — le titre que l'école donne à
  // chaque nature de frais (V115 serveur), lisible HORS LIGNE. Cache
  // d'affichage pur : aucune écriture ne le lit, le `code` qui part sur le fil
  // vient toujours de la créance. Sans lui, la fiche d'un élève nommerait ses
  // frais selon qu'on est passé ou non par Configuration dans la session — le
  // cache mémoire du provisioning est froid pour un caissier. Aucun backfill :
  // une table de cache se remplit au pull, elle ne se rattrape pas.
  // v45 (2026-09-02) : `parents.phone_number` perd son `NOT NULL`
  // (contrepartie de la V117 serveur). Un tuteur sans numéro existe réellement
  // au guichet — le parent qui n'a pas de ligne, celui qui vient inscrire
  // l'enfant d'un frère — et la contrainte ne laissait qu'une issue : en
  // inventer un. Une saisie fausse, donc un message envoyé à un inconnu le jour
  // où l'école notifie.
  // v47 (2026-09-08) : le logo de l'école — `ref_school.logo_thermal_sha256` /
  // `logo_display_sha256`, et la table `school_logo_cache` qui porte les octets.
  // L'empreinte est du TEXTE sur une table réécrite à chaque pull ; les octets
  // vivent à côté, dans une table que le pull ne touche pas, sans quoi chaque
  // cycle les redemanderait. ~14 ko par école, deux variantes — assez peu pour
  // que le refus d'octets en base du palier v21 (volumétrie de l'éditique) ne
  // s'applique pas ici, et le commentaire de la table le dit.
  // ⚠️ Numéro PRIS, pas réservé : le lot 2 du plan multi-école le visait aussi
  // et renumérotera en v48. Cf. le v24 brûlé — un palier se prend en fusionnant.
  // v48 (2026-09-13) : le registre des dépenses (`DEPENSES_PLAN.md`) —
  // `ref_expense_types` (section `expenseTypes` du socle) et `expenses`
  // (écrit sur le poste, poussé par l'outbox, redescendu par le flux
  // `expense.expenses`). Création pure, aucune reprise : le registre naît vide
  // et se remplit au premier pull.
  // ⚠️ Même règle qu'à la v47 : si le lot 2 du multi-école fusionne AVANT, ce
  // palier se renumérote au moment de fusionner — jamais l'inverse.
  // v49 (2026-09-14) : une base par école (`MULTI_ECOLE_PLAN.md`, option C) —
  // `device.db` (comptes, session, index éditique, `device_meta`) et un
  // `school_<id>.db` par école (tout le reste, outbox et curseurs compris).
  // L'escalier `migrateOfflineDatabase` s'arrête à la v48
  // ([legacyOfflineDbSchemaVersion]) : il ne monte plus que la base héritée,
  // avant qu'une école l'adopte. Au-delà, deux escaliers —
  // `migrateTenantDatabase` et `migrateDeviceDatabase` — et un palier se
  // déclare dans celui du fichier qu'il touche.
  // v50 (2026-09-24) : `ref_school.till_phone` — le numéro que la famille
  // appelle pour une question de paiement, distinct du téléphone de
  // l'établissement. Palier d'ÉCOLE, donc déclaré dans `migrateTenantDatabase` :
  // l'escalier hérité est clos à la v48.
  // v51 (2026-09-24) : `enrollments.annual_matriculation_number` — le
  // matricule de l'élève pour CETTE année, calculé serveur. Il appartient à
  // l'INSCRIPTION, pas à l'élève : un élève à deux années en a deux. Palier
  // d'école, donc déclaré dans `migrateTenantDatabase`.
  // v52 (2026-09-23, renuméroté au rebase du 2026-09-25) : le circuit de
  // validation des dépenses — `expenses` gagne la décision (`decided_*`,
  // `decision_reason`), le compteur de relances et la fraîcheur du fil. La
  // reprise des lignes serveur est faite côté back (V139/V140) ; ici, seulement
  // le renommage défensif `UNPAID` → `APPROVED` des bases locales.
  // v53 (2026-09-25) : `ref_school.ticket_copies` — le nombre d'exemplaires
  // qu'une école imprime d'office par ticket (perception et boutique). Facultatif
  // et `null` tant que le back ne le sert pas ⇒ un exemplaire. Palier d'école.
  // v54 (2026-09-26) : la correction d'un versement — table
  // `payment_corrections` (le geste Annuler / Corriger, poussé par l'outbox
  // `PAYMENT_CORRECTION`) et `payments.replaces_payment_id`. L'annulation
  // locale vit dans la correction, jamais dans `payments.cancelled_at`, que le
  // serveur seul pose. Palier d'école.
  // v55 (2026-09-29) : le fichier du personnel (RH, sous-module A) —
  // `ref_staff_document_types`, `staff_members`, `staff_contracts`,
  // `staff_documents`. Création pure, aucune reprise : le fichier naît vide et
  // se remplit au premier pull des flux `hr.*`. Palier d'école.
  // v56 (2026-09-29) : le Pointage du personnel (RH, sous-module B) —
  // `staff_attendance_records`, `staff_attendance_locks`,
  // `staff_attendance_gestures`, `ref_staff_attendance_settings`. Création
  // pure. Palier d'école.
  // v57 (2026-09-30) : la Paie du personnel (RH, sous-module C) — réglages,
  // profils de paie, paies, éléments variables, gestes, lignes figées, résumés
  // du Pointage, avances, versements, traces de diffusion. Création pure.
  // Palier d'école.
  // v58 (2026-10-01) : les présences des élèves v2 — le retard sur une ligne
  // d'appel (`attendance_records.status`/`arrival_time`/`late_minutes`), la
  // réouverture locale (`attendance_sessions.reopened_at`), le brouillon de
  // l'appel (`attendance_draft_marks`) et les clôtures de mois
  // (`attendance_month_closures`). Additif. Palier d'école.
  // v59 (2026-10-05) : la photo de l'élève (`student_photos`) — miroir du flux
  // `student.photos` et geste en attente d'envoi. Création pure. Palier
  // d'école.
  // v60 (2026-10-05) : `student_photos.thumbnail_sha256` — l'empreinte de la
  // vignette, `ETag` de `size=96`. Additif. Palier d'école.
  // v61 (2026-10-06) : le programme de cours (`chapitre`, `chapitre_note`,
  // `chapitre_ressource`) et la recopie des chapitres de `ref_chapitre` en
  // ébauches. Création pure. Palier d'école.
  // v62 (2026-10-06) : le sujet d'une évaluation — `evaluation.titre`, le
  // sujet en sous-agrégat LWW (`duree_minutes`, `programme_json`, `consignes`,
  // `sujet_*`), `publication_json`, et la table `evaluation_copie_log`.
  // Additif. Palier d'école.
  // v63 (2026-10-08) : la désactivation d'élèves — `enrollment_suspensions`
  // (miroir du flux `enrollment.suspensions` et geste en attente), création
  // pure, palier d'école ; et le cache éditique (`device.db`) admet la fiche
  // d'inscription `FI`, table reconstruite avec copie, palier d'appareil.
  // v64 (2026-10-10) : le journal de classe (`journal_seance`). Création pure.
  // Palier d'école.
  // v65 (2026-10-21) : la photo hors ligne du tableau de bord de la boutique
  // (`boutique_dashboard_cache`). Création pure, sans reprise. Palier d'école.
  // v66 (2026-10-22) : le côté école du portail parent —
  // `attendance_justifications` (les justifications d'absence déposées par
  // les parents et la décision de l'école), la remise d'un devoir
  // (`evaluation.heure_limite`/`mode_remise`/`depot_tardif_permis`), les
  // copies déposées (`evaluation_depot`) et le commentaire par note
  // (`note_evaluation.commentaire`) ; re-pull des évaluations. Un seul palier
  // pour toute la livraison. Palier d'école.
  // v67 (2026-10-24) : re-pull des ventes boutique — le delta porte le numéro
  // du reçu, que le poste ignorait ; les ventes déjà tirées restaient en
  // `PROV-`. Aucun DDL. Palier d'école.
  // v68 (2026-10-25) : la Paie v2 — réglages v2 (`ref_payroll_settings` :
  // diviseur de jours, retenue d'absence), grade de l'agent
  // (`staff_members.grade`), puis les colonnes et tables des lots suivants.
  // Un seul palier pour la livraison, comme à la v66. Additif. Palier d'école.
  // v69 (2026-10-25) : le barème élargi du back (Q8) — charges patronales,
  // plafonds d'avance, PC/E activable, intitulés du bulletin
  // (`ref_payroll_settings`). Additif, nullable. Palier d'école.
  // v70 (2026-10-28) : `ticket_print_jobs`, les tickets que le poste doit
  // encore imprimer — un ticket ne sort qu'avec le numéro définitif de son
  // reçu (continuité des tickets RC, lot D). Table neuve. Palier d'école.
  // v71 (2026-10-30) : `generated_documents.emitted_on`, le jour d'émission
  // du reçu scellé — la date principale du ticket définitif. Additif,
  // nullable. Palier d'école.
  // v72 (2026-10-30) : l'URL de vérification du reçu scellé, imprimée en QR
  // sur le ticket — `generated_documents.verification_url` (école) et
  // `editique_cache_entries.verification_url` (appareil). Additif, nullable.
  // v73 (2026-10-31) : la numérotation par édition (V200 du back) — un reçu
  // remplaçant reprend le numéro de celui qu'il remplace. L'index unique du
  // cache sur le numéro ne vaut plus que pour les pièces sans identifiant, et
  // l'édition s'ajoute à `generated_documents` et `editique_cache_entries`.
  // v74 (2026-10-31) : les retenues de l'école — `payroll_deduction_types`, le
  // catalogue, et `payroll_deductions`, les saisies par agent et par mois.
  // Tables neuves. Palier d'école.
  // v75 (2026-10-31) : une rubrique porte son code, sa description, sa devise
  // et son montant par défaut. Colonnes ajoutées ; le socle les remplit à la
  // descente suivante. Palier d'école.
  // v76 (2026-11-01) : l'école coupe l'IPR et la CNSS, les avances, les prêts.
  // Trois colonnes de réglages, `NULL` : retenue active. Palier d'école.
  // v77 (2026-11-01) : la saisie des notes par classe — `cote_classe_cache`,
  // `cote_saisie` et `ref_cote_cours`. Trois tables neuves, aucun backfill.
  // v78 (2026-11-01) : `ref_cote_cours.id`, l'identifiant serveur que nomme une
  // pierre tombale. Colonne ajoutée, remplie par le flux.
  // v79 (2026-11-06) : `enrollment_level_corrections`, le geste « corriger le
  // niveau » en attente ou accusé. Table neuve, aucun backfill. Palier d'école.
  // v80 (2026-11-15) : `treasury_closures`, les clôtures de caisse descendues
  // par `treasury.closures` — une devise close aujourd'hui n'encaisse plus en
  // espèces (R11). Table neuve, remplie par le flux. Palier d'école.
  // v81 (2026-11-17) : `boutique_sales.receipt_emitted_on` et
  // `receipt_verification_url` — la date d'émission et le QR du reçu de vente,
  // imprimés sur le ticket boutique. Deux colonnes nullables, aucun backfill.
  // Palier d'école.
  // v82 (2026-11-18) : `payment_allocations.level_correction_id` — la marque
  // d'une ligne de transfert posée par une correction de niveau. Colonne
  // nullable, aucun backfill. Palier d'école.
  // v83 (2026-11-19) : le calendrier scolaire — `cal_frameworks`,
  // `cal_framework_items`, `school_calendars`, `school_calendar_events` — et
  // `ref_school_levels.catalog_level_code` (re-tirage du référentiel).
  // Palier d'école.
  // v84 (2026-11-19) : les grilles par cycle — `ref_time_grids` (reliées aux
  // cycles par leurs codes), `ref_time_slots.time_grid_id` — et
  // `ref_recurring_sessions.start_minute` / `end_minute`. Re-tirage des
  // créneaux et des séances. Palier d'école.
  // v85 (2026-11-19) : l'emploi du temps par classe — `tt_programmes`,
  // `tt_class_timetables`, `tt_cells` — et `ref_classrooms.room`. Palier
  // d'école.
  // v86 (2026-11-20) : les remplacements nationaux du calendrier —
  // `cal_framework_items.replaceable`, `cal_frameworks.document_*`,
  // `school_calendar_events.replaces_item_id`. Re-tirage du cadre. Palier
  // d'école.
  // v87 (2026-11-22) : la photo hors ligne du tableau de bord du Recouvrement
  // v2 (`recouvrement_dashboard_cache`), calculé par le serveur. Création
  // pure, sans reprise. Palier d'école.
  // v88 (2026-11-24) : les intitulés des colonnes de notes — `ref_grille`
  // (motifs de chaque grille) et `ref_sous_periode.rang` (rang dans l'année).
  // Sans reprise : le tirage du bundle n'envoie pas d'ETag tant qu'une ligne
  // de barème n'a pas sa grille. Palier d'école.
  // v89 (2026-11-25) : la dépense déclarée et son visa — treize colonnes en
  // fin de `expenses` (mode, visa, journée de caisse, fiche de la photo du
  // bon). Ajout pur, sans reprise. Palier d'école.
  // v90-v92 (2026-12-01) : refonte Inscriptions v1 — cohorte N-1 enrichie
  // (v90), tuteurs à trois numéros et tuteur principal (v91), réinscription
  // par classe et issue N-1 (v92). Paliers d'école.
  // v93 (2026-12-01) : pièces jointes du dossier de l'élève (R10) ; v94 :
  // source de « Ancien élève » sur l'école (R9).
  // v96 (2026-12-04) : journée de caisse des lignes d'encaissement (audit
  // FAC-05) — trois colonnes en fin de `payment_tenders` — et le doublon
  // possible d'un versement (FAC-11, `payments`), curseur des
  // versements effacé pour les redescendre. Palier d'école.
  // v97 : Résultats ▸ Bulletins — `bulletins_list_cache` et
  // `bulletins_pdf_cache`, les listes et les PDF déjà ouverts, gardés.
  // Deux tables neuves. Palier d'école.
  // v98 (2026-12-08) : Résultats ▸ Tableau de bord — `results_dashboard_cache`,
  // la dernière réponse du serveur et son ETag. Table neuve, palier d'école.
  // v99 (2026-12-09) : la règle « en ordre » présélectionnée par l'école
  // (Recouvrement v3), colonne de `ref_school`, référentiel re-tiré. 97 et 98
  // sont pris par les Bulletins et le tableau de bord Résultats. Palier d'école.
  // v100 (2026-12-09) : Recouvrement v3 — marques « à renvoyer » et promesses
  // de paiement, deux tables neuves. Palier d'école.
  // ── Branche v2 (paliers à partir de 200) ──
  // v200 (2026-12-14) : TDB Inscriptions v2 — `enrollments.recorded_at`,
  // l'instant de la confirmation au guichet, poussé avec l'agrégat. Colonne
  // nullable, aucune reprise. Palier d'école.
  // v201 (2026-12-14) : TDB Inscriptions v2 — `enrollment_dashboard_cache`,
  // la photo hors ligne de la vue d'ensemble. Création pure. Palier d'école.
  // v202 (2026-12-15) : Première inscription v2 — `enrollments.draft_stage`
  // et `draft_started_at`, l'étape et le début d'un brouillon. Locales,
  // nullables, aucune reprise. Palier d'école.
  // v203 (2026-12-17) : Dossier d'un élève v2 — `enrollments.first_schooling`,
  // `confirmed_by_*`, `dossier_pending_sections`, table
  // `enrollment_dossier_events`, auteurs des désactivations, pièces et photo.
  // Additif, aucune reprise. Palier d'école.
  // v204-v205 : jamais livrés. Finances v2 les portait sur sa branche et a été
  // renuméroté en v207-v208, l'inscription étant sortie la première.
  // v206 (2026-12-21) : Première inscription v2.2 —
  // `enrollments.confirmed_not_duplicate`, « Ce n'est pas le même élève »
  // retenu pour le push (contrat v2.2 §4c). Additif, aucune reprise. Palier
  // d'école.
  // v207 (2026-12-18) : Finances v2 — `ref_fee_items`, `refund_dues`,
  // `finance_dashboard_cache` ; frais et rang sur `ref_fee_tariffs` et
  // `student_charges`, révision, mobile money, lien du payeur, rendu et
  // arrondi sur les versements. Additif, aucune reprise. Palier d'école.
  // v208 (2026-12-18) : Encaissement v2 — `payment_tenders.rate_text`, le taux
  // exact d'une ligne de perçu (taux inverse à 12 décimales, avenant A2).
  // Nullable, aucune reprise. Palier d'école.
  // v209 (2026-12-23) : Résultats v2, règles communes — statut et confirmation
  // d'une cote (`cote_saisie`, `ref_cote_cours`), `ref_cours.sans_examen` ; les
  // flux des cours et des cotes sont relus une fois. Palier d'école.
  // v210 (2026-12-24) : Boutique v2 — `boutique_stock_levels`,
  // `boutique_stock_gestures`, `boutique_sale_deliveries` ; stock, tailles et
  // retrait sur l'article, annulation sur la vente, remis sur la ligne,
  // arrondi sur le perçu. Le référentiel et les ventes se re-tirent en entier.
  // Palier d'école.
  // v211 (2026-12-25) : Dépenses v2 — famille des types, dépôt, bon de sortie,
  // fonds insuffisants, auto-approbation et pièces des dépenses, photo du
  // tableau de bord. Additif ; dépenses et référentiel se re-tirent en entier.
  // Palier d'école.
  // v212 (2026-12-26) : dépenses récurrentes — lien, état de la série et
  // gestes en attente sur `expenses`. Additif ; les dépenses se re-tirent en
  // entier. Palier d'école.
  // v213 (2026-12-26) : RH · Personnel v2 — `staff_members.provisional_number`,
  // le matricule « PROV-AG-… » affiché en attendant celui du serveur, jamais
  // envoyé ; `staff_member_drafts`, la création d'agent interrompue. Locaux,
  // aucune reprise. Palier d'école.
  //
  // v214 : Trésorerie v2 — `treasury_snapshots`, les dernières réponses du
  // serveur montrées datées hors ligne. Locale, aucune reprise.
  //
  // v215 (2026-12-27) : RH · Présences v2 — `hr_absence_retentions`, les absences
  // que l'on choisit de retenir avant la clôture (locale), et
  // `staff_attendance_documents`, la pièce jointe d'une justification. Aucune
  // reprise. Palier d'école.
  //
  // v216 (2026-12-27) : un compte, plusieurs écoles — `auth_local_membership`
  // (rôle et droits par école) et `auth_local_session.school_id`. Palier de
  // l'APPAREIL ; chaque compte connu reçoit la ligne de son école.
  //
  // v217 (2026-12-28) : Classes v2 — `classroom_movements` et ses lignes,
  // `classroom_year_snapshots` ; `placement`, `placed_at`, matricule annuel et
  // `movement_id` du membre, `movement_id` du transfert, `teacher_sex` de la
  // classe. Classes et membres se re-tirent en entier. Palier d'école.
  //
  // v218 (2026-12-28) : Agenda & Horaires v2 — les calendriers et événements
  // déjà envoyés se re-tirent en entier : une version antérieure ignorait la
  // suppression d'un brouillon. Palier d'école.
  //
  // v219 (2026-12-31) : Cours v2 — brouillon, annonce et fiche modifiable d'une
  // évaluation, motif d'une note corrigée, `ref_journal_rule`. Les
  // évaluations se re-tirent (un brouillon reçu par la v1). Palier d'école.
  //
  // v220 (2026-12-31) : Paie v2 — `payroll_payments` et ses lignes, éléments,
  // gestes et preuves, `payroll_manual_arrears` et leurs versements ;
  // `payment_id`, `after_closing` et `push_entry_id` du versement, bloc
  // `payments` des réglages. Additif ; versements et référentiel se re-tirent.
  // Palier d'école.
  //
  // v221 (2026-12-31) : Paie v2 — `payroll_dashboard_cache`, les dernières
  // réponses du serveur au tableau de bord de la paie, montrées datées hors
  // ligne. Locale, aucune reprise. Palier d'école.
  //
  // v222 (2026-12-31) : programme de cours — les chapitres rédigés et les
  // ressources que le serveur refusait (casse des types) repartent, avec les
  // séances du journal refusées à cause d'eux. Palier d'école.
  //
  // v223 (2027-01-01) : Cours v2, vague 2 — programmes par matière, leçons,
  // suivi, préparations et versions ; le journal porte sa leçon et se re-tire.
  // Palier d'école.
  // v224 (2027-01-01) : Cours v2, écran Chapitre — objectifs atteints par
  // classe.
  // v225 (2027-01-01) : Cours v2, suivi du journal — visas, remarques et
  // relances de la direction, réponses de l'enseignant. Palier d'école.
  //
  // v226 (2027-01-01) : Cours v2 — un cours arrêté garde ses notes en lecture
  // (`ref_cours.arrete_le`) ; les cours se re-tirent. Palier d'école.
  // v227 (2027-01-01) : Cours v2 — la direction crée et modifie une évaluation :
  // `note_evaluation.max_points`, `evaluation.direction_*`. Palier d'école.
  static const int offlineDbSchemaVersion = 227;

  /// Dernière version de la base unique HÉRITÉE : là où l'escalier
  /// `migrateOfflineDatabase` s'arrête pour toujours.
  static const int legacyOfflineDbSchemaVersion = 48;

  /// Clé du secure storage hébergeant la clé de chiffrement SQLCipher,
  /// générée au premier lancement (cf. DatabaseKeyService).
  ///
  /// Depuis l'éclatement par école (MULTI_ECOLE_PLAN.md), c'est la clé de la
  /// base unique HÉRITÉE : elle n'ouvre plus que ce fichier, et passe à l'école
  /// qui l'adopte.
  static const String sqlCipherKeyStorageKey = 'sqlcipher_db_key';

  /// Clé du secure storage hébergeant la clé SQLCipher de `device.db`.
  static const String sqlCipherDeviceKeyStorageKey = 'sqlcipher_device_key';

  /// Préfixe des clés du secure storage hébergeant la clé SQLCipher d'une
  /// école — une par école : l'isolement est au repos, pas seulement au
  /// filtrage.
  static const String sqlCipherSchoolKeyStoragePrefix = 'sqlcipher_db_key@';

  /// Clé du secure storage hébergeant l'identifiant d'installation, généré au
  /// premier besoin (cf. DeviceIdentityService). Imprimé sur le ticket
  /// provisoire et porté par les anomalies de synchro.
  static const String deviceIdStorageKey = 'device_installation_id';

  /// Clé du secure storage hébergeant la clé AES-256 du cache de restitution
  /// éditique (cf. BlobKeyService).
  ///
  /// **Distincte de [sqlCipherKeyStorageKey]** : les pièces scellées vivent
  /// hors de la base, et l'effacement physique de D-7 doit pouvoir les rendre
  /// illisibles — en supprimant cette clé — sans rien détruire de la base.
  static const String editiqueCacheKeyStorageKey = 'editique_cache_key';

  /// Sous-répertoire (du répertoire de support) où le cache éditique scelle
  /// ses pièces. **Ne se renomme pas** : les tablettes du parc y ont déjà
  /// leurs fichiers, qu'un autre nom rendrait orphelins.
  /// Sous-dossier du dossier de support où un poste HORS production range
  /// ses magasins d'octets (`environments/<env>`) — la production garde la
  /// racine. Cf. `blobBaseDirectoryPath`.
  static const String desktopEnvironmentsDirectoryName = 'environments';

  static const String editiqueCacheDirectoryName = 'editique_cache';

  /// Clé du magasin des pièces du personnel (RH), distincte de celle de
  /// l'éditique : effacer l'une ne rend pas l'autre illisible.
  static const String staffDocumentsKeyStorageKey = 'staff_documents_key';

  /// Clé du secure storage qui scelle les pièces jointes des élèves (R10).
  static const String studentDocumentsKeyStorageKey = 'student_documents_key';

  /// Sous-répertoire où les pièces jointes des élèves sont scellées.
  static const String studentDocumentsDirectoryName = 'student_documents';

  /// Pièces jointes du dossier d'un élève (Inscriptions v1, R10).
  /// Flux des pièces jointes de l'école, toutes années (pièces jointes v2,
  /// stream `student.documents`, sous `student.document.read`).
  static const String syncStudentDocumentsFeedEndpoint =
      '/api/v1/sync/student-documents';
  static const String syncStudentDocumentsEndpoint =
      '/api/v1/sync/students/{studentId}/documents';
  static const String syncStudentDocumentEndpoint =
      '/api/v1/sync/students/{studentId}/documents/{documentId}';
  static const String studentDocumentContentEndpoint =
      '/api/v1/students/{studentId}/documents/{documentId}/content';

  /// Sous-répertoire où les pièces du personnel sont scellées. **Ne se
  /// renomme pas** : un autre nom rendrait orphelines les pièces en attente
  /// d'envoi.
  static const String staffDocumentsDirectoryName = 'staff_documents';

  /// Les PDF des bulletins gardés sur la tablette : leur magasin chiffré, sa
  /// clé, et ce qu'il peut peser avant d'évincer les plus anciens.
  static const String bulletinsCacheDirectoryName = 'bulletins';
  static const String bulletinsCacheKeyStorageKey = 'bulletins_cache_key';
  static const int bulletinsCacheBudgetBytes = 200 * 1024 * 1024;

  /// Clé du secure storage qui scelle les photos des bons de dépense.
  static const String expenseVouchersKeyStorageKey = 'expense_vouchers_key';

  /// Sous-répertoire où les photos des bons de dépense sont scellées. **Ne se
  /// renomme pas** : une déclaration en attente d'envoi y relit sa photo.
  static const String expenseVouchersDirectoryName = 'expense_vouchers';

  /// Les preuves d'accord des paiements (Paie v2) : leur magasin chiffré et sa
  /// clé. Le répertoire **ne se renomme pas** : une déclaration en attente
  /// d'envoi y relit ses preuves.
  static const String payrollProofsKeyStorageKey = 'payroll_proofs_key';
  static const String payrollProofsDirectoryName = 'payroll_proofs';

  /// Clé du secure storage qui scelle les photos d'élèves.
  static const String studentPhotosKeyStorageKey = 'student_photos_key';

  /// Sous-répertoire des photos d'élèves (copies d'affichage et gestes en
  /// attente). **Ne se renomme pas** : une photo en attente d'envoi n'existe
  /// que là.
  static const String studentPhotosDirectoryName = 'student_photos';

  /// Clé du secure storage qui scelle les fichiers du programme de cours.
  static const String courseProgrammeKeyStorageKey = 'course_programme_key';

  /// Sous-répertoire des fichiers des ressources du programme (à envoyer, ou
  /// copies de lecture). **Ne se renomme pas** : une ressource en attente
  /// d'envoi n'existe que là.
  static const String courseProgrammeDirectoryName = 'course_programme';

  // ─── Éditique — cache de restitution (ADR-012 D-2, RG-012-5) ─────────────────
  /// Budget disque du cache éditique, en octets (2 Gio).
  ///
  /// Dimensionnement de référence : une école de 500 élèves produit ~1 `AI` +
  /// 1 `NP` + ~5 `RC` + 3 `BU` par élève et par an, soit ~5 000 pièces de
  /// ~120 Ko ≈ 600 Mo par année scolaire. Deux années tiennent donc largement,
  /// sur des tablettes d'administration de 128 Go.
  ///
  /// Budget du **disque de l'appareil**, pas d'un établissement : il ne se
  /// divise pas par école, il se partage.
  static const int editiqueCacheBudgetBytes = 2 * 1024 * 1024 * 1024;

  /// Part du budget visée **après** un balayage d'éviction.
  ///
  /// Redescendre exactement au seuil ferait rebalayer à chaque écriture
  /// suivante ; libérer 2 % (~40 Mo, ~340 pièces) laisse de quoi encaisser
  /// plusieurs centaines d'émissions avant le balayage suivant. Volontairement
  /// proche de 1 : une pièce évincée n'est récupérable qu'**en ligne**, ce qui
  /// est précisément ce qui manque à ces écoles, donc on évince le moins
  /// possible à la fois.
  static const double editiqueCacheEvictionTargetRatio = 0.98;

  // ─── Auth/session offline — dégradation graduée (ADR-010 D-08) ────────────────
  /// Seuil J7 : au-delà de `now − last_server_seen_at`, la session passe en
  /// WARNING (saisie OK, bandeau permanent, scellement de documents bloqué).
  static const Duration sessionWarningThreshold = Duration(days: 7);

  /// Seuil J21 : au-delà, la session passe en READ_ONLY (lecture seule,
  /// reconnexion online exigée).
  static const Duration sessionReadOnlyThreshold = Duration(days: 21);

  // ─── Offline sync — contrats miroir backend ──────────────────────────────────
  // État au 2026-07-07 (cf. ETAT_IMPLEMENTATION_Backend_V1.md, OFFLINE_GAP_ANALYSIS.md) :
  //  • LIVRÉS V1.0 (consommables) : GET /api/v1/sync/classrooms (+ attendance,
  //    academics/cours, academics/notes, schedule — à déclarer ici lors de leur
  //    branchement, cf. Phase 1/3 du plan d'alignement).
  //  • NON livrés (V1.1, câblage miroir en attente) : l'agrégat d'inscription, le
  //    référentiel/cohorte/pré-inscriptions et les pulls finance ci-dessous.
  // Câblés côté client conformément aux SPEC_Frontend_*_Offline_V1.

  // ── Offline sync — Inscription (contrat openapi_enrollment_sync.yaml) ──
  // Contrat que le back met en place. Convention app : préfixe /api/v1
  // (le contrat OpenAPI l'abrège en /api).
  //
  // PUSH (commit agrégat) + PULL delta descendant partagent le chemin de la
  // ressource de synchro `syncEnrollmentsEndpoint` (/api/v1/sync/enrollments) :
  //  • POST → commit {enrollment, student, parents} (201/200 = OK, 422 = rejet).
  //  • GET  → delta descendant (curseur updatedSince → 304).
  // Le pull HYDRATANT (agrégats complets, tablette neuve) est servi à part par
  // `syncEnrollmentSnapshotsEndpoint` (/api/v1/sync/enrollments/snapshots).

  /// Plan de synchronisation du porteur de session (ADR-015 D-03) : quels flux
  /// tirer, dans quel ordre, et pourquoi. GET /api/v1/sync/plan.
  ///
  /// Authentifiée mais **sans permission, et jamais 403** — la garder serait
  /// circulaire : il faudrait un droit pour savoir à quoi on a droit. Un compte
  /// sans aucune permission reçoit 200 et le socle : le plan n'est jamais vide.
  /// **Aucun ETag** délibérément — un bump de `userVersion` efface la session au
  /// lieu de déclencher une relecture.
  ///
  /// L'application y déclare le catalogue de flux qu'elle sait lire : sans cette
  /// déclaration, le serveur la prend pour une v1 et tait les flux plus récents.
  static const String syncPlanEndpoint =
      '/api/v1/sync/plan?catalogVersion=$syncCatalogVersion';

  /// La version du catalogue de flux que ce client sait tirer. À avancer avec
  /// celle du serveur, dans la livraison qui apporte les nouveaux flux.
  static const int syncCatalogVersion = 2;

  /// Pull du socle référentiel (années, cycles, niveaux, tarifs, titres de
  /// sections) — **toujours 200, sans ETag** : le socle repart en entier à
  /// chaque pull, et un renommage se voit au pull suivant.
  /// GET /api/v1/sync/referential.
  static const String syncReferentialEndpoint = '/api/v1/sync/referential';

  /// Pull de la cohorte de réinscription N-1 (bornée/statique, ETag/304)
  /// → `ref_previous_year_students`. GET /api/v1/sync/reenrollment-cohort.
  static const String syncReenrollmentCohortEndpoint =
      '/api/v1/sync/reenrollment-cohort';

  /// Pull des préinscriptions en ligne (delta `updatedSince`)
  /// → `ref_pre_enrollments`. GET /api/v1/sync/pre-enrollments.
  static const String syncPreEnrollmentsEndpoint =
      '/api/v1/sync/pre-enrollments';

  /// Pull des inscriptions en ligne (delta maigre `updatedSince`, réconciliation)
  /// + PUSH agrégat idempotent. → `enrollments`. GET/POST /api/v1/sync/enrollments.
  static const String syncEnrollmentsEndpoint = '/api/v1/sync/enrollments';

  /// Pull HYDRATANT des inscriptions (agrégats complets = inscription + élève
  /// canonique + tuteurs) pour reconstituer une tablette neuve (delta
  /// `updatedSince`). GET /api/v1/sync/enrollments/snapshots.
  static const String syncEnrollmentSnapshotsEndpoint =
      '/api/v1/sync/enrollments/snapshots';

  // `syncFinanceTariffsEndpoint` — **RETIRÉ (ADR-015 F8)**. Aucun appelant : la
  // grille tarifaire descend par le bundle référentiel d'Inscription, qui écrit
  // la même table locale `fee_tariffs`.

  /// Pull KEYSET des créances élèves (le plus gros volume ; paginé, résumable,
  /// jeton `cursor` opaque base64url, 304 applicatif). Contrat openapi_billing_sync.
  static const String syncStudentChargesEndpoint =
      '/api/v1/sync/student-charges';

  /// Agrégat paiement offline (contrat openapi_billing_sync) :
  ///  - **POST** = push idempotent de l'encaissement (uuid client honoré) ;
  ///  - **GET** = pull KEYSET des paiements, y compris ceux de l'autre poste de
  ///    perception (anti-divergence de snapshot) — même enveloppe keyset.
  ///
  /// À ne pas confondre avec [createPaymentEndpoint], le POST **en ligne** du
  /// module Facturation (forme à plat), qui reste en service hors offline.
  static const String syncPaymentsEndpoint = '/api/v1/sync/payments';

  /// Correction d'un versement (lot B4 du back) : **POST** idempotent sur
  /// l'`id` de la correction — l'annulation, et le remplaçant s'il y en a un,
  /// en une transaction serveur.
  static const String syncPaymentCorrectionsEndpoint =
      '/api/v1/sync/payment-corrections';

  // ── Offline sync — Boutique (caisse point-de-vente, ADR-020) ──
  /// Agrégat vente boutique :
  ///  - **POST** = push idempotent de la vente et de son panier en un appel
  ///    (uuid client honoré sur `sale.id`) — exige `boutique.sale.write` **et**
  ///    `editique.write`, la soumission scellant le reçu ;
  ///  - **GET** = pull KEYSET des ventes de l'année, dont celles de l'autre
  ///    guichet, jeton `cursor` opaque, 304 applicatif.
  ///
  /// **Le catalogue ne passe pas par ici** : il descend dans la section
  /// `boutiqueArticles` de [syncReferentialEndpoint], caviardée par
  /// `boutique.catalog.read`.
  static const String syncBoutiqueSalesEndpoint = '/api/v1/sync/boutique/sales';

  /// Boutique v2 (contrat §3) : le stock descendu par produit et taille, les
  /// remises et les gestes de stock montés par lots, un résultat chacun.
  static const String syncBoutiqueStockLevelsEndpoint =
      '/api/v1/sync/boutique/stock-levels';
  static const String syncBoutiqueDeliveriesEndpoint =
      '/api/v1/sync/boutique/deliveries';
  static const String syncBoutiqueStockGesturesEndpoint =
      '/api/v1/sync/boutique/stock-gestures';

  /// Boutique v2 (contrat §4), en ligne : tableau de bord, journal et ses
  /// exports, fiche (`{id}`), et l'annulation d'une vente.
  static const String shopDashboardEndpoint = '/api/v1/boutique/v2/dashboard';
  static const String shopSalesEndpoint = '/api/v1/boutique/v2/sales';
  static const String shopSalesPdfEndpoint = '/api/v1/boutique/v2/sales.pdf';
  static const String shopSalesXlsxEndpoint = '/api/v1/boutique/v2/sales.xlsx';
  static const String shopAnomaliesEndpoint = '/api/v1/boutique/v2/anomalies';
  static String shopSaleEndpoint(String saleId) => '$shopSalesEndpoint/$saleId';
  static String shopSaleCancelEndpoint(String saleId) =>
      '/api/v1/boutique/sales/$saleId/cancel';
  static const int shopJournalPageSize = 15;
  static const Duration shopExportTimeout = Duration(seconds: 60);

  /// Réclame (ou réimprime) le reçu de vente scellé — rend les **octets** du
  /// PDF et pose l'en-tête `X-Document-Id`.
  ///
  /// Le scellement fait au push est *best-effort* : l'ACK peut rendre
  /// `documents: []` sur un 201 parfaitement en ligne. Cette route est le
  /// rattrapage immédiat ; le pull des ventes est le rattrapage différé.
  /// Idempotente sous verrou — la rejouer ne brûle pas un second numéro.
  static const String emitBoutiqueSaleReceiptEndpoint =
      '/api/v1/boutique/sales/{saleId}/receipt';

  /// Les ventes de la période, **une ligne par vente**, 10 par page, la plus
  /// récente en tête. Filtrables par `family` **ou** `classId`, jamais les
  /// deux : le serveur refuse le couple en 400. `boutique.sale.read`.
  static const String boutiqueSalesEndpoint = '/api/v1/boutique/sales';

  /// Boutique v2, page Articles et stock (contrat §4) : articles, grille des
  /// prix, reprise d'une année, fiche, mouvements, fournisseurs, catalogue PDF.
  static const String boutiqueArticlesEndpoint = '/api/v1/boutique/articles';
  static const String boutiqueArticleEndpoint =
      '/api/v1/boutique/articles/{id}';
  static const String boutiqueArticleSheetEndpoint =
      '/api/v1/boutique/articles/{id}/sheet';
  static const String boutiquePricesEndpoint = '/api/v1/boutique/prices';
  static const String boutiqueCarryOverEndpoint =
      '/api/v1/boutique/catalog/carry-over';
  static const String boutiqueCatalogPdfEndpoint =
      '/api/v1/boutique/catalog.pdf';
  static const String boutiqueStockMovementsEndpoint =
      '/api/v1/boutique/stock/movements';
  static const String boutiqueStockSuppliersEndpoint =
      '/api/v1/boutique/stock/suppliers';
  static const int boutiqueStockMovementsPageSize = 30;

  /// Délai de réception du rapport des ventes — celui des autres rapports :
  /// le délai de guichet du client expirerait pendant le rendu d'une année.
  static const Duration boutiqueSalesReportTimeout = Duration(seconds: 60);

  // ── Offline sync — Dépenses (registre des frais de fonctionnement) ──
  /// Registre des dépenses :
  ///  - **POST** = état complet d'une dépense, création comme modification
  ///    (uuid client honoré, `201` création / `200` sinon), accusé LWW
  ///    `APPLIED` / `SUPERSEDED` — exige `expense.write` ;
  ///  - **GET** = pull KEYSET du registre de l'école, retraits compris, 304
  ///    applicatif — exige `expense.read`.
  ///
  /// **Les types ne passent pas par ici** : ils descendent à la racine de
  /// [syncReferentialEndpoint] (`expenseTypes`), servis à tout compte.
  static const String syncExpensesEndpoint = '/api/v1/sync/expenses';

  /// Dépenses ▸ Tableau de bord, **calculé par le serveur** (v4) : décaissé,
  /// engagé, reste à payer, par devise, jamais converti. En ligne, sous
  /// `expense.read`. Contrat : `eteelo-backend/DEPENSES_TABLEAU_CONTRAT_BACK.md`.
  static const String expenseDashboardEndpoint =
      '/api/v1/expense-stats/dashboard';

  /// Dépenses ▸ Tableau de bord v2 : salaires compris, points à traiter,
  /// familles et sources. En ligne, sous `expense.read`.
  static const String expenseOverviewEndpoint =
      '/api/v1/expense-stats/overview';

  /// Déclarer une dépense, photo du bon comprise (multipart `declaration` +
  /// `voucher`, v3).
  static const String syncExpenseDeclarationsEndpoint =
      '/api/v1/sync/expenses/declarations';

  /// Octets de la photo du bon d'une dépense (`ETag`, la photo ne change
  /// jamais ; `404` sans photo).
  static const String expenseVoucherEndpoint =
      '/api/v1/expenses/{expenseId}/voucher';

  /// Dépenses v2 §2.4 — les pièces facultatives (devis, facture) : l'envoi
  /// (multipart `id`, `kind`, `authorId`, `file`) et la relecture.
  static const String syncExpenseAttachmentsEndpoint =
      '/api/v1/sync/expenses/{expenseId}/attachments';
  static const String expenseAttachmentEndpoint =
      '/api/v1/expenses/{expenseId}/attachments/{attachmentId}';

  /// Dépenses v2 §2.1 — le bon de sortie, scellé par le serveur.
  static const String expenseDisbursementSlipEndpoint =
      '/api/v1/expenses/{expenseId}/disbursement-slip.pdf';

  /// Retrait (`deleted: true`) ou restauration (`deleted: false`) d'une
  /// dépense — le « Annuler » du toast. Exige `expense.delete` : saisir ne
  /// donne pas le droit de retirer.
  static const String syncExpenseDeletionEndpoint =
      '/api/v1/sync/expenses/{expenseId}/deletion';

  /// Les **sept routes de geste** du circuit de validation (v2).
  ///
  /// Toutes sur `POST …/{expenseId}/<geste>`, toutes idempotentes par l'uuid
  /// du message qu'elles portent : un rejeu rend 200, l'état canonique, et ne
  /// fait pas monter le compteur de relances.
  ///
  /// Chacune a sa propre garde côté serveur — c'est pourquoi le geste est
  /// dans le CHEMIN et non dans un champ du corps : une route unique ferait
  /// dépendre l'autorisation d'une valeur postée.
  static const String syncExpenseDecisionEndpoint =
      '/api/v1/sync/expenses/{expenseId}/decision';
  static const String syncExpensePaymentEndpoint =
      '/api/v1/sync/expenses/{expenseId}/payment';
  static const String syncExpenseReopenEndpoint =
      '/api/v1/sync/expenses/{expenseId}/reopen';

  /// Viser une déclaration — `expense.decide` (v3).
  static const String syncExpenseVisaEndpoint =
      '/api/v1/sync/expenses/{expenseId}/visa';

  /// Signaler une déclaration, motif obligatoire — `expense.decide` (v3).
  static const String syncExpenseFlagEndpoint =
      '/api/v1/sync/expenses/{expenseId}/flag';
  static const String syncExpenseRetractionEndpoint =
      '/api/v1/sync/expenses/{expenseId}/retraction';
  static const String syncExpenseResubmitEndpoint =
      '/api/v1/sync/expenses/{expenseId}/resubmit';
  static const String syncExpenseReminderEndpoint =
      '/api/v1/sync/expenses/{expenseId}/reminder';

  /// Commenter — la seule route du circuit **sans** contrôle de propriété :
  /// c'est ce qui permet au validateur d'écrire dans le fil d'un collègue.
  static const String syncExpenseMessagesEndpoint =
      '/api/v1/sync/expenses/{expenseId}/messages';

  /// Dépenses récurrentes (contrat §10.2) : `{expenseId}` est la dépense
  /// d'origine de la série.
  static const String syncExpenseRecurrenceSkipEndpoint =
      '/api/v1/sync/expenses/{expenseId}/recurrence/skip';
  static const String syncExpenseRecurrenceStopEndpoint =
      '/api/v1/sync/expenses/{expenseId}/recurrence/stop';

  // ── Offline sync — Fichier du personnel (RH) ──
  /// Fiche d'un agent : remontée (POST, idempotente, dernier écrit gagne) et
  /// descente (GET, flux `hr.staff-members`, frise des contrats sans montants).
  static const String syncStaffMembersEndpoint = '/api/v1/sync/staff-members';

  /// Pose d'une période de contrat datée (ajout seul, `hr.pay.write`).
  static const String syncStaffContractsOfMemberEndpoint =
      '/api/v1/sync/staff-members/{staffMemberId}/contracts';

  /// Correction d'une période saisie par erreur (remplaçant atomique).
  static const String syncStaffContractCorrectionsEndpoint =
      '/api/v1/sync/staff-contract-corrections';

  /// Descente des contrats **avec** montants (flux `hr.staff-contracts`,
  /// `hr.pay.read`).
  static const String syncStaffContractsEndpoint =
      '/api/v1/sync/staff-contracts';

  /// Versement d'une pièce (multipart `metadata` + `file`, `hr.document.write`).
  static const String syncStaffDocumentsOfMemberEndpoint =
      '/api/v1/sync/staff-members/{staffMemberId}/documents';

  /// Descente des métadonnées des pièces (flux `hr.staff-documents`).
  static const String syncStaffDocumentsEndpoint =
      '/api/v1/sync/staff-documents';

  // ── RH · Personnel — tableau de bord, en ligne ──
  /// Les chiffres du tableau de bord du personnel, au jour de l'école
  /// (`asOf`), sur les seules fiches déjà remontées. `hr.staff.read`.
  static const String hrStaffStatsEndpoint = '/api/v1/hr/staff-stats';

  /// La liste « Qui sont-ils » : `q`, `category`, `sort` (**obligatoire**),
  /// `page`, `size` (au plus 100) ; forme `{totalElements, page, size,
  /// items}`, comme les ventes de la boutique.
  static const String hrStaffMembersEndpoint = '/api/v1/hr/staff-stats/members';

  /// La même liste en PDF — pièce **LP**, numérotée et horodatée, non
  /// archivée. Mêmes `q`, `category` et `sort`, sans pagination ; plafonnée à
  /// 5 000 agents ; un rendu à la fois (429).
  static const String hrStaffMembersReportEndpoint =
      '/api/v1/hr/staff-stats/members.pdf';

  /// Une page de « Qui sont-ils ».
  static const int hrStaffMembersPageSize = 12;

  /// Délai de réception de la liste du personnel — celui des autres rapports.
  static const Duration hrStaffListReportTimeout = Duration(seconds: 60);

  /// L'attente retenue quand un 429 de la liste n'annonce pas la sienne.
  static const Duration hrStaffListReportRetryFallback = Duration(seconds: 60);

  // ── RH · Présences — statistiques, en ligne (D1) ──
  /// Le tableau de bord d'une période : `from` / `to` (`AAAA-MM-JJ`, 366 jours
  /// au plus, `to` ramené à aujourd'hui). `hr.attendance.read`.
  static const String hrAttendanceStatsEndpoint = '/api/v1/hr/attendance-stats';

  /// Les cartes du tableau de bord des présences qui ne suivent pas la période.
  static const String hrAttendanceOverviewEndpoint =
      '/api/v1/hr/attendance-stats/overview';

  /// Le mois d'un agent : `month=AAAA-MM`, jusqu'au mois courant ; 404 pour un
  /// agent d'une autre école.
  static const String hrAttendanceAgentMonthEndpoint =
      '/api/v1/hr/attendance-stats/staff/{staffMemberId}';

  /// L'année scolaire courante d'un agent, mois par mois.
  static const String hrAttendanceAgentYearEndpoint =
      '/api/v1/hr/attendance-stats/staff/{staffMemberId}/year';

  /// La liste de la fiche individuelle : `month=AAAA-MM` **ou** `scope=year`.
  static const String hrAttendanceProfilesEndpoint =
      '/api/v1/hr/attendance-stats/profiles';

  /// La valeur de `scope` pour l'année scolaire.
  static const String hrAttendanceProfilesYearScope = 'year';

  /// Le récapitulatif d'un mois pour la paie : `month=AAAA-MM`. Les montants
  /// ne sont servis qu'avec `hr.pay.read`.
  static const String hrAttendanceRecapEndpoint =
      '/api/v1/hr/attendance-stats/recap';

  /// Le PDF d'assiduité — pièce **AP**, numérotée et horodatée, non archivée.
  /// Mêmes `from` / `to` que le tableau de bord, plus `q` ; un rendu à la fois
  /// (429).
  static const String hrAttendanceReportEndpoint =
      '/api/v1/hr/attendance-stats.pdf';

  /// Délai de réception du PDF d'assiduité — celui des autres rapports.
  static const Duration hrAttendanceReportTimeout = Duration(seconds: 60);

  /// La liste de la fiche individuelle en PDF (pièce PR), filtrée comme
  /// l'écran.
  static const String hrAttendanceProfilesReportEndpoint =
      '/api/v1/hr/attendance-stats/profiles.pdf';

  /// La fiche de présence d'un agent : le mois (pièce FP scellée si le mois
  /// est clos, provisoire sinon) et l'année (provisoire en V1).
  static const String hrAttendanceAgentMonthSheetEndpoint =
      '/api/v1/hr/attendance-stats/staff/{staffMemberId}.pdf';
  static const String hrAttendanceAgentYearSheetEndpoint =
      '/api/v1/hr/attendance-stats/staff/{staffMemberId}/year.pdf';

  /// L'identifiant d'archive d'une pièce scellée ; absent d'un provisoire.
  static const String documentIdHeader = 'x-document-id';

  /// L'attente retenue quand un 429 du PDF d'assiduité n'annonce pas la
  /// sienne.
  static const Duration hrAttendanceReportRetryFallback = Duration(seconds: 60);

  /// La période précise du tableau de bord des présences s'ouvre sur ces
  /// jours-là jusqu'à aujourd'hui (spec §1 : J−14 → J).
  static const int hrPresenceCustomRangeDays = 14;

  /// Pointage du personnel : remontée d'**un** pointage par requête (POST,
  /// `hr.attendance.write`) et descente (GET, flux `hr.staff-attendance`).
  static const String syncStaffAttendanceEndpoint =
      '/api/v1/sync/staff-attendance';

  /// Gestes de verrou (POST, un par requête : `VALIDATE_DAY`, `REOPEN_DAY`,
  /// `CLOSE_MONTH`) et descente des jours validés et mois clos (GET, flux
  /// `hr.staff-attendance-locks`).
  static const String syncStaffAttendanceLocksEndpoint =
      '/api/v1/sync/staff-attendance-locks';

  /// Réglages du Pointage (PUT, `hr.attendance.manage`, dernier écrit gagne).
  static const String syncStaffAttendanceSettingsEndpoint =
      '/api/v1/sync/staff-attendance-settings';

  /// Pièce jointe d'une justification (multipart `metadata` + `file`,
  /// `hr.attendance.write`), après le pointage justifié.
  static const String syncStaffAttendanceDocumentsOfRecordEndpoint =
      '/api/v1/sync/staff-attendance/{attendanceId}/documents';

  /// Retrait de cette pièce (`DELETE`, `?authorId=`), idempotent.
  static const String syncStaffAttendanceDocumentEndpoint =
      '/api/v1/sync/staff-attendance/{attendanceId}/documents/{documentId}';

  /// Descente de ces pièces, sans octets (`hr.staff-attendance-documents`).
  static const String syncStaffAttendanceDocumentsEndpoint =
      '/api/v1/sync/staff-attendance-documents';

  /// Les octets d'une pièce jointe (`hr.attendance.read`, 404 si retirée).
  static const String staffAttendanceDocumentContentEndpoint =
      '/api/v1/hr/staff-attendance-documents/{documentId}/content';

  /// Octets d'une pièce, à la demande (`ETag` = empreinte SHA-256).
  static const String staffDocumentContentEndpoint =
      '/api/v1/hr/staff-documents/{documentId}/content';

  // ─── Photo de l'élève ───────────────────────────────────────────────────────
  /// Pose (`PUT`, multipart `metadata` + `file`) ou retrait (`DELETE`,
  /// `?removedAt=`) de la photo d'un élève, sous `student.photo.write`. Sous
  /// `/sync` parce que l'outbox les rejoue : la date de prise arbitre.
  static const String syncStudentPhotoEndpoint =
      '/api/v1/sync/students/{studentId}/photo';

  /// Descente keyset des photos (flux `student.photos`, `student.read`).
  static const String syncStudentPhotosEndpoint = '/api/v1/sync/student-photos';

  /// Octets d'une photo, `?size=96|512` (`ETag` = empreinte, 304, 404 sans
  /// photo).
  static const String studentPhotoContentEndpoint =
      '/api/v1/students/{studentId}/photo';

  /// L'hôte des liens de conversation WhatsApp (`https://wa.me/<numéro>`).
  static const String whatsappHost = 'wa.me';

  // ── Offline sync — Paie du personnel (RH) ──
  /// Réglages de paie (PUT, `hr.pay.manage`, dernier écrit gagne) ; ils
  /// descendent avec le socle (section `payrollSettings`).
  static const String syncPayrollSettingsEndpoint =
      '/api/v1/sync/payroll-settings';

  /// Profil de paie d'un agent (POST, `hr.pay.write`, dernier écrit gagne) et
  /// descente (GET, flux `hr.staff-pay-profiles`).
  static const String syncStaffPayProfilesEndpoint =
      '/api/v1/sync/staff-pay-profiles';

  /// Éléments variables d'un agent pour un mois (POST, brouillon seulement).
  static const String syncPayrollVariablesEndpoint =
      '/api/v1/sync/payroll-variables';

  /// Une rubrique de retenue de l'école (POST, `hr.pay.manage`, dernier écrit
  /// gagne par rubrique) ; le catalogue descend avec le socle.
  static const String syncPayrollDeductionTypesEndpoint =
      '/api/v1/sync/payroll-deduction-types';

  /// Suppression d'une rubrique jamais saisie (DELETE, `hr.pay.manage`).
  static const String syncPayrollDeductionTypeEndpoint =
      '/api/v1/sync/payroll-deduction-types/{id}';

  /// Montant d'un agent sur une rubrique et un mois (POST, brouillon
  /// seulement, dernier écrit gagne par ligne).
  static const String syncPayrollDeductionsEndpoint =
      '/api/v1/sync/payroll-deductions';

  /// Taux de versement d'un mois (POST, brouillon seulement, dernier écrit
  /// gagne) — Paie v2.
  static const String syncPayrollPayoutPoliciesEndpoint =
      '/api/v1/sync/payroll-payouts';

  /// Drapeau « priorité » d'un arriéré (POST, dernier écrit gagne) et
  /// descente (GET, flux `hr.payroll-arrear-priorities`) — Paie v2, T9.
  static const String syncPayrollArrearsPrioritiesEndpoint =
      '/api/v1/sync/payroll-arrear-priorities';

  /// Gestes du circuit (POST, un par requête : `SUBMIT`, `RETURN`, `VALIDATE`,
  /// `REOPEN`), idempotents par `gestureId`.
  static const String syncPayrollGesturesEndpoint =
      '/api/v1/sync/payroll-gestures';

  /// Descente des paies, lignes figées comprises (flux `hr.payrolls`).
  static const String syncPayrollsEndpoint = '/api/v1/sync/payrolls';

  /// Descente des résumés des mois clos du Pointage, sous `hr.pay.read`.
  static const String syncStaffAttendanceSummariesEndpoint =
      '/api/v1/sync/staff-attendance-summaries';

  /// Avances : octroi (POST) et descente (GET, flux `hr.salary-advances`).
  static const String syncSalaryAdvancesEndpoint =
      '/api/v1/sync/salary-advances';
  static const String syncSalaryAdvanceCancellationsEndpoint =
      '/api/v1/sync/salary-advance-cancellations';

  /// Versements : un par requête (POST) et descente (GET, flux
  /// `hr.payroll-disbursements`).
  static const String syncPayrollDisbursementsEndpoint =
      '/api/v1/sync/payroll-disbursements';
  static const String syncPayrollDisbursementCancellationsEndpoint =
      '/api/v1/sync/payroll-disbursement-cancellations';

  // Paiements (Paie v2, contrat §4) : brouillon (POST) et descente (GET, flux
  // `hr.payroll-payments`), gestes, déclaration et preuves en multipart,
  // versement d'un agent.
  static const String syncPayrollPaymentsEndpoint =
      '/api/v1/sync/payroll-payments';
  static const String syncPayrollPaymentGesturesEndpoint =
      '/api/v1/sync/payroll-payment-gestures';
  static const String syncPayrollPaymentDeclarationsEndpoint =
      '/api/v1/sync/payroll-payment-declarations';
  static const String syncPayrollPaymentProofsEndpoint =
      '/api/v1/sync/payroll-payments/{id}/proofs';
  static const String payrollPaymentProofEndpoint =
      '/api/v1/hr/payroll-payments/{id}/proofs/{proofId}';
  static const String syncPayrollPaymentDisbursementsEndpoint =
      '/api/v1/sync/payroll-payment-disbursements';

  /// La feuille d'émargement d'un paiement, agents en espèces restant à
  /// verser (contrat §7), sous `hr.pay.read`, en ligne.
  static const String payrollPaymentSignatureSheetEndpoint =
      '/api/v1/hr/payroll-payments/{id}/signature-sheet.pdf';

  // Arriérés créés à la main (contrat §5) : envoi (POST) et descente (GET),
  // déclaration en multipart, gestes, versements (descente seule).
  static const String payrollManualArrearProofEndpoint =
      '/api/v1/hr/payroll-manual-arrears/{id}/proofs/{proofId}';
  static const String syncPayrollManualArrearsEndpoint =
      '/api/v1/sync/payroll-manual-arrears';
  static const String syncPayrollManualArrearDeclarationsEndpoint =
      '/api/v1/sync/payroll-manual-arrear-declarations';
  static const String syncPayrollManualArrearGesturesEndpoint =
      '/api/v1/sync/payroll-manual-arrear-gestures';
  static const String syncPayrollManualArrearProofsEndpoint =
      '/api/v1/sync/payroll-manual-arrears/{id}/proofs';
  static const String syncPayrollManualArrearDisbursementsEndpoint =
      '/api/v1/sync/payroll-manual-arrear-disbursements';

  /// Les versions des réglages de paie (contrat §6), sous `hr.pay.read`.
  static const String payrollSettingsVersionsEndpoint =
      '/api/v1/hr/payroll-settings/versions';

  /// Bulletin de paie scellé (BP) d'un agent, octets PDF ; scellé au premier
  /// appel, après validation seulement.
  static const String payrollPayslipEndpoint =
      '/api/v1/hr/payrolls/{month}/payslips/{staffMemberId}.pdf';

  /// Les bulletins scellés d'un mois validé en un PDF, une page par agent
  /// (Paie v2, T16) — composé par le serveur, sous `hr.pay.read` et
  /// `editique.write`.
  static const String payrollMonthPayslipsEndpoint =
      '/api/v1/hr/payrolls/{month}/payslips.pdf';

  /// L'état de paie d'un mois validé, A4 paysage, signatures économe,
  /// caissier(e) et DG (Paie v2, T16) — composé par le serveur ; 429 tant
  /// qu'un autre long rendu tourne.
  static const String payrollStatementEndpoint =
      '/api/v1/hr/payrolls/{month}/statement.pdf';

  /// La feuille d'émargement des salaires en espèces (`EM`) :
  /// `?amount=DECIDED|REMAINING`, sous `hr.pay.read`, en ligne.
  static const String payrollSignatureSheetEndpoint =
      '/api/v1/hr/payrolls/{month}/signature-sheet.pdf';

  /// La reconnaissance de dette d'une avance ou d'un prêt approuvé ou payé.
  /// `hr.pay.read` ; 422 DEBT_ACKNOWLEDGMENT_UNAVAILABLE avant l'accord.
  static const String debtAcknowledgmentEndpoint =
      '/api/v1/expenses/{id}/debt-acknowledgment.pdf';

  /// Le bulletin provisoire d'un agent (P8) : le gabarit BP sur la ligne
  /// calculée à l'instant, sans numéro ni QR, filigrané « ne vaut pas
  /// bulletin ». `hr.pay.read` seul ; paie non validée seulement (sinon 422
  /// `PAYROLL_ALREADY_VALIDATED`). Rien n'est émis ni rangé.
  static const String payrollPayslipPreviewEndpoint =
      '/api/v1/hr/payrolls/{month}/payslips/{staffMemberId}/preview.pdf';

  /// « Ce que chaque salarié perçoit » (pièce SP, Q7) — sous `hr.pay.read`
  /// seul, sur les mêmes paramètres que l'écran : `filter`
  /// (`ALL` | `OUTSTANDING` | `SETTLED`) et `q` (nom ou fonction). Un brouillon
  /// porte « montants provisoires » ; 429 pendant un autre long rendu.
  static const String payrollDashboardPdfEndpoint =
      '/api/v1/hr/payrolls/{month}/dashboard.pdf';

  /// Le tableau de bord de la paie d'un mois en JSON (P9, Q10) — sous
  /// `hr.pay.read` seul, `no-store`, ni 429 : prévu et réel par devise, net
  /// payé ou non, « ce que chaque salarié perçoit » (mêmes `filter` et `q` que
  /// [payrollDashboardPdfEndpoint]), mois par mois sur 12 mois glissants,
  /// prêts et avances, arriérés. 422 `PAYROLL_MONTH_OUT_OF_RANGE` sur un mois
  /// à venir.
  static const String payrollDashboardEndpoint =
      '/api/v1/hr/payrolls/{month}/dashboard';

  // ── Offline sync — Classe/Présence/Discipline ──
  /// Agrégat d'appel Présence (contrat openapi_attendance_sync 1.2.0) :
  ///  - **POST** = push de l'agrégat `{session, absences[]}` (upsert clé
  ///    naturelle + LWW `updatedAt` ; réponse `lwwOutcome` + `expectedCount`) ;
  ///  - **GET** = pull KEYSET des sessions (absences imbriquées), cadré année,
  ///    jeton `cursor` opaque, 304 applicatif.
  ///
  /// Remplace l'ancien push record-level `POST /api/v1/attendances` (retiré
  /// avec l'écran Présences d'avant la v2).
  static const String syncAttendanceEndpoint = '/api/v1/sync/attendance';

  /// Clôtures de mois de l'appel, par classe (présences des élèves v2) :
  /// POST d'un geste idempotent par `gestureId`, GET keyset.
  static const String syncAttendanceClosuresEndpoint =
      '/api/v1/sync/attendance-closures';

  /// Justifications d'absence déposées par les parents (portail parent,
  /// V182) : GET keyset sous `attendance.amend`.
  static const String syncAttendanceJustificationsEndpoint =
      '/api/v1/sync/attendance-justifications';

  /// La décision de l'école sur une justification : POST d'un geste
  /// idempotent par `gestureId`.
  static const String syncAttendanceJustificationDecisionEndpoint =
      '/api/v1/sync/attendance-justifications/{id}/decision';

  /// Une page d'une copie déposée par un parent (portail parent, V180), sous
  /// `academics.grade.read`, réservée à l'enseignant du cours. `ETag` = son
  /// `sha256`.
  static const String academicsDepotFichierContentEndpoint =
      '/api/v1/academics/evaluations/{evaluationId}/depots/fichiers/{fichierId}/contenu';

  /// La pièce jointe d'une justification, hors `/sync`. `ETag` = son `sha256`.
  static const String attendanceJustificationFileEndpoint =
      '/api/v1/attendance-justifications/{id}/file';

  /// Pull KEYSET des `ref_classrooms` (CB-2, re-contracté 2026-07-27 —
  /// remplace l'ancien contrat bundlé `updatedSince`/`serverCursor`) :
  /// `KeysetPage<ClassroomSyncView>` (`nextCursor`/`nextWatermark`/`hasMore`),
  /// jeton `cursor` opaque, 304 applicatif. Query : `academicYearId`, `cursor`,
  /// `limit`. Ressource **indépendante** de [syncClassroomMembersEndpoint] (curseur
  /// séparé, pas de synchro artificielle entre les deux flux).
  static const String syncClassroomsEndpoint = '/api/v1/sync/classrooms';

  /// Le registre des disparitions (V121) : ce qui a été supprimé, ou a quitté la
  /// portée de ce poste. Servi **sans garde de permission**, comme le socle
  /// référentiel — tout profil détient localement quelque chose qui peut être
  /// supprimé, et le garder derrière un droit laisserait aveugle exactement le
  /// profil qui ne l'a pas. Sans année en paramètre : une disparition n'en a pas.
  static const String syncTombstonesEndpoint = '/api/v1/sync/tombstones';

  /// Pull KEYSET du roster (`ref_classroom_members`), même contrat que
  /// [syncClassroomsEndpoint] mais ressource indépendante (curseur séparé,
  /// ACTIVE+INACTIVE — la sortie d'un élève doit se propager au cache).
  static const String syncClassroomMembersEndpoint =
      '/api/v1/sync/classroom-members';

  /// Volet transfert du module Classe (contrat openapi_classroom_sync 1.1.0) :
  ///  - **POST** = push de l'événement de transfert (régime A, idempotent sur
  ///    `transfer.id` ; réponse = appartenance canonique + compteurs des 2
  ///    classes recalculés). 201 créé ≡ 200 rejeu, les deux succès ;
  ///  - **GET** = pull KEYSET des transferts de l'année (dont ceux faits online
  ///    par le conseil pédagogique), cadré année, jeton `cursor` opaque, 304
  ///    applicatif. Indispensable au dénominateur d'assiduité par intervalles.
  static const String syncClassroomTransfersEndpoint =
      '/api/v1/sync/classroom-transfers';

  /// Mouvements de classe (Classes v2) :
  ///  - **POST** = un geste, un lot d'au plus 500 élèves, idempotent sur
  ///    `movement.id` ;
  ///  - **GET** = l'historique de l'année, keyset (`classroom.read`).
  static const String syncClassroomMovementsEndpoint =
      '/api/v1/sync/classroom-movements';

  /// Désactivation d'élèves (flux `enrollment.suspensions`) :
  ///  - **POST** = désactiver, geste identifié par son uuid, rejouable ; le
  ///    corps rendu est l'état canonique de l'inscription
  ///    (`enrollment.suspend`). 409 `ENROLLMENT_NOT_YET_SYNCED` = attente,
  ///    422 = refus terminal ;
  ///  - **GET** = pull KEYSET des périodes de l'année, ouvertes et fermées
  ///    (`enrollment.read`).
  /// Journal du dossier d'un élève (Dossier v2, contrat §2.4) : pull KEYSET
  /// sous `enrollment.read`, même portée par année que `/sync/enrollments`.
  static const String syncEnrollmentDossierEventsEndpoint =
      '/api/v1/sync/enrollment-dossier-events';

  /// Réinscription d'une classe en lot (refonte Inscriptions v1, R23).
  static const String syncReenrollmentsEndpoint = '/api/v1/sync/reenrollments';

  /// Issue N-1 posée à la main (ajourné…), refonte Inscriptions v1, R24.
  static const String syncEnrollmentOutcomesEndpoint =
      '/api/v1/sync/enrollment-outcomes';

  static const String syncEnrollmentSuspensionsEndpoint =
      '/api/v1/sync/enrollment-suspensions';

  /// Marques « à renvoyer » (Recouvrement v3, § 2.1) : `POST` d'un lot de
  /// gestes (`finance.recovery.write`), `GET` du flux keyset par année
  /// (`finance.charge.read`).
  static const String syncRecoveryMarksEndpoint = '/api/v1/sync/recovery-marks';

  /// Remboursements à faire (Finances v2, §1.6), annulés compris : mêmes
  /// droits que les créances.
  static const String syncRefundDuesEndpoint = '/api/v1/sync/refund-dues';

  /// Promesses de paiement (§ 2.2) : mêmes droits que les marques.
  static const String syncPaymentPromisesEndpoint =
      '/api/v1/sync/payment-promises';

  /// Réactiver un élève désactivé : ferme la période ouverte de l'inscription,
  /// quelle que soit la tablette qui l'a posée (`enrollment.suspend`).
  static const String syncEnrollmentReactivationsEndpoint =
      '/api/v1/sync/enrollment-suspensions/reactivations';

  /// Correction du niveau d'un élève inscrit (`enrollment.level.correct`) :
  /// **POST** d'un geste identifié par son uuid, rejouable (201 appliqué, 200
  /// rejeu, même corps). Le corps rendu est l'état canonique : inscription,
  /// créances, créances supprimées, membre de classe. Seul 409 :
  /// `ENROLLMENT_NOT_YET_SYNCED` (attente) ; tout autre refus est un 422
  /// terminal.
  static const String syncEnrollmentLevelCorrectionsEndpoint =
      '/api/v1/sync/enrollment-level-corrections';

  /// Volet Discipline offline (contrat openapi_discipline_sync 1.1.0) :
  ///  - **POST** = push de l'agrégat `{case, comments[]}` (upsert 200) : le FAIT
  ///    insert-only (régime A, uuid honoré), le TRAITEMENT `status`/`sanction`
  ///    gardé par LWW `clientUpdatedAt`, les commentaires append-only ; la réponse
  ///    porte `lwwOutcome` (APPLIED/SUPERSEDED) + l'état canonique ;
  ///  - **GET** = pull KEYSET des cas de l'année (commentaires imbriqués), cadré
  ///    année, jeton `cursor` opaque, 304 applicatif.
  ///
  /// Remplace côté offline l'ancien couple [disciplinaryCasesEndpoint] (POST) +
  /// [disciplinaryCaseByIdEndpoint] (PUT) : chemin unique upsert, sémantique LWW.
  static const String syncDisciplinaryCasesEndpoint =
      '/api/v1/sync/disciplinary-cases';

  // ── Offline sync — Notes / Cours (contrat PLAN_notes_cours_offline) ──
  // Frontière ADR-006 : seules la SAISIE (évaluation régime A, note régime C)
  // et sa RÉFÉRENCE (cours, emploi du temps) transitent ; bulletin, rang et
  // résultats « live » restent serveur. 5 pulls keyset (lecture seule) + 2
  // ingest. Jeton `cursor` opaque, `KeysetPage`, 304 applicatif sur cycle vide.

  /// Pull KEYSET des cours du prof connecté (réf, lecture seule). Scope
  /// **enseignant dérivé du token** (email, insensible à la casse — commit back
  /// `1ec6be3`), jamais de `classroomId` côté client. Query : `cursor`, `limit`.
  /// `404` = compte non lié à un enseignant. → `ref_cours`.
  static const String syncAcademicsCoursEndpoint =
      '/api/v1/sync/academics/cours';

  /// Pull KEYSET **et** ingest des évaluations (régime A, insert-only) :
  ///  - **GET** = delta keyset des évaluations d'un cours (`coursId`, `cursor`,
  ///    `limit`) → `evaluation` ;
  ///  - **POST** = push idempotent d'une évaluation (uuid client honoré) :
  ///    200 rejeu / 201 créée.
  static const String syncAcademicsEvaluationsEndpoint =
      '/api/v1/sync/academics/evaluations';

  /// Pull KEYSET **et** ingest des notes (régime C, upsert clé naturelle + LWW) :
  ///  - **GET** = delta keyset des notes d'un cours (`coursId`, `cursor`,
  ///    `limit`) → `note_evaluation` (curseur INDÉPENDANT de celui des
  ///    évaluations — split assumé) ;
  ///  - **POST** = push d'un lot de notes d'une évaluation ; réponse = **outcome
  ///    par ligne** (APPLIED / SUPERSEDED / REJECTED:PERIODE_CLOSE|INVALID) +
  ///    l'état serveur. Toujours 200.
  static const String syncAcademicsNotesEndpoint =
      '/api/v1/sync/academics/notes';

  /// Le sujet d'une évaluation, remplacé d'un bloc (cadre + questions +
  /// maximum ?) — dernier enregistrement gagnant sur `clientUpdatedAt`.
  static const String syncAcademicsEvaluationSujetEndpoint =
      '/api/v1/sync/academics/evaluations/{evaluationId}/sujet';

  /// La fiche d'une évaluation (type, date, poids, période, titre, chapitres),
  /// envoyée entière — dernier enregistrement gagnant.
  static const String syncAcademicsEvaluationCadreEndpoint =
      '/api/v1/sync/academics/evaluations/{evaluationId}/cadre';

  /// Annoncer une évaluation aux parents, ou la remettre en brouillon.
  static const String syncAcademicsEvaluationAnnonceEndpoint =
      '/api/v1/sync/academics/evaluations/{evaluationId}/annonce';

  /// Une impression ou un partage de la copie (journal, insert seul).
  static const String syncAcademicsEvaluationCopieLogEndpoint =
      '/api/v1/sync/academics/evaluations/{evaluationId}/copie-log';

  /// Publier (`POST`) ou retirer (`DELETE`) le sujet, le corrigé ou les
  /// notes — **en ligne**, jamais rejoué : publier envoie un WhatsApp.
  static const String syncAcademicsEvaluationPublicationEndpoint =
      '/api/v1/sync/academics/evaluations/{evaluationId}/publications/{kind}';

  // ── Programme de cours (chapitres) — contrat proposé, P0 à confirmer ──
  //
  // Toutes les écritures de la tablette passent sous `/sync`, avec des
  // identifiants créés par la tablette. Un 403 `COURS_NOT_OWNED` dit que le
  // cours n'est plus au professeur ; un 409 `CHAPITRE_NOT_YET_SYNCED` qu'un
  // enfant (note, ressource, ordre, évaluation) est arrivé avant son chapitre.

  /// **GET** = delta keyset des chapitres d'un cours (`coursId`, `cursor`,
  /// `limit`), chapitre entier (fiche + notes + ressources) ;
  /// **POST** = envoi de la fiche (le dernier enregistrement gagne) — 201 créé,
  /// 200 avec la fiche retenue et son verdict, 410 si supprimé entre-temps.
  static const String syncAcademicsChapitresEndpoint =
      '/api/v1/sync/academics/chapitres';

  /// Les programmes de l'enseignant, entiers, sous ETag (Cours v2).
  static const String syncTeacherProgrammesEndpoint =
      '/api/v1/sync/academics/programmes';

  /// Ses préparations, puis le contenu de ses leçons (un seul curseur chacun).
  static const String syncPreparationsEndpoint =
      '/api/v1/sync/academics/preparations';
  static const String syncLeconVersionsEndpoint =
      '/api/v1/sync/academics/lecon-versions';

  /// Les leçons non traitées et leur réponse, cours par cours.
  static const String syncLeconSuivisEndpoint =
      '/api/v1/sync/academics/lecon-suivis';

  /// Visas, remarques et relances de la direction, et les réponses (`/reponses`,
  /// `/lectures`).
  static const String syncJournalReviewEndpoint =
      '/api/v1/sync/academics/journal-suivi';

  /// Les objectifs cochés, cours par cours.
  static const String syncObjectifsAtteintsEndpoint =
      '/api/v1/sync/academics/objectifs-atteints';

  /// **POST** = un chapitre ajouté par l'enseignant, entier.
  static const String syncProgrammeChapitresEndpoint =
      '/api/v1/sync/academics/programme-chapitres';

  /// **DELETE** = supprimer un chapitre (204, rejouable).
  static const String syncAcademicsChapitreEndpoint =
      '/api/v1/sync/academics/chapitres/{chapitreId}';

  /// **PUT** = réordonner les chapitres d'un cours (liste complète des ids).
  static const String syncAcademicsChapitresOrdreEndpoint =
      '/api/v1/sync/academics/cours/{coursId}/chapitres-ordre';

  /// **POST** = ajouter une note de séance.
  static const String syncAcademicsChapitreNotesEndpoint =
      '/api/v1/sync/academics/chapitre-notes';

  /// **DELETE** = supprimer une note de séance (204, rejouable).
  static const String syncAcademicsChapitreNoteEndpoint =
      '/api/v1/sync/academics/chapitre-notes/{noteId}';

  /// **PUT** (multipart `metadata` + `file`) = joindre une ressource ;
  /// **DELETE** = la retirer.
  static const String syncAcademicsChapitreRessourceEndpoint =
      '/api/v1/sync/academics/chapitres/{chapitreId}/ressources/{ressourceId}';

  /// Journal de classe — **GET** = delta keyset des entrées d'un cours
  /// (`coursId`, `cursor`, `limit`) ; **POST** = envoi d'une entrée
  /// `{authorId, entry}`, accusé `{entry, lwwOutcome}` (201 créée, 200 sinon).
  /// Pas de `DELETE` : vider une séance envoie ses champs vides.
  static const String syncAcademicsJournalEndpoint =
      '/api/v1/sync/academics/journal';

  /// **GET** = les octets d'une ressource-document, à la demande (`ETag`).
  static const String academicsChapitreRessourceContentEndpoint =
      '/api/v1/academics/chapitres/{chapitreId}/ressources/{ressourceId}/contenu';

  /// **GET** = programme d'un cours, en ligne (lecture de la direction).
  static const String academicsCoursChapitresEndpoint =
      '/api/v1/academics/cours/{coursId}/chapitres';

  /// **GET** = la journée d'un professeur dans son journal (`teacherId`,
  /// `date`), en ligne — la lecture de la direction.
  static const String academicsJournalEndpoint = '/api/v1/academics/journal';

  /// Les programmes de l'école, réglés par la direction
  /// (`academics.programme.manage`), en ligne.
  static const String academicsProgrammesEndpoint =
      '/api/v1/academics/programmes';

  /// Les journaux de classe de tous les enseignants, suivis par la direction
  /// (`academics.journal.review`), en ligne.
  static const String academicsTeacherJournalsEndpoint =
      '/api/v1/academics/journaux';

  /// Les cours d'une classe, l'enseignant et les heures d'un cours
  /// (`academics.course.write`), en ligne.
  static String academicsClassCoursesEndpoint(String classroomId) =>
      '/api/v1/academics/classes/$classroomId/cours';
  static String academicsCourseTeachersEndpoint(String courseId) =>
      '/api/v1/academics/cours/$courseId/enseignants';
  static String academicsCourseAssignmentEndpoint(String courseId) =>
      '/api/v1/academics/cours/$courseId/affectation';
  static String academicsCourseStopEndpoint(String courseId) =>
      '/api/v1/academics/cours/$courseId/arret';

  /// Les évaluations d'une classe, d'un cours, puis une évaluation, vues par la
  /// direction (`academics.evaluation.review`), en ligne.
  static String academicsClassEvaluationsEndpoint(String classroomId) =>
      '/api/v1/academics/classes/$classroomId/evaluations';
  static String academicsCourseEvaluationsFollowUpEndpoint(String courseId) =>
      '/api/v1/academics/cours/$courseId/evaluations/suivi';
  static String academicsEvaluationFollowUpEndpoint(String evaluationId) =>
      '/api/v1/academics/evaluations/$evaluationId/suivi';

  /// Les gestes de la direction (`academics.evaluation.manage`) : ce que
  /// l'assistant doit savoir, créer, modifier, annoncer.
  static String academicsEvaluationPreparationEndpoint(String courseId) =>
      '/api/v1/academics/cours/$courseId/evaluations/preparation';
  static const String academicsDirectionEvaluationsEndpoint =
      '/api/v1/academics/evaluations/direction';
  static String academicsDirectionEvaluationEndpoint(String evaluationId) =>
      '/api/v1/academics/evaluations/$evaluationId/direction';
  static String academicsDirectionAnnouncementEndpoint(String evaluationId) =>
      '/api/v1/academics/evaluations/$evaluationId/direction/annonce';

  /// **GET** = les enseignants de l'école, par nom (`teacher.read`).
  static const String teachersEndpoint = '/api/v1/teachers';

  /// La fiche enseignant du compte connecté : `{teacherId}`, nul sans fiche
  /// (`classroom.read`).
  static const String currentTeacherEndpoint = '/api/v1/teachers/me';

  /// **GET** = un chapitre entier, en ligne (lecture de la direction).
  static const String academicsChapitreEndpoint =
      '/api/v1/academics/chapitres/{chapitreId}';

  /// Pull du **bundle** grille & périodes (réf de saisie, lecture seule),
  /// cadré **enseignant dérivé du token**. Mécanisme **ETag applicatif**
  /// (`If-None-Match` → `200` + en-tête `ETag` + corps, ou `304` sans corps) —
  /// **pas** keyset, non paginé. `404` = compte non lié à un enseignant.
  /// Contenu : branches, lignes de barème (plafonds `maxJournalierParSousPeriode`/
  /// `maxExamenParPeriodeScolaire` nullable), chapitres (`contenu` omis),
  /// périodes/sous-périodes à plat avec statut de clôture. → `ref_branche`,
  /// `ref_ligne_bareme`, `ref_chapitre`, `ref_periode`, `ref_sous_periode`
  /// (remplacement d'ensemble à chaque `200`).
  static const String syncAcademicsGradesReferentialEndpoint =
      '/api/v1/sync/academics/grades-referential';

  /// Toute l'année d'une classe pour la saisie des notes, sous
  /// `academics.grade.enter`. `ETag` et `304` comme `grades-referential`.
  static const String cotesClasseEndpoint = '/api/v1/academics/cotes';

  /// **POST** : l'envoi d'un lot de cotes, 200 lignes au plus, un résultat par
  /// ligne (LWW sur `updatedAt`), sous `academics.grade.enter`.
  /// **GET** : les cotes d'un cours en keyset pour la tablette de l'enseignant,
  /// sous `academics.grade.read` (403 `COURS_NOT_OWNED` hors de ses cours).
  static const String syncAcademicsCotesEndpoint =
      '/api/v1/sync/academics/cotes';

  /// Pull KEYSET de la trame horaire de l'école (réf, lecture seule). Scope
  /// école résolu par le JWT. Query : `cursor`, `limit`. → `ref_time_slots`.
  static const String syncScheduleTimeSlotsEndpoint =
      '/api/v1/sync/schedule/time-slots';

  /// Pull KEYSET des séances récurrentes de l'année (réf, lecture seule ; labels
  /// dénormalisés). Scope **enseignant dérivé du token** + année (commit back
  /// `1ec6be3`). Query : `academicYearId`, `cursor`, `limit`. `404` = compte non
  /// lié à un enseignant. → `ref_recurring_sessions`.
  static const String syncScheduleSessionsEndpoint =
      '/api/v1/sync/schedule/sessions';

  // ── Communication — communiqués aux parents (en ligne seulement) ──
  // Le statut ne bouge que par une route de geste ; `PUT` ne touche que le
  // contenu. Chaque geste porte la `version` vue et rend le communiqué entier.

  /// **GET** = les communiqués de l'année (`academicYearId`, annulés exclus) ;
  /// **POST** = un brouillon dont l'`id` est un UUID de la tablette.
  static const String announcementsEndpoint = '/api/v1/announcements';

  /// **GET** = un communiqué ; **PUT** = son contenu.
  static const String announcementEndpoint = '/api/v1/announcements/{id}';

  /// **POST** = un geste (`schedule`, `unschedule`, `send`, `cancel`).
  static const String announcementGestureEndpoint =
      '/api/v1/announcements/{id}/{gesture}';

  /// **GET** `?cursor&limit` = les communiqués envoyés qui ont laissé un
  /// message pour l'élève, du plus récent au plus ancien (Recouvrement v3).
  static const String announcementStudentDeliveriesEndpoint =
      '/api/v1/announcements/students/{studentId}/deliveries';

  /// **POST** `{audience}` = la portée à l'instant, et `whatsappEnabled`.
  static const String announcementReachEndpoint = '/api/v1/announcements/reach';

  /// **GET** `?q=` = huit élèves actifs au plus (deux caractères au moins).
  static const String announcementAudienceStudentsEndpoint =
      '/api/v1/announcements/audience/students';

  /// **GET** / **POST** = les modèles de l'école.
  static const String announcementTemplatesEndpoint =
      '/api/v1/announcement-templates';

  /// **PUT** / **DELETE** = un modèle.
  static const String announcementTemplateEndpoint =
      '/api/v1/announcement-templates/{id}';

  // ── Trésorerie (en ligne seulement — contrat PR back #222) ────────────────

  /// **GET** = les caisses de l'école ; **POST** = créer la caisse d'une
  /// devise (promoteur).
  static const String treasuryCashRegistersEndpoint =
      '/api/v1/treasury/cash-registers';

  /// Les coupures de chaque devise, de la plus grande à la plus petite : une
  /// aide de saisie (Configuration ▸ « Par billetage »).
  static const String treasuryDenominationsEndpoint =
      '/api/v1/treasury/denominations';

  /// **GET** = l'historique des ajustements d'une caisse ; **POST** = ajuster
  /// le montant qu'elle détient (promoteur).
  static const String treasuryCashRegisterAdjustmentsEndpoint =
      '/api/v1/treasury/cash-registers/{registerId}/adjustments';

  /// **GET** = une journée de caisse, caisse par caisse.
  static const String treasuryDayEndpoint = '/api/v1/treasury/days/{date}';

  // ── Carnet de reçus et tablettes (audit FAC-01, contrat S1) ──────────────
  /// Enregistrer une tablette (direction, `finance.device.enroll`).
  static const String financeDevicesEndpoint = '/api/v1/finance/devices';

  /// Révoquer une tablette de l'école (POST, direction) : `{reason}`.
  static String financeDeviceRevocationEndpoint(String deviceId) =>
      '$financeDevicesEndpoint/$deviceId/revocation';

  /// Réserver une plage (POST) ; les plages ouvertes d'une tablette (GET).
  static const String receiptRangesEndpoint = '/api/v1/sync/receipt-ranges';

  /// Clore une plage (`RETURNED`), idempotent.
  static const String receiptRangeClosureEndpoint =
      '/api/v1/sync/receipt-ranges/{rangeId}/closure';

  /// Déclarer des numéros non utilisés.
  static const String receiptVoidsEndpoint = '/api/v1/sync/receipt-voids';

  /// **GET** = les mouvements d'une caisse sur une journée (`registerId`,
  /// `direction` facultatif).
  static const String treasuryDayMovementsEndpoint =
      '/api/v1/treasury/days/{date}/movements';

  /// **POST** = clôturer une caisse aujourd'hui (« Oui » / « Non »).
  static const String treasuryDayClosuresEndpoint =
      '/api/v1/treasury/days/{date}/closures';

  /// **POST** = répondre à une ligne arrivée après une clôture (R19).
  static const String treasuryAfterClosureConfirmationEndpoint =
      '/api/v1/treasury/movements/{movementId}/after-closure-confirmation';

  /// **POST** = rouvrir la clôture du jour (promoteur, R20).
  static const String treasuryClosureReopeningEndpoint =
      '/api/v1/treasury/closures/{closureId}/reopening';

  /// **GET** `?from=&to=` (dates de l'école, incluses) = une semaine ou un
  /// mois de l'écran de clôture (B7) : totaux par caisse, puis une ligne par
  /// journée écoulée, la plus récente en tête. `400 INVALID_RANGE`.
  static const String treasuryPeriodsEndpoint = '/api/v1/treasury/periods';

  /// **GET** = combien chaque caisse détient maintenant (tableau de bord,
  /// A2) : solde, variation du jour, 8 derniers jours, clôture du jour.
  /// `404` sans année scolaire courante.
  static const String treasuryOverviewEndpoint = '/api/v1/treasury/overview';

  /// **GET** `?period=TODAY|WEEK|MONTH|YEAR|CUSTOM&from=&to=` = le solde de
  /// chaque caisse sur la période, en tranches choisies par le serveur (R5).
  /// `400 INVALID_RANGE`.
  static const String treasuryEvolutionEndpoint = '/api/v1/treasury/evolution';

  /// **GET** `?kind=DAILY|WEEKLY|MONTHLY|YEARLY&page=&size=` = les rapports
  /// d'un type, le plus récent en tête ; **POST** `{from, to}` = le rapport
  /// d'une plage (rien n'est créé, idempotent ; `400 INVALID_RANGE`).
  static const String treasuryReportsEndpoint = '/api/v1/treasury/reports';

  /// **GET** = un rapport décodé de son id, avec son statut du moment.
  static const String treasuryReportEndpoint =
      '/api/v1/treasury/reports/{reportId}';

  /// **GET** `?format=pdf|xlsx` = le fichier, généré à chaque appel ;
  /// `X-Report-Status: FINAL|PROVISIONAL`, `429` si un autre rendu PDF tourne.
  static const String treasuryReportFileEndpoint =
      '/api/v1/treasury/reports/{reportId}/file';

  /// Le nombre de rapports par page de la liste (A5).
  static const int treasuryReportsPageSize = 8;

  /// Les signataires imprimés au pied des rapports (GET `treasury.read`, PUT
  /// `treasury.register.write`, V212) — en ligne seulement.
  static const String treasuryReportSignatoriesEndpoint =
      '/api/v1/treasury/report-signatories';

  /// **GET** (keyset) = les clôtures de caisse de l'école, réouvertures
  /// comprises (flux `treasury.closures`, `treasury.read`) : la tablette
  /// arrête l'encaissement en espèces d'une devise close aujourd'hui (R11).
  static const String syncTreasuryClosuresEndpoint =
      '/api/v1/sync/treasury/closures';

  /// **GET** (keyset) = les grilles horaires de l'école, récréation comprise
  /// (flux `schedule.time-grids`, `schedule.read`, EDT-1).
  static const String syncScheduleTimeGridsEndpoint =
      '/api/v1/sync/schedule/time-grids';

  /// **GET** (bundle, ETag) = le programme de chaque classe de l'année
  /// (flux `schedule.programmes`, `schedule.write`, EDT-2).
  static const String syncScheduleProgrammesEndpoint =
      '/api/v1/sync/schedule/programmes';

  /// **GET** (keyset) = les en-têtes d'emploi du temps des classes
  /// (flux `schedule.timetables`, EDT-6).
  static const String syncScheduleTimetablesEndpoint =
      '/api/v1/sync/schedule/timetables';

  /// **GET** (keyset) = les cases publiées (et en brouillon sous
  /// `schedule.write`) de toutes les classes (flux `schedule.timetable-cells`).
  static const String syncScheduleTimetableCellsEndpoint =
      '/api/v1/sync/schedule/timetable-cells';

  /// **POST** = le lot des gestes de brouillon (START, CELL, ABANDON).
  static const String syncScheduleDraftCellsEndpoint =
      '/api/v1/sync/schedule/draft-cells';

  /// **POST** `{revision}` = publier le brouillon d'une classe.
  static String timetablePublishEndpoint(String classroomId, String draftId) =>
      '/api/v1/schedule/classrooms/$classroomId/timetable/draft/$draftId/publish';

  /// **GET** `?version=` = la pièce `ET` de la version publiée (EDT-10, PR back
  /// à venir) : A4 paysage, numérotée et horodatée, non archivée — composée
  /// par l'éditique du serveur, jamais sur l'appareil. Sous `schedule.read`.
  /// 422 `TIMETABLE_VERSION_CHANGED` (version dépassée : re-tirer l'en-tête),
  /// 422 `TIMETABLE_NOT_PUBLISHED`.
  static String timetablePdfEndpoint(String classroomId) =>
      '/api/v1/schedule/classrooms/$classroomId/timetable.pdf';

  /// Le rendu d'une page A4 : le délai de guichet n'y suffirait pas toujours.
  static const Duration timetablePdfTimeout = Duration(seconds: 60);

  // ── Calendrier scolaire (contrat figé avec le back le 2026-11-19) ──
  /// **GET** (keyset) = les cadres nationaux publiés des années de l'école,
  /// une ligne par cadre (flux `calendar.framework`, `calendar.read`).
  static const String syncCalendarFrameworkEndpoint =
      '/api/v1/sync/calendar/framework';

  /// **GET** (keyset) = les en-têtes des calendriers de l'école ; un brouillon
  /// seulement pour un droit d'écriture (flux `calendar.calendars`).
  static const String syncCalendarCalendarsEndpoint =
      '/api/v1/sync/calendar/calendars';

  /// **GET** (keyset) = les événements de l'école, suppressions en
  /// `deleted:true` (flux `calendar.events`).
  static const String syncCalendarEventsEndpoint =
      '/api/v1/sync/calendar/events';

  /// **POST** = le lot des gestes sur les événements, un résultat par ligne
  /// (APPLIED / SUPERSEDED / REJECTED). Même chemin que le flux descendant.
  static const String syncCalendarEventsPushEndpoint =
      '/api/v1/sync/calendar/events';

  /// **GET** = les calendriers et `creatableYears` ; **POST** `{id, yearLabel}`
  /// = créer un brouillon (`calendar.publish`).
  static const String calendarCalendarsEndpoint = '/api/v1/calendar/calendars';

  /// **POST** `{targetId, natures}` = dupliquer vers l'année suivante.
  static String calendarDuplicateEndpoint(String id) =>
      '$calendarCalendarsEndpoint/$id/duplicate';

  /// **DELETE** `?revision=` = supprimer un brouillon jamais publié.
  static String calendarEndpoint(String id) => '$calendarCalendarsEndpoint/$id';

  /// **POST** `{revision}` = publier.
  static String calendarPublishEndpoint(String id) =>
      '$calendarCalendarsEndpoint/$id/publish';

  /// **GET** = le document officiel du ministère joint au cadre publié de
  /// l'année (`application/pdf`, servi tel quel, `calendar.read`) ; 404 sans
  /// document ou sans cadre publié.
  static String calendarFrameworkDocumentEndpoint(String yearLabel) =>
      '/api/v1/calendar/frameworks/${Uri.encodeComponent(yearLabel)}/document';

  /// **GET** (web, même hôte que l'application) = la version déployée,
  /// écrite par `flutter build web` : `{version, build_number, …}`.
  static const String webVersionManifestPath = 'version.json';

  /// Cadence à laquelle un onglet ouvert regarde si une nouvelle version a été
  /// déployée : un poste de caisse reste ouvert des jours.
  static const Duration webVersionCheckInterval = Duration(minutes: 10);

  // ── Mise à jour des postes de bureau ────────────────────────────────────
  /// Dernière version publiée pour la plateforme ; lecture publique, le
  /// canal est celui du back.
  static const String desktopReleaseLatestEndpoint =
      '/api/v1/app-releases/desktop/latest';

  /// Seul préfixe de téléchargement accepté : les releases du dépôt.
  static const String desktopUpdateDownloadPrefix =
      'https://github.com/juneMOke/schoolapp-flutter/releases/download/';

  /// Clés publiques Ed25519 (32 octets, base64) qui signent les fiches de
  /// version, PAR CANAL : une clé de staging, plus exposée, ne peut pas signer
  /// pour la prod. Les clés privées ne vivent que dans les secrets de
  /// l'environnement GitHub correspondant (`DESKTOP_UPDATE_SIGNING_KEY`) ;
  /// la CI vérifie sa signature contre `scripts/release/public_keys/<canal>.b64`,
  /// copie de ces valeurs. Une nouvelle clé s'ajoute ici une version AVANT de
  /// signer avec elle.
  static const Map<String, List<String>> desktopUpdatePublicKeys = {
    'prod': ['A+lBnwmZ0JoLvcRpZ3qN46OC8C4yI3mdN0/Xns48c4Q='],
    'staging': ['RtSxJuTchxKab2nnQ62BDPnR/jWLMHBEs1yZJn3rsWQ='],
  };

  /// Cadence de vérification tant que l'application reste ouverte.
  static const Duration desktopUpdateCheckInterval = Duration(hours: 6);

  /// Attente maximale de la synchronisation avant d'installer.
  static const Duration desktopUpdateOutboxDrainTimeout = Duration(seconds: 30);

  /// Délai de téléchargement d'un installateur (20 à 35 Mo sur la connexion
  /// d'une école).
  static const Duration desktopUpdateDownloadTimeout = Duration(minutes: 15);

  /// Délai maximal de chaque étape de l'installation sous Linux (décompression,
  /// `install.sh`).
  static const Duration desktopUpdateInstallTimeout = Duration(minutes: 5);

  /// Cadence à laquelle la progression d'un téléchargement fait par Windows
  /// (PowerShell) est relue sur le disque.
  static const Duration desktopUpdateProgressPollInterval = Duration(
    milliseconds: 500,
  );

  // ── Finances v2 · tableau de bord ──────────────────────────────────────────
  // Contrat `eteelo-backend-v2/FINANCES_V2_CONTRAT_BACK.md` §3 : routes neuves
  // sous `/finance-stats/fees/v2`, les routes v1 restent jusqu'à la bascule.

  /// Caisses, mobile money, équivalent, « À traiter », rythme, rubriques,
  /// frais réglés, repères, derniers reçus — sous `finance.stats.read`.
  static const String finDashDashboardEndpoint =
      '/api/v1/finance-stats/fees/v2/dashboard';

  /// Le journal de caisse ; ⚠️ `finance.stats.read` **et**
  /// `finance.payment.read` (ses lignes portent des noms).
  static const String finDashPaymentsEndpoint =
      '/api/v1/finance-stats/fees/v2/payments';

  /// Pièce RP sur les mêmes filtres ; 429 `Retry-After`, `REPORT_LINE_CAP`.
  static const String finDashPaymentsPdfEndpoint =
      '/api/v1/finance-stats/fees/v2/payments.pdf';

  /// Classeur du journal, sans plafond de lignes.
  static const String finDashPaymentsXlsxEndpoint =
      '/api/v1/finance-stats/fees/v2/payments.xlsx';

  /// « 10 par page » (R9).
  static const int finDashJournalPageSize = 10;

  /// Les « 5 derniers encaissements » (bloc D).
  static const int finDashLatestCount = 5;

  /// Un rendu PDF d'une grosse fenêtre prend plusieurs secondes.
  static const Duration finDashExportTimeout = Duration(seconds: 60);

  /// Pause après la dernière frappe de la recherche du journal (100 %
  /// serveur) avant de relire.
  /// Nom d'un payeur, d'un fournisseur : la limite du serveur.
  static const int shopNameMaxLength = 120;

  /// Précision d'une annulation de vente : la limite du serveur.
  static const int shopCancelNoteMaxLength = 300;
  static const Duration journalSearchDebounce = Duration(milliseconds: 400);
}

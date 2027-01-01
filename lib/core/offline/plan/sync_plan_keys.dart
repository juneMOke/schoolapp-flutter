/// La table d'alias `planKey` ↔ `clientResource` — **le seul endroit du dépôt**
/// où la clé serveur d'un flux rencontre la clé locale du handler qui le tire
/// (ADR-015 F3).
///
/// ## Pourquoi une table, et pas une translittération
///
/// Cinq correspondances cassent toute règle mécanique :
/// `school.referential` → `enrollment_referential` (le module a été renommé),
/// `enrollment.snapshots` → `enrollments` (second membre, sans rapport avec la
/// clé), `classroom.classrooms` → `classrooms` (préfixe dédoublé),
/// `attendance.records` → `attendance` (suffixe tombé), `discipline.cases` →
/// `disciplinary_cases` (discipline → disciplinary). Les treize autres se
/// déduiraient de `.`/`-` → `_`, mais une règle qui échoue une fois sur quatre
/// n'est pas une règle.
///
/// ## Ce qui la garde honnête
///
/// Rien, sinon le test qui l'accompagne. Une clé mal orthographiée ici donne un
/// flux **présent au plan et jamais tiré**, sans erreur, sans log — et sous le
/// lot F5, où le plan devient l'autorité, ce n'est plus une dégradation mais
/// l'arrêt total de ce flux. Le test énumère donc les handlers **réellement
/// enregistrés sur le `PullCoordinator`**, jamais une liste recopiée à la main :
/// une liste recopiée dériverait avec le code au lieu de le contredire.
///
/// ## L'invariant, et pourquoi ce n'est pas une bijection
///
/// **Tout `PullHandler` enregistré est couvert par exactement une [planKeyOf],
/// et toute clé de [kSyncPlanAliases] couvre au moins un handler.**
///
/// Vingt clés pour vingt-et-un handlers, et ce n'est pas une erreur de compte :
/// `enrollment.snapshots` porte **deux** ressources, l'hydratant et le delta.
/// Le serveur les a fusionnées sous une clé unique précisément pour rendre leur
/// arête d'ordre indéclarable, donc incassable.
///
/// ## Pourquoi le front ne fusionne PAS ses deux handlers pour autant
///
/// La fusion serveur rend l'arête indéclarable **dans le plan** ; elle n'impose
/// rien au registre local, et le front tient déjà cet ordre à deux endroits,
/// tous deux verrouillés par des tests : l'ordre d'enregistrement en DI, et
/// `PullSequencer` qui impose l'ordre de cette liste contre celui du plan.
///
/// Fusionner les deux handlers coûterait plus qu'il ne rapporterait. Le
/// coordinateur isole les échecs **par handler** — aujourd'hui, un hydratant en
/// panne n'empêche pas le delta de tourner. Sous un handler unique, il faudrait
/// replier deux issues sur un seul `PullOutcome`, et aucune combinaison n'est
/// sans perte : `PullOutcome.error` ne porte ni `upserted` ni `serverTimeMs`,
/// donc « l'erreur gagne » cacherait des lignes réellement écrites ; « le succès
/// gagne » ferait retomber `failed` à zéro et afficherait une pastille verte sur
/// un flux qui n'est pas passé.
///
/// (Cet argument avait un troisième volet, désormais caduc : la fusion « ne
/// toucherait même pas le chemin le plus emprunté », parce que
/// `SyncEnrollmentPullsUseCase` appelait le repository directement au montage
/// des FeatureScope. Depuis le repli F6, ce use case passe par `pullSubset` et
/// donc par ces deux handlers — la perte d'isolation ci-dessus vaut maintenant
/// pour TOUS les chemins, ce qui renforce le refus de fusionner plutôt que de
/// l'affaiblir.)
///
/// ⚠️ Conséquence à ne pas défaire : `enrollments` est déclarée par un handler
/// **et** portée par cette liste. Le jour où l'un des deux disparaîtrait, elle
/// deviendrait une clé de curseur pure — encore écrite en base par le
/// repository, mais absente du routage et du bus de complétion. La supprimer
/// d'ici au motif qu'« aucun handler ne la déclare » orphelinerait son curseur
/// et rebootstraperait ce flux sur tout le parc.
///
/// ⚠️ `enrollment.deltas` **n'existe pas** dans le contrat déployé. Le catalogue
/// V1.2 le liste encore comme un flux à part ; l'énumération serveur l'a
/// fusionné. L'inscrire ici produirait exactement le défaut que ce fichier
/// existe à prévenir : une clé jamais présente au plan, et `enrollments`
/// recensé deux fois.
///
/// ## Ce que `clientResource` n'est pas
///
/// Ce n'est pas une clé de `sync_meta`. C'est la clé de routage du registre, le
/// sujet du `PullCompletionBus` et la clé de déduplication — et pour plusieurs
/// flux, seulement un **préfixe** de clé de curseur. Voir [isCursorKeyPrefix].
library;

/// Les vingt clés de flux du contrat, dans l'ordre de l'énumération serveur.
///
/// Recopiées de `SyncStream.java`, **jamais** du catalogue en Markdown : le
/// catalogue est un relevé daté, l'énumération est ce qui est déployé.
abstract final class SyncPlanKeys {
  static const String schoolReferential = 'school.referential';

  /// Le registre des disparitions (V121) — **le second flux de socle**, servi
  /// sans garde de permission pour la même raison que le référentiel : un profil
  /// qui ne le reçoit pas garde indéfiniment des lignes que le serveur a
  /// retirées. Descendu juste derrière lui, et avant tous les flux dont il
  /// enlève des lignes : retirer précède ce qui recrée.
  static const String syncTombstones = 'sync.tombstones';
  static const String enrollmentSnapshots = 'enrollment.snapshots';
  static const String enrollmentReenrollmentCohort =
      'enrollment.reenrollment-cohort';
  static const String enrollmentPreEnrollments = 'enrollment.pre-enrollments';
  static const String classroomClassrooms = 'classroom.classrooms';
  static const String classroomMembers = 'classroom.members';
  static const String classroomTransfers = 'classroom.transfers';

  /// L'historique des répartitions (Classes v2), sous `classroom.read`.
  static const String classroomMovements = 'classroom.movements';

  /// Le taux de guichet de l'école — **un BUNDLE, pas un keyset**.
  ///
  /// Rien à paginer, rien à reprendre : le client remplace en bloc, et la
  /// fraîcheur se négocie par `ETag` / `If-None-Match`. Le jeton mémorisé sous
  /// cette clé est donc une **empreinte**, pas un curseur de progression.
  ///
  /// Le serveur l'entraîne par les droits d'ÉCRITURE des deux caisses
  /// (`finance.payment.write`, `boutique.sale.write`) et non par
  /// `finance.grid.read` seul : un poste qui encaisse sans connaître le taux
  /// publié en invente un, et le serveur lui reproche ensuite une anomalie sur
  /// chaque encaissement pris de bonne foi.
  static const String financeExchangeRates = 'finance.exchange-rates';
  static const String financeStudentCharges = 'finance.student-charges';
  static const String financePayments = 'finance.payments';
  static const String attendanceRecords = 'attendance.records';

  /// Les clôtures de mois de l'appel, par classe (`attendance.read`).
  /// ⚠️ À déclarer au plan serveur sous cette clé : sans elle, le plan ne
  /// désigne jamais le flux.
  static const String attendanceClosures = 'attendance.closures';

  /// Les justifications d'absence déposées par les parents (portail parent,
  /// V182). Sous `attendance.amend` **seul**, jamais entraîné : un profil
  /// sans ce droit recevrait un 403.
  static const String attendanceJustifications = 'attendance.justifications';
  static const String disciplineCases = 'discipline.cases';
  static const String scheduleTimeSlots = 'schedule.time-slots';
  static const String scheduleSessions = 'schedule.sessions';

  /// Les grilles horaires de l'école (une par cycle au plus), récréation
  /// comprise, accordées par `schedule.read` (EDT-1).
  static const String scheduleTimeGrids = 'schedule.time-grids';

  /// Le programme de chaque classe (bundle ETag), accordé par `schedule.write`.
  static const String scheduleProgrammes = 'schedule.programmes';

  /// Les en-têtes d'emploi du temps des classes.
  static const String scheduleTimetables = 'schedule.timetables';

  /// Les cases des emplois du temps (publiées ; brouillons sous `schedule.write`).
  static const String scheduleTimetableCells = 'schedule.timetable-cells';
  static const String academicsGradesReferential =
      'academics.grades-referential';
  static const String academicsCours = 'academics.cours';
  static const String academicsEvaluations = 'academics.evaluations';
  static const String academicsNotes = 'academics.notes';

  /// Les cotes saisies pour les cours de l'enseignant : un curseur par cours.
  /// ⚠️ À déclarer au plan serveur sous cette clé (lot back 4) : sans elle, le
  /// plan ne désigne jamais le flux.
  static const String academicsCotes = 'academics.cotes';

  /// Le programme de cours : chapitres entiers, un curseur par cours.
  /// ⚠️ À déclarer au plan serveur sous cette clé : sans elle, le plan ne
  /// désigne jamais le flux.
  static const String academicsChapitres = 'academics.chapitres';

  /// Le journal de classe : une entrée par séance datée, un curseur par cours.
  /// ⚠️ À déclarer au plan serveur sous cette clé : sans elle, le plan ne
  /// désigne jamais le flux.
  static const String academicsJournal = 'academics.journal';

  /// Cours v2 : les programmes de l'enseignant (bundle ETag), ses
  /// préparations, le contenu de ses leçons, et leur suivi cours par cours.
  static const String academicsProgrammes = 'academics.programmes';
  static const String academicsPreparations = 'academics.preparations';
  static const String academicsLeconVersions = 'academics.lecon-versions';
  static const String academicsLeconSuivis = 'academics.lecon-suivis';
  static const String academicsJournalSuivi = 'academics.journal-suivi';
  static const String academicsObjectifsAtteints =
      'academics.objectifs-atteints';
  static const String editiqueDocuments = 'editique.documents';

  /// Les ventes de la caisse boutique (ADR-020). **Jamais entraînée** : aucun
  /// autre module ne lit ces ventes, et l'isolation stricte du module est
  /// précisément ce qu'une arête d'entraînement commencerait à défaire.
  static const String boutiqueSales = 'boutique.sales';

  /// Le stock de la boutique, par produit et taille (Boutique v2, contrat
  /// §3.4), sous `boutique.catalog.read`.
  static const String boutiqueStockLevels = 'boutique.stock-levels';

  /// Le registre des dépenses de l'école, retraits compris. **Jamais
  /// entraîné** : aucun écran d'un autre module ne lit le registre. Il
  /// entraîne, lui, le taux de guichet en dégradé (`expense.read →
  /// finance.exchange-rates`) : sans taux, les totaux se replient sur les
  /// montants par devise.
  static const String expenseExpenses = 'expense.expenses';

  /// Le fichier du personnel : les fiches et la frise des contrats **sans
  /// montants** (`hr.staff.read`). Entraînable — le Pointage le lira.
  static const String hrStaffMembers = 'hr.staff-members';

  /// Les contrats **avec** leurs montants (`hr.pay.read`). **Jamais
  /// entraîné** : un montant ne descend qu'à qui a le droit de le lire en
  /// propre.
  static const String hrStaffContracts = 'hr.staff-contracts';

  /// Les métadonnées des pièces des dossiers (`hr.document.read`). **Jamais
  /// entraîné**, pour la même raison que les montants.
  static const String hrStaffDocuments = 'hr.staff-documents';

  /// Les pointages du personnel (`hr.attendance.read`), bornés au début de
  /// l'année scolaire courante.
  static const String hrStaffAttendance = 'hr.staff-attendance';

  /// Les jours validés et les mois clos du Pointage (`hr.attendance.read`).
  static const String hrStaffAttendanceLocks = 'hr.staff-attendance-locks';

  /// Les pièces jointes des justifications, sans octets
  /// (`hr.attendance.read` ; la comptabilité ne les reçoit pas).
  static const String hrStaffAttendanceDocuments =
      'hr.staff-attendance-documents';

  /// La Paie (`hr.pay.read`), cinq flux **jamais entraînés** — un montant ne
  /// descend qu'à qui a le droit de le lire en propre : les paies (lignes
  /// figées comprises), les profils de paie, les résumés des mois clos du
  /// Pointage, les avances et les versements.
  static const String hrPayrolls = 'hr.payrolls';
  static const String hrStaffPayProfiles = 'hr.staff-pay-profiles';
  static const String hrStaffAttendanceSummaries =
      'hr.staff-attendance-summaries';
  static const String hrSalaryAdvances = 'hr.salary-advances';
  static const String hrPayrollDisbursements = 'hr.payroll-disbursements';

  /// Le drapeau « priorité » des arriérés (Paie v2, T9), sous `hr.pay.read`.
  static const String hrPayrollArrearsPriorities =
      'hr.payroll-arrear-priorities';

  /// Paie v2 (contrat §4, §5), sous `hr.pay.read` : les paiements, supprimés
  /// compris, les arriérés créés à la main et leurs versements.
  static const String hrPayrollPayments = 'hr.payroll-payments';
  static const String hrPayrollManualArrears = 'hr.payroll-manual-arrears';
  static const String hrPayrollManualArrearDisbursements =
      'hr.payroll-manual-arrear-disbursements';

  /// La photo de chaque élève (empreinte, date de prise), accordée par
  /// `student.read`. Les octets ne descendent pas : ils se téléchargent à
  /// l'affichage ou au préchargement des vignettes.
  static const String studentPhotos = 'student.photos';

  /// Les pièces jointes des élèves, toutes années, métadonnées seules,
  /// accordées par `student.document.read` (pièces jointes v2).
  static const String studentDocuments = 'student.documents';

  /// Les périodes de désactivation des élèves (ouvertes et fermées), accordées
  /// par `enrollment.read`.
  static const String enrollmentSuspensions = 'enrollment.suspensions';

  /// Le journal du dossier d'un élève (Dossier v2, contrat §2.4), accordé
  /// par `enrollment.read`. Clé à confirmer au catalogue du back.
  static const String enrollmentDossierEvents = 'enrollment.dossier-events';

  /// Les clôtures de caisse de l'école, réouvertures comprises, accordées par
  /// `treasury.read` : une devise close aujourd'hui n'encaisse plus en espèces.
  static const String treasuryClosures = 'treasury.closures';

  /// Les cadres nationaux publiés des années de l'école, une ligne par cadre,
  /// accordés par `calendar.read`.
  static const String calendarFramework = 'calendar.framework';

  /// Les en-têtes des calendriers de l'école ; un brouillon seulement pour un
  /// droit d'écriture.
  static const String calendarCalendars = 'calendar.calendars';

  /// Les événements de l'école, suppressions en `deleted:true`.
  static const String calendarEvents = 'calendar.events';

  /// Les marques « à renvoyer » de l'année, levées comprises, accordées par
  /// `finance.charge.read` (Recouvrement v3, § 2.1).
  static const String financeRecoveryMarks = 'finance.recovery-marks';

  /// Les promesses de paiement de l'année, annulées comprises, accordées par
  /// `finance.charge.read` (§ 2.2).
  static const String financePaymentPromises = 'finance.payment-promises';

  /// Les remboursements à faire (Finances v2, §1.6), annulés compris,
  /// accordés par `finance.charge.read`.
  static const String financeRefundDues = 'finance.refund-dues';
}

/// `planKey` → les `PullHandler.resource` qu'elle couvre.
///
/// L'ordre de la liste est **porteur** pour `enrollment.snapshots` : l'hydratant
/// (`enrollment_snapshots`, qui INSERT) précède le delta (`enrollments`, qui ne
/// fait qu'UPDATE). Inverser la paire laisserait le delta sans lignes à mettre à
/// jour — des dossiers muets, sans erreur. D'où une `List`, jamais un `Set` :
/// un ensemble n'a pas d'ordre à préserver.
const Map<String, List<String>> kSyncPlanAliases = {
  SyncPlanKeys.schoolReferential: ['enrollment_referential'],
  SyncPlanKeys.syncTombstones: ['sync_tombstones'],
  SyncPlanKeys.enrollmentSnapshots: ['enrollment_snapshots', 'enrollments'],
  SyncPlanKeys.enrollmentReenrollmentCohort: ['enrollment_reenrollment_cohort'],
  SyncPlanKeys.enrollmentPreEnrollments: ['enrollment_pre_enrollments'],
  SyncPlanKeys.classroomClassrooms: ['classrooms'],
  SyncPlanKeys.classroomMembers: ['classroom_members'],
  SyncPlanKeys.classroomTransfers: ['classroom_transfers'],
  SyncPlanKeys.classroomMovements: ['classroom_movements'],
  SyncPlanKeys.financeExchangeRates: ['finance_exchange_rates'],
  SyncPlanKeys.financeStudentCharges: ['finance_student_charges'],
  SyncPlanKeys.financePayments: ['finance_payments'],
  SyncPlanKeys.attendanceRecords: ['attendance'],
  SyncPlanKeys.attendanceClosures: ['attendance_closures'],
  SyncPlanKeys.attendanceJustifications: ['attendance_justifications'],
  SyncPlanKeys.disciplineCases: ['disciplinary_cases'],
  SyncPlanKeys.scheduleTimeSlots: ['schedule_time_slots'],
  SyncPlanKeys.scheduleSessions: ['schedule_sessions'],
  SyncPlanKeys.scheduleTimeGrids: ['schedule_time_grids'],
  SyncPlanKeys.scheduleProgrammes: ['schedule_programmes'],
  SyncPlanKeys.scheduleTimetables: ['schedule_timetables'],
  SyncPlanKeys.scheduleTimetableCells: ['schedule_timetable_cells'],
  SyncPlanKeys.academicsGradesReferential: ['academics_grades_referential'],
  SyncPlanKeys.academicsCours: ['academics_cours'],
  SyncPlanKeys.academicsEvaluations: ['academics_evaluations'],
  SyncPlanKeys.academicsNotes: ['academics_notes'],
  SyncPlanKeys.academicsCotes: ['academics_cotes'],
  SyncPlanKeys.academicsChapitres: ['academics_chapitres'],
  SyncPlanKeys.academicsJournal: ['academics_journal'],
  SyncPlanKeys.academicsJournalSuivi: ['academics_journal_suivi'],
  SyncPlanKeys.academicsProgrammes: ['academics_programmes'],
  SyncPlanKeys.academicsPreparations: ['academics_preparations'],
  SyncPlanKeys.academicsLeconVersions: ['academics_lecon_versions'],
  SyncPlanKeys.academicsLeconSuivis: ['academics_lecon_suivis'],
  SyncPlanKeys.academicsObjectifsAtteints: ['academics_objectifs_atteints'],
  SyncPlanKeys.editiqueDocuments: ['editique_documents'],
  SyncPlanKeys.boutiqueSales: ['boutique_sales'],
  SyncPlanKeys.boutiqueStockLevels: ['boutique_stock_levels'],
  SyncPlanKeys.expenseExpenses: ['expenses'],
  SyncPlanKeys.hrStaffMembers: ['staff_members'],
  SyncPlanKeys.hrStaffContracts: ['staff_contracts'],
  SyncPlanKeys.hrStaffDocuments: ['staff_documents'],
  SyncPlanKeys.hrStaffAttendance: ['staff_attendance'],
  SyncPlanKeys.hrStaffAttendanceLocks: ['staff_attendance_locks'],
  SyncPlanKeys.hrStaffAttendanceDocuments: ['staff_attendance_documents'],
  SyncPlanKeys.hrPayrolls: ['payrolls'],
  SyncPlanKeys.hrStaffPayProfiles: ['staff_pay_profiles'],
  SyncPlanKeys.hrStaffAttendanceSummaries: ['staff_attendance_summaries'],
  SyncPlanKeys.hrSalaryAdvances: ['salary_advances'],
  SyncPlanKeys.hrPayrollDisbursements: ['payroll_disbursements'],
  SyncPlanKeys.hrPayrollArrearsPriorities: ['payroll_arrear_priorities'],
  SyncPlanKeys.hrPayrollPayments: ['payroll_payments'],
  SyncPlanKeys.hrPayrollManualArrears: ['payroll_manual_arrears'],
  SyncPlanKeys.hrPayrollManualArrearDisbursements: [
    'payroll_manual_arrear_disbursements',
  ],
  SyncPlanKeys.studentPhotos: ['student_photos'],
  SyncPlanKeys.studentDocuments: ['student_documents'],
  SyncPlanKeys.enrollmentSuspensions: ['enrollment_suspensions'],
  SyncPlanKeys.enrollmentDossierEvents: ['enrollment_dossier_events'],
  SyncPlanKeys.treasuryClosures: ['treasury_closures'],
  SyncPlanKeys.calendarFramework: ['calendar_framework'],
  SyncPlanKeys.calendarCalendars: ['calendar_calendars'],
  SyncPlanKeys.calendarEvents: ['calendar_events'],
  SyncPlanKeys.financeRecoveryMarks: ['recovery_marks'],
  SyncPlanKeys.financePaymentPromises: ['payment_promises'],
  SyncPlanKeys.financeRefundDues: ['refund_dues'],
};

/// L'index inverse, construit une fois : `PullHandler.resource` → `planKey`.
///
/// Calculé plutôt qu'écrit à la main — deux tables tenues en parallèle
/// divergent, et celle-ci se contredirait en silence.
final Map<String, String> _planKeyByResource = {
  for (final entry in kSyncPlanAliases.entries)
    for (final resource in entry.value) resource: entry.key,
};

/// La clé de plan qui couvre cette ressource de handler, ou `null` si aucune.
///
/// `null` est un **défaut de contrat**, pas un cas nominal : c'est un handler
/// que le plan ne pourra jamais désigner. Le coordinateur le comptabilise dans
/// `PullRunReport.plannedNotPulledKeys` plutôt que de le taire.
String? planKeyOf(String resource) => _planKeyByResource[resource];

/// Les ressources couvertes par cette clé, dans l'ordre porteur. Vide si la clé
/// est inconnue de ce client.
///
/// Une clé inconnue n'est **pas** une erreur : le contrat prévoit qu'un flux
/// soit introduit côté serveur avant que le client sache le traiter. Elle doit
/// seulement laisser une trace.
List<String> resourcesOf(String planKey) =>
    kSyncPlanAliases[planKey] ?? const <String>[];

/// Les sujets à diffuser sur le `PullCompletionBus` quand cette ressource a
/// appliqué des lignes : **toutes celles de sa clé de plan**, pas elle seule.
///
/// Deux flux du contrat partagent une clé — l'hydratant d'Inscription et son
/// delta — et ils écrivent les mêmes tables. Ne diffuser que le nom du flux qui
/// a tiré laisserait un écran abonné à l'autre nom sur un cache froid, après un
/// pull qui a pourtant rempli sa table.
///
/// Aucun écran n'est dans ce cas aujourd'hui : les deux seuls abonnés
/// surveillent academics et schedule, dont toutes les clés sont
/// mono-ressource. C'est une trappe qu'on referme avant qu'elle ne serve.
///
/// Vit ici plutôt que dans le coordinateur parce qu'elle se **déduit** de la
/// table ci-dessus, au même titre que [planKeyOf] et [resourcesOf] : séparer une
/// dérivée de sa source les fait diverger, et c'est la copie éloignée qui
/// rouvrirait la trappe sans que les tests de l'autre ne bronchent.
///
/// (L'argument d'origine — « le coordinateur n'est pas la seule bouche du bus,
/// les use cases d'hydratation diffusent aussi » — est devenu faux au lot F6 :
/// ces use cases sont désormais des façades sur `pullSubset`, et le coordinateur
/// est bien la seule bouche. La conclusion, elle, n'a pas bougé.)
///
/// Une ressource inconnue de la table est diffusée seule : un handler neuf, pas
/// encore inscrit ici, doit continuer de réveiller ses écrans plutôt que de
/// devenir muet.
Set<String> pullCompletionSubjectsOf(String resource) {
  final key = planKeyOf(resource);
  if (key == null) return {resource};
  return {resource, ...resourcesOf(key)};
}

/// Vrai si la ressource n'est qu'un **préfixe** de clé de curseur, jamais une
/// clé complète — auquel cas interroger `sync_meta` sur la ressource nue rend
/// toujours `null`, et conclure « ce flux n'a jamais été tiré » serait faux.
///
/// Le contrat annonce la règle « FANOUT ⇒ préfixe ». Elle est **incomplète** :
/// deux flux `KEYSET`/`COHORT` portent eux aussi un suffixe, parce que leur
/// curseur est scopé par école ou par année.
///
/// | ressource | clé réelle en base |
/// |---|---|
/// | `academics_cours` | `academics_cours@<uid>` |
/// | `academics_evaluations` | `academics_evaluations:<coursId>` |
/// | `academics_notes` | `academics_notes:<coursId>` |
/// | `academics_cotes` | `academics_cotes:<coursId>` |
/// | `academics_chapitres` | `academics_chapitres:<coursId>` |
/// | `academics_journal` | `academics_journal:<coursId>` |
/// | `academics_lecon_suivis` | `academics_lecon_suivis:<coursId>` |
/// | `academics_objectifs_atteints` | `academics_objectifs_atteints:<coursId>` |
/// | `academics_programmes`, `academics_preparations`, `academics_lecon_versions`, `academics_journal_suivi` | `…@<uid>` |
/// | `academics_grades_referential` | `academics_grades_referential@<uid>` |
/// | `schedule_sessions` | `schedule_sessions@<uid>` |
/// | `editique_documents` | `editique_documents@<schoolId>` |
/// | `boutique_sales` | `boutique_sales@<schoolId>` |
/// | `boutique_stock_levels` | `boutique_stock_levels@<schoolId>` |
/// | `enrollment_reenrollment_cohort` | `…:<yearId>`, nue en repli |
/// | `recovery_marks`, `payment_promises` | `…@<schoolId>@<yearId>` |
/// | `refund_dues` | `refund_dues@<schoolId>` |
/// | `classroom_movements` | `classroom_movements@<schoolId>:<yearId>` |
///
/// D'où une liste explicite plutôt qu'une déduction depuis `mode`/`scope` : la
/// déduction serait fausse sur les trois dernières lignes.
bool isCursorKeyPrefix(String resource) =>
    _kCursorKeyPrefixes.contains(resource);

const Set<String> _kCursorKeyPrefixes = {
  'classroom_movements',
  'refund_dues',
  'academics_cours',
  'academics_evaluations',
  'academics_notes',
  'academics_cotes',
  'academics_chapitres',
  'academics_journal',
  'academics_journal_suivi',
  'academics_programmes',
  'academics_preparations',
  'academics_lecon_versions',
  'academics_lecon_suivis',
  'academics_objectifs_atteints',
  'academics_grades_referential',
  'schedule_sessions',
  'editique_documents',
  // Scopé école pour la même raison que l'éditique : une tablette réaffectée
  // ferait sinon reprendre le second établissement au point où le premier
  // s'était arrêté, et ses ventes ne descendraient jamais.
  'boutique_sales',
  'boutique_stock_levels',
  // Même raison : le registre est cadré par l'école du jeton.
  'expenses',
  // Les trois flux du fichier du personnel, cadrés par l'école du jeton.
  'staff_members',
  'staff_contracts',
  'staff_documents',
  // Les trois flux du Pointage, cadrés eux aussi par l'école du jeton.
  'staff_attendance',
  'staff_attendance_locks',
  'staff_attendance_documents',
  // Les cinq flux de la Paie, cadrés par l'école du jeton.
  'payrolls',
  'staff_pay_profiles',
  'staff_attendance_summaries',
  'salary_advances',
  'payroll_disbursements',
  'payroll_arrear_priorities',
  'payroll_payments',
  'payroll_manual_arrears',
  'payroll_manual_arrear_disbursements',
  'enrollment_reenrollment_cohort',
  // Cadré par l'école du jeton, comme les flux RH.
  'student_photos',
  'student_documents',
  'enrollment_suspensions',
  'enrollment_dossier_events',
  // Les clôtures de caisse, cadrées par l'école du jeton.
  'treasury_closures',
  // Les grilles horaires, cadrées par l'école du jeton.
  'schedule_time_grids',
  'schedule_programmes',
  'schedule_timetables',
  'schedule_timetable_cells',
  // Le calendrier scolaire, cadré par l'école du jeton.
  'calendar_framework',
  'calendar_calendars',
  'calendar_events',
  // Le suivi du recouvrement, cadré par l'école et par l'année
  // (`<ressource>@<école>@<année>`).
  'recovery_marks',
  'payment_promises',
};

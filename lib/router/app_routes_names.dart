import 'package:school_app_flutter/core/constants/menu_constants.dart';

class AppRoutesNames {
  static const String splash = 'splash';
  static const String login = 'login';
  static const String home = 'home';

  /// « Mes écoles » : hors de toute école.
  static const String mySchoolsPath = '/ecoles';
  static const String mySchools = 'mySchools';

  static const String homePath = '/home';

  /// Un écran de la coquille : `/home/{sousMenu}`.
  ///
  /// Le second segment EST l'identifiant de sous-menu — la garde de
  /// permission (`canAccessLocation`) s'y applique donc sans déclaration
  /// propre. L'Accueil reste `/home` nu.
  static const String homeSubMenu = 'home-sub-menu';
  static const String homeSubMenuRoute = '/home/:subMenuId';

  /// L'adresse de coquille d'un sous-menu de l'ancien menu Ressources
  /// humaines, réécrite vers celui qui l'a repris ; la fin de l'adresse (fiche
  /// d'un agent) et la requête suivent. `null` pour toute autre adresse.
  static String? legacyHrShellRedirect(Uri uri) {
    final segments = uri.pathSegments;
    if (segments.length < 2 || '/${segments.first}' != homePath) return null;
    final payroll = _legacyPayrollRedirect(uri);
    if (payroll != null) return payroll;
    final target = MenuConstants.legacyHrSubMenuRedirects[segments[1]];
    if (target == null) return null;
    final path = [segments.first, target, ...segments.skip(2)].join('/');
    return uri.replace(path: '/$path').toString();
  }

  /// L'ancien livre du mois : `/home/paie?mois=…` mène à Paiements sur ce
  /// mois ; la fiche d'un agent posée sur lui ou sur le tableau de bord,
  /// `/home/paie/{agentId}?mois-agent=…`, à son dossier.
  static String? _legacyPayrollRedirect(Uri uri) {
    final segments = uri.pathSegments;
    final agent = segments.length > 2 ? segments[2] : null;
    final legacy = segments[1] == MenuConstants.hrPayrollLegacyId;
    if (!legacy &&
        (agent == null || segments[1] != MenuConstants.hrPayrollDashboardId)) {
      return null;
    }
    final query = uri.queryParameters;
    final month =
        (agent == null ? null : query[_legacyAgentMonthParam]) ??
        query[hrPayrollMonthParam];
    final kept = {hrPayrollAgentParam: ?agent, hrPayrollMonthParam: ?month};
    return Uri(
      path: homeSubMenuPath(
        agent == null
            ? MenuConstants.hrPayrollPaymentsId
            : MenuConstants.hrPayrollRecordsId,
      ),
      queryParameters: kept.isEmpty ? null : kept,
    ).toString();
  }

  static const String _legacyAgentMonthParam = 'mois-agent';

  static String homeSubMenuPath(String? subMenuId) =>
      subMenuId == null ||
          subMenuId.isEmpty ||
          subMenuId == MenuConstants.accueilId
      ? homePath
      : '$homePath/$subMenuId';

  /// La séance photo d'une classe, plein écran (hors coquille).
  static const String photoSession = 'photo-session';
  static const String photoSessionPath = '/student-photo/session';
  static const String forgotPasswordEmail = 'forgot-password-email';
  static const String forgotPasswordOtp = 'forgot-password-otp';
  static const String forgotPasswordReset = 'forgot-password-reset';

  // Home sub-routes
  static const String inscriptionsDashboard =
      '/inscriptions/${MenuConstants.inscriptionsDashboardId}';
  static const String preInscriptions =
      '/inscriptions/${MenuConstants.preInscriptionsId}';
  static const String reInscriptions =
      '/inscriptions/${MenuConstants.reInscriptionsId}';
  static const String premiereInscription =
      '/inscriptions/${MenuConstants.premiereInscriptionId}';

  /// L'assistant d'inscription v2, sous la liste : `…/nouvelle`.
  static const String assistantSegment = 'nouvelle';
  static const String premiereInscriptionAssistant =
      '$premiereInscription/$assistantSegment';

  static const String financesDashboard =
      '/finances/${MenuConstants.financesDashboardId}';
  static const String facturations =
      '/finances/${MenuConstants.facturationsId}';

  // Finances v2 · frais et échéances
  static const String finFees = '/finances/${MenuConstants.finFeesId}';
  static const String facturationDetail =
      '/finances/${MenuConstants.facturationsId}/detail/:studentId/:academicYearId';

  static String facturationDetailPath({
    required String studentId,
    required String academicYearId,
  }) =>
      '/finances/${MenuConstants.facturationsId}/detail/$studentId/$academicYearId';

  /// Encaissement v2 ▸ compte d'un élève (R4) : l'élève vit dans l'adresse
  /// (Q2), l'année est celle du contexte.
  static const String cashierAccountSegment = 'compte/:studentId';

  static String cashierAccountPath(String studentId) =>
      '/finances/${MenuConstants.facturationsId}/compte/$studentId';

  /// Finances v2 ▸ encaisser (R5) : sous-route du compte. Ce qui est coché à
  /// l'ouverture vit dans l'adresse (I4) : `cocher=retards`, `frais={clé}`,
  /// rien pour « Encaisser un paiement ».
  static const String cashierCollectSegment = 'encaisser';

  static String cashierCollectPath(
    String studentId, {
    bool late = false,
    String? feeKey,
  }) => Uri(
    path: '${cashierAccountPath(studentId)}/$cashierCollectSegment',
    queryParameters: {if (late) 'cocher': 'retards', 'frais': ?feeKey},
  ).toString();

  /// « Corriger » un versement (tableau de bord, R11) : l'encaissement de
  /// l'élève, ouvert sur ce versement, avec le motif choisi dans la fiche.
  static const String collectCorrectParam = 'corriger';
  static const String collectReasonParam = 'motif';
  static const String collectDetailParam = 'precision';
  static const String collectYearParam = 'annee';

  static String cashierCorrectPath(
    String studentId, {
    required String paymentId,
    required String academicYearId,
    required String reasonCode,
    String? detail,
  }) => Uri(
    path: '${cashierAccountPath(studentId)}/$cashierCollectSegment',
    queryParameters: {
      collectCorrectParam: paymentId,
      collectYearParam: academicYearId,
      collectReasonParam: reasonCode,
      collectDetailParam: ?detail,
    },
  ).toString();

  /// Encaissement d'un paiement — écran plein poussé au-dessus de la fiche.
  ///
  /// Sous-route de la fiche : l'élève et l'année sont dans le chemin, et le
  /// contexte d'affichage (identité, classe, créances relues juste avant)
  /// voyage dans `extra`. Sans lui, la page se rabat sur sa carte de contexte
  /// plutôt que d'encaisser au nom d'un inconnu.
  static const String facturationCreatePayment =
      '/finances/${MenuConstants.facturationsId}'
      '/detail/:studentId/:academicYearId/encaissement';

  static String facturationCreatePaymentPath({
    required String studentId,
    required String academicYearId,
  }) =>
      '/finances/${MenuConstants.facturationsId}'
      '/detail/$studentId/$academicYearId/encaissement';

  /// Finances ▸ Imprimante de tickets — réglage propre à l'appareil.
  static const String ticketPrinter =
      '/finances/${MenuConstants.ticketPrinterId}';

  /// Tickets à imprimer — les tickets que ce poste doit encore sortir, avec le
  /// numéro définitif de leur reçu (continuité des tickets RC, lot D). Écran
  /// plein poussé au-dessus de Facturation, depuis le bandeau d'alerte.
  static const String ticketsToPrint =
      '/finances/${MenuConstants.facturationsId}/${MenuConstants.ticketsToPrintSegment}';

  /// Recouvrement — module propre depuis 2026-09-02, renommé le 2026-09-10 :
  /// le chemin ne passe plus par `/finances`, ni par `/controle-frais`.
  static const String recouvrementDashboard =
      '/${MenuConstants.recouvrementMenuId}/${MenuConstants.recouvrementDashboardId}';
  static const String recouvrementControl =
      '/${MenuConstants.recouvrementMenuId}/${MenuConstants.recouvrementControlId}';

  static const String boutiqueAchats =
      '/boutique/${MenuConstants.boutiqueAchatsId}';
  static const String boutiqueDashboard =
      '/boutique/${MenuConstants.boutiqueDashboardId}';
  static const String boutiqueStock =
      '/boutique/${MenuConstants.boutiqueStockId}';
  static const String boutiqueLegacyHistory =
      '/boutique/${MenuConstants.boutiqueLegacyHistoryId}';

  /// La fiche d'une vente, enfant de l'adresse du tableau de bord qui l'a
  /// ouverte : `/home/boutique-tableau-de-bord/vente/{saleId}`.
  static const String boutiqueSaleSegment = 'vente';
  static const String boutiqueSaleRoute = '$boutiqueSaleSegment/:saleId';

  /// Ses deux motifs complets : dans la coquille, et sous la route du
  /// tableau de bord hors d'elle.
  static const String boutiqueSaleInShell =
      '$homeSubMenuRoute/$boutiqueSaleRoute';
  static const String boutiqueSaleOffShell =
      '$boutiqueDashboard/$boutiqueSaleRoute';

  /// La fiche de [saleId] sous le tableau de bord d'adresse [dashboardPath].
  static String boutiqueSalePath({
    required String dashboardPath,
    required String saleId,
  }) => '$dashboardPath/$boutiqueSaleSegment/${Uri.encodeComponent(saleId)}';

  static const String expenseDashboard =
      '/${MenuConstants.expenseMenuId}/${MenuConstants.expenseDashboardId}';
  static const String expenseRegister =
      '/${MenuConstants.expenseMenuId}/${MenuConstants.expenseRegisterId}';
  static const String communicationAnnouncements =
      '/${MenuConstants.communicationMenuId}/${MenuConstants.communicationAnnouncementsId}';
  static const String communicationTemplates =
      '/${MenuConstants.communicationMenuId}/${MenuConstants.communicationTemplatesId}';
  static const String expenseQueue =
      '/${MenuConstants.expenseMenuId}/${MenuConstants.expenseQueueId}';
  static const String expenseSalaries =
      '/${MenuConstants.expenseMenuId}/${MenuConstants.expenseSalariesId}';
  static const String treasuryDashboard =
      '/${MenuConstants.treasuryMenuId}/${MenuConstants.treasuryDashboardId}';
  static const String treasuryClosing =
      '/${MenuConstants.treasuryMenuId}/${MenuConstants.treasuryClosingId}';
  static const String treasuryConfig =
      '/${MenuConstants.treasuryMenuId}/${MenuConstants.treasuryConfigId}';
  static const String schoolCalendar =
      '/${MenuConstants.agendaMenuId}/${MenuConstants.schoolCalendarId}';
  static const String classTimetable =
      '/${MenuConstants.agendaMenuId}/${MenuConstants.classTimetableId}';
  static const String hrPersonnelDashboard =
      '/${MenuConstants.hrPersonnelMenuId}/${MenuConstants.hrPersonnelDashboardId}';
  static const String hrPersonnelFile =
      '/${MenuConstants.hrPersonnelMenuId}/${MenuConstants.hrPersonnelFileId}';
  static const String hrPresenceDashboard =
      '/${MenuConstants.hrPresenceMenuId}/${MenuConstants.hrPresenceDashboardId}';
  static const String hrPresenceFiche =
      '/${MenuConstants.hrPresenceMenuId}/${MenuConstants.hrPresenceFicheId}';
  static const String hrPresenceRecap =
      '/${MenuConstants.hrPresenceMenuId}/${MenuConstants.hrPresenceRecapId}';
  static const String hrPresenceRegister =
      '/${MenuConstants.hrPresenceMenuId}/${MenuConstants.hrPresenceRegisterId}';

  /// La fiche d'un agent, par-dessus l'écran de RH · Personnel qui l'a
  /// ouverte (`/home/rh-personnel-fichier/{agentId}`) : F5 et un lien
  /// partagé rouvrent l'écran dans la coquille, et la fiche par-dessus.
  static const String hrPersonnelAgent = '$homeSubMenuRoute/:agentId';

  /// Une fiche neuve, par-dessus l'écran de RH · Personnel qui l'ouvre :
  /// `/home/rh-personnel-fichier/nouveau?nom=…` (les mots d'une recherche
  /// restée vide). Déclarée AVANT `:agentId`, qui la prendrait sinon pour un
  /// identifiant.
  static const String hrNewAgentSegment = 'nouveau';
  static const String hrNewAgent = '$homeSubMenuRoute/$hrNewAgentSegment';
  static const String hrNewAgentPrefillParam = 'nom';

  static String hrPersonnelAgentPath({
    required String subMenuId,
    required String agentId,
  }) => '${homeSubMenuPath(subMenuId)}/${Uri.encodeComponent(agentId)}';
  static const String hrPayrollDashboard =
      '/${MenuConstants.hrPayrollMenuId}/${MenuConstants.hrPayrollDashboardId}';
  static const String hrPayrollAdvances =
      '/${MenuConstants.hrPayrollMenuId}/${MenuConstants.hrPayrollAdvancesId}';
  static const String hrPayrollPayments =
      '/${MenuConstants.hrPayrollMenuId}/${MenuConstants.hrPayrollPaymentsId}';
  static const String hrPayrollRecords =
      '/${MenuConstants.hrPayrollMenuId}/${MenuConstants.hrPayrollRecordsId}';

  /// Un paiement ouvert depuis n'importe quel écran.
  static String hrPayrollPaymentPath(String paymentId) =>
      '$hrPayrollPayments?paiement=$paymentId';

  /// L'assistant « Paiement de salaires » ; [month] au format `yyyy-MM`.
  static String hrPayrollPaySalariesPath({String? month}) =>
      '$hrPayrollPayments?assistant=salaires${month == null ? '' : '&mois=$month'}';

  /// L'assistant « Payer des arriérés », ouvert sur un agent si [staffMemberId].
  static String hrPayrollPayArrearsPath({String? staffMemberId}) =>
      '$hrPayrollPayments?assistant=arrieres${staffMemberId == null ? '' : '&agent=$staffMemberId'}';

  /// L'assistant « Créer un arriéré ».
  static const String hrPayrollCreateArrearPath =
      '$hrPayrollPayments?assistant=arriere-manuel';

  /// Le dossier d'un agent, ouvert depuis n'importe quel écran.
  static String hrPayrollRecordPath(String staffMemberId) =>
      '$hrPayrollRecords?agent=$staffMemberId';

  /// Ce que tiennent les adresses des listes de la Paie v2.
  static const String hrPayrollFilterParam = 'filtre';
  static const String hrPayrollAgentParam = 'agent';
  static const String hrPayrollMonthParam = 'mois';
  static const String hrPayrollTabParam = 'onglet';

  /// Les arriérés d'un seul agent : « Solder » depuis sa fenêtre.
  static String hrPayrollArrearsPath({String? staffMemberId}) =>
      staffMemberId == null
      ? hrPayrollArrears
      : '$hrPayrollArrears?$hrPayrollAgentParam=$staffMemberId';
  static const String hrPayrollArrears =
      '/${MenuConstants.hrPayrollMenuId}/${MenuConstants.hrPayrollArrearsId}';
  static const String hrPayrollSettings =
      '/${MenuConstants.hrPayrollMenuId}/${MenuConstants.hrPayrollSettingsId}';

  static const String classesDashboard =
      '/classes/${MenuConstants.classesDashboardId}';
  static const String organisation = '/classes/${MenuConstants.organisationId}';
  static const String classesList = '/classes/${MenuConstants.classesListId}';

  static const String disciplinesDashboard =
      '/disciplines/${MenuConstants.disciplinesDashboardId}';
  static const String presences = '/disciplines/${MenuConstants.presencesId}';
  static const String justifications =
      '/disciplines/${MenuConstants.justificationsId}';
  static const String disciplinaryStudentDetail =
      '/disciplines/${MenuConstants.presencesId}/student/:studentId/:academicYearId';
  static const String disciplinesList =
      '/disciplines/${MenuConstants.disciplinesListId}';

  static const String myCourses = '/cours/${MenuConstants.myCoursesId}';
  static const String courseProgramme =
      '/cours/${MenuConstants.courseProgrammeId}';
  static const String schoolProgrammes =
      '/${MenuConstants.teachingMenuId}/${MenuConstants.schoolProgrammesId}';
  static const String classCourses =
      '/${MenuConstants.teachingMenuId}/${MenuConstants.classCoursesId}';
  static const String classEvaluations =
      '/${MenuConstants.teachingMenuId}/${MenuConstants.classEvaluationsId}';
  static const String teacherJournals =
      '/${MenuConstants.teachingMenuId}/${MenuConstants.teacherJournalsId}';
  static const String timetable = '/cours/${MenuConstants.timetableId}';
  static const String classJournal = '/cours/${MenuConstants.classJournalId}';

  static const String resultatsTableau =
      '/resultats/${MenuConstants.resultatsTableauId}';
  static const String resultatsClasse =
      '/resultats/${MenuConstants.resultatsClasseId}';
  static const String resultatsSaisie =
      '/resultats/${MenuConstants.resultatsSaisieId}';
  static const String resultatsPalmares =
      '/resultats/${MenuConstants.resultatsPalmaresId}';
  static const String resultatsBulletins =
      '/resultats/${MenuConstants.resultatsBulletinsId}';
  static const String resultatsDocuments =
      '/resultats/${MenuConstants.resultatsDocumentsId}';

  static const String documentsStudents =
      '/documents/${MenuConstants.documentsStudentId}';

  /// Catalogue des pièces d'un élève. L'année est dans le chemin — comme pour la
  /// facturation — pour qu'un lien profond reste résoluble sans dépendre du
  /// contexte académique en mémoire.
  static const String documentsCatalog =
      '/documents/${MenuConstants.documentsStudentId}'
      '/catalogue/:studentId/:academicYearId';

  static String documentsCatalogPath({
    required String studentId,
    required String academicYearId,
  }) =>
      '/documents/${MenuConstants.documentsStudentId}'
      '/catalogue/$studentId/$academicYearId';

  static String disciplinaryStudentDetailPath({
    required String studentId,
    required String academicYearId,
  }) =>
      '/disciplines/${MenuConstants.presencesId}/student/$studentId/$academicYearId';

  /// Assistant de mise en service de l'école (module Configuration).
  ///
  /// Route de premier niveau, hors coquille : elle doit s'ouvrir alors que
  /// l'école n'a pas encore d'année académique, c'est-à-dire au moment précis où
  /// le reste de l'application n'a rien à montrer.
  static const String configuration = 'configuration';
  static const String configurationPath = '/configuration';

  /// Réglages réouvrables, après mise en service. Même garde que l'assistant :
  /// même geste, même autorité.
  static const String configurationSettings = 'configuration-settings';
  static const String configurationSettingsPath = '/configuration/settings';

  // Debug — galerie de composants (kDebugMode uniquement)
  static const String componentGallery = '/dev/components';

  // Debug — banc de calage de l'impression thermique (kDebugMode uniquement)
  static const String ticketPrintBench = '/dev/ticket-print';
}

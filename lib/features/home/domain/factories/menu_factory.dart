import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/home/domain/entity/menu_item.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Factory responsable de la création des éléments de menu avec internationalisation
class MenuFactory {
  const MenuFactory._();

  /// Crée la liste des menus, filtrée par les [permissions] de la session
  /// (ADR-014). Un sous-menu inaccessible disparaît ; un menu dont plus aucun
  /// sous-menu n'est accessible disparaît à son tour — un menu qui s'ouvre sur
  /// le vide invite à cliquer pour rien.
  ///
  /// Les exigences viennent de `kModuleAccessRegistry`, partagé avec la grille
  /// d'accueil : c'est ce partage qui empêche la barre latérale et l'accueil de
  /// diverger. `isSubMenuOffered` y ajoute les écrans retirés par décision
  /// produit (`kHiddenSubMenus`), pour la même raison de non-divergence.
  static List<MenuItem> createMenuItems(
    AppLocalizations l10n, {
    required List<String>? permissions,
  }) {
    final all = [
      _createAccueilMenu(l10n),
      _createInscriptionsMenu(l10n),
      _createFinancesMenu(l10n),
      _createFeeControlMenu(l10n),
      _createBoutiqueMenu(l10n),
      _createTreasuryMenu(l10n),
      _createExpenseMenu(l10n),
      _createHrPersonnelMenu(l10n),
      _createHrPresenceMenu(l10n),
      _createHrPayrollMenu(l10n),
      _createClassesMenu(l10n),
      _createDisciplinesMenu(l10n),
      _createCoursesMenu(l10n),
      _createTeachingMenu(l10n),
      _createAgendaMenu(l10n),
      _createResultatsMenu(l10n),
      _createDocumentsMenu(l10n),
      _createCommunicationMenu(l10n),
      _createConfigurationMenu(l10n),
    ];

    final visible = <MenuItem>[];
    for (final menu in all) {
      // Item feuille (Accueil) : rien à filtrer, il reste la porte de sortie
      // quand tout le reste est masqué.
      if (menu.subMenus.isEmpty) {
        visible.add(menu);
        continue;
      }
      final subMenus = menu.subMenus
          .where((sub) => isSubMenuOffered(sub.id, permissions))
          .toList(growable: false);
      if (subMenus.isEmpty) continue;
      visible.add(menu.copyWith(subMenus: subMenus));
    }
    return visible;
  }

  /// Menu Configuration — les réglages de l'école, une fois celle-ci en
  /// service. Dernier de la liste : on n'y revient qu'exceptionnellement.
  ///
  /// L'assistant de mise en service n'y figure PAS : il précède l'existence
  /// d'une année académique, donc l'existence même de cette barre latérale, et
  /// s'atteint depuis le splash.
  static MenuItem _createConfigurationMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.configurationMenuId,
      title: l10n.menuConfiguration,
      icon: Icons.tune_rounded,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.configurationSchoolId,
          title: l10n.subMenuConfigurationSchool,
          route: AppRoutesNames.configurationSettingsPath,
        ),
      ],
    );
  }

  /// Menu Documents — l'éditique couvre trois domaines (Scolarité, Finances,
  /// Académique), d'où un menu propre plutôt qu'un sous-menu de Finances.
  static MenuItem _createDocumentsMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.documentsMenuId,
      title: l10n.menuDocuments,
      icon: Icons.folder_shared_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.documentsStudentId,
          title: l10n.subMenuDocumentsStudent,
          route: AppRoutesNames.documentsStudents,
        ),
      ],
    );
  }

  /// Entrée « Accueil » : item feuille (sans sous-menu), premier de la liste.
  /// Le clic sélectionne directement la page d'atterrissage (spec Accueil §09).
  static MenuItem _createAccueilMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.accueilId,
      title: l10n.home,
      icon: Icons.home_outlined,
    );
  }

  /// Menu Inscriptions avec ses sous-menus
  static MenuItem _createInscriptionsMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.inscriptionsMenuId,
      title: l10n.menuInscriptions,
      icon: Icons.person_add_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.inscriptionsDashboardId,
          title: l10n.subMenuDashboard,
          route: AppRoutesNames.inscriptionsDashboard,
        ),
        SubMenuItem(
          id: MenuConstants.premiereInscriptionId,
          title: l10n.subMenuFirstRegistration,
          route: AppRoutesNames.premiereInscription,
        ),
        SubMenuItem(
          id: MenuConstants.reInscriptionsId,
          title: l10n.subMenuReRegistrations,
          route: AppRoutesNames.reInscriptions,
        ),
        SubMenuItem(
          id: MenuConstants.preInscriptionsId,
          title: l10n.subMenuPreRegistrations,
          route: AppRoutesNames.preInscriptions,
        ),
      ],
    );
  }

  /// Menu Finances avec ses sous-menus
  static MenuItem _createFinancesMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.financesMenuId,
      title: l10n.menuFinances,
      icon: Icons.account_balance_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.financesDashboardId,
          title: l10n.subMenuDashboard,
          route: AppRoutesNames.financesDashboard,
        ),
        SubMenuItem(
          id: MenuConstants.facturationsId,
          title: l10n.finBillSubMenu,
          route: AppRoutesNames.facturations,
        ),
        SubMenuItem(
          id: MenuConstants.ticketPrinterId,
          title: l10n.subMenuTicketPrinter,
          route: AppRoutesNames.ticketPrinter,
        ),
        // Finances v2 · frais et échéances
        SubMenuItem(
          id: MenuConstants.finFeesId,
          title: l10n.finFeesSubMenu,
          route: AppRoutesNames.finFees,
        ),
      ],
    );
  }

  /// Menu Contrôle des frais — un menu propre, et non un sous-menu de Finances.
  ///
  /// Finances porte les gestes de caisse : facturer, encaisser, en rendre
  /// compte. Le contrôle n'en accomplit aucun — il interroge un frais et
  /// répond qui l'a réglé, en lecture seule. C'est le regard du secrétariat
  /// sur le recouvrement, qui n'a d'ailleurs que `finance.charge.read` : le
  /// laisser sous Finances lui ouvrait un module dont il ne touche qu'un
  /// écran.
  static MenuItem _createFeeControlMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.recouvrementMenuId,
      title: l10n.menuRecouvrement,
      icon: Icons.fact_check_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.recouvrementDashboardId,
          title: l10n.subMenuDashboard,
          route: AppRoutesNames.recouvrementDashboard,
        ),
        SubMenuItem(
          id: MenuConstants.recouvrementControlId,
          title: l10n.subMenuFeeControl,
          route: AppRoutesNames.recouvrementControl,
        ),
      ],
    );
  }

  /// Menu Boutique — la caisse point-de-vente (ADR-020).
  ///
  /// Un menu propre, et non un sous-menu de Finances : la caisse est **étanche**
  /// à la scolarité (I-4). Une vente n'apparaît sur aucune note de perception,
  /// n'alimente aucun poste dû, et son historique n'est pas celui des paiements
  /// — la ranger sous Finances laissait entendre qu'elle s'y mêlait.
  static MenuItem _createBoutiqueMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.boutiqueMenuId,
      title: l10n.menuBoutique,
      icon: Icons.storefront_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.boutiqueDashboardId,
          title: l10n.subMenuDashboard,
          route: AppRoutesNames.boutiqueDashboard,
        ),
        SubMenuItem(
          id: MenuConstants.boutiqueAchatsId,
          title: l10n.subMenuBoutiqueTill,
          route: AppRoutesNames.boutiqueAchats,
        ),
        SubMenuItem(
          id: MenuConstants.boutiqueStockId,
          title: l10n.boutiqueStockMenu,
          route: AppRoutesNames.boutiqueStock,
        ),
      ],
    );
  }

  /// Menu Dépenses — ce que l'école décaisse.
  ///
  /// Un menu propre, et non un sous-menu de Finances : la source de fonds est
  /// enregistrée mais ne débite aucune caisse en V1. Le tableau de bord d'abord
  /// — on mesure avant de détailler —, puis le registre où tout s'écrit, puis
  /// la file où tout se tranche.
  ///
  /// ⚠️ **Le sous-menu ne porte pas le compteur d'attente** que la maquette
  /// met sur son onglet. Le socle de menu n'a pas de pastille, et lui en
  /// donner une supposerait que la barre latérale s'abonne au registre des
  /// dépenses — une dépendance de `home` vers un module métier, pour un seul
  /// appelant. Le compte vit donc sur l'écran de la file, en tête.
  static MenuItem _createExpenseMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.expenseMenuId,
      title: l10n.menuExpenses,
      icon: Icons.account_balance_wallet_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.expenseDashboardId,
          title: l10n.subMenuDashboard,
          route: AppRoutesNames.expenseDashboard,
        ),
        SubMenuItem(
          id: MenuConstants.expenseRegisterId,
          title: l10n.subMenuExpenseRegister,
          route: AppRoutesNames.expenseRegister,
        ),
        SubMenuItem(
          id: MenuConstants.expenseQueueId,
          title: l10n.subMenuExpenseQueue,
          route: AppRoutesNames.expenseQueue,
        ),
        SubMenuItem(
          id: MenuConstants.expenseSalariesId,
          title: l10n.subMenuExpenseSalaries,
          route: AppRoutesNames.expenseSalaries,
        ),
      ],
    );
  }

  /// Menu Trésorerie — les caisses en espèces : la clôture du soir, puis la
  /// configuration des caisses, dans l'ordre de la spec (§04) : tableau de
  /// bord, clôture, configuration.
  static MenuItem _createTreasuryMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.treasuryMenuId,
      title: l10n.menuTreasury,
      icon: Icons.savings_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.treasuryDashboardId,
          title: l10n.subMenuTreasuryDashboard,
          route: AppRoutesNames.treasuryDashboard,
        ),
        SubMenuItem(
          id: MenuConstants.treasuryClosingId,
          title: l10n.subMenuTreasuryClosing,
          route: AppRoutesNames.treasuryClosing,
        ),
        SubMenuItem(
          id: MenuConstants.treasuryConfigId,
          title: l10n.subMenuTreasuryConfig,
          route: AppRoutesNames.treasuryConfig,
        ),
      ],
    );
  }

  /// Menu Communication — les communiqués aux parents, puis leurs modèles.
  static MenuItem _createCommunicationMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.communicationMenuId,
      title: l10n.menuCommunication,
      icon: Icons.campaign_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.communicationAnnouncementsId,
          title: l10n.subMenuAnnouncements,
          route: AppRoutesNames.communicationAnnouncements,
        ),
        SubMenuItem(
          id: MenuConstants.communicationTemplatesId,
          title: l10n.subMenuAnnouncementTemplates,
          route: AppRoutesNames.communicationTemplates,
        ),
      ],
    );
  }

  /// RH · Personnel — le tableau de bord, puis le fichier du personnel. Le
  /// premier des trois modules RH : Présences et Paie lisent ses agents.
  static MenuItem _createHrPersonnelMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.hrPersonnelMenuId,
      title: l10n.menuHrPersonnel,
      icon: Icons.groups_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.hrPersonnelDashboardId,
          title: l10n.subMenuDashboard,
          route: AppRoutesNames.hrPersonnelDashboard,
        ),
        SubMenuItem(
          id: MenuConstants.hrPersonnelFileId,
          title: l10n.subMenuHrPersonnelFile,
          route: AppRoutesNames.hrPersonnelFile,
        ),
      ],
    );
  }

  /// RH · Présences — posé après RH · Personnel : tableau de bord, fiche
  /// individuelle, registre du jour et récapitulatif.
  static MenuItem _createHrPresenceMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.hrPresenceMenuId,
      title: l10n.menuHrPresence,
      icon: Icons.event_available_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.hrPresenceDashboardId,
          title: l10n.subMenuDashboard,
          route: AppRoutesNames.hrPresenceDashboard,
        ),
        SubMenuItem(
          id: MenuConstants.hrPresenceFicheId,
          title: l10n.subMenuHrPresenceFiche,
          route: AppRoutesNames.hrPresenceFiche,
        ),
        SubMenuItem(
          id: MenuConstants.hrPresenceRegisterId,
          title: l10n.subMenuHrPresenceRegister,
          route: AppRoutesNames.hrPresenceRegister,
        ),
        SubMenuItem(
          id: MenuConstants.hrPresenceRecapId,
          title: l10n.subMenuHrPresenceRecap,
          route: AppRoutesNames.hrPresenceRecap,
        ),
      ],
    );
  }

  /// RH · Paie — posé après RH · Présences, dont il lit le Pointage clos :
  /// le tableau de bord, les paiements, les dossiers, les avances et prêts, les arriérés, puis le
  /// barème.
  static MenuItem _createHrPayrollMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.hrPayrollMenuId,
      title: l10n.menuHrPayroll,
      icon: Icons.payments_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.hrPayrollDashboardId,
          title: l10n.subMenuDashboard,
          route: AppRoutesNames.hrPayrollDashboard,
        ),
        SubMenuItem(
          id: MenuConstants.hrPayrollPaymentsId,
          title: l10n.subMenuPayrollPayments,
          route: AppRoutesNames.hrPayrollPayments,
        ),
        SubMenuItem(
          id: MenuConstants.hrPayrollRecordsId,
          title: l10n.subMenuPayrollRecords,
          route: AppRoutesNames.hrPayrollRecords,
        ),
        SubMenuItem(
          id: MenuConstants.hrPayrollAdvancesId,
          title: l10n.subMenuPayrollAdvances,
          route: AppRoutesNames.hrPayrollAdvances,
        ),
        SubMenuItem(
          id: MenuConstants.hrPayrollArrearsId,
          title: l10n.subMenuPayrollArrears,
          route: AppRoutesNames.hrPayrollArrears,
        ),
        SubMenuItem(
          id: MenuConstants.hrPayrollSettingsId,
          title: l10n.subMenuPayrollSettings,
          route: AppRoutesNames.hrPayrollSettings,
        ),
      ],
    );
  }

  /// Menu Classes avec ses sous-menus
  static MenuItem _createClassesMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.classesMenuId,
      title: l10n.menuClasses,
      icon: Icons.class_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.classesDashboardId,
          title: l10n.subMenuDashboard,
          route: AppRoutesNames.classesDashboard,
        ),
        SubMenuItem(
          id: MenuConstants.organisationId,
          title: l10n.subMenuOrganization,
          route: AppRoutesNames.organisation,
        ),
        SubMenuItem(
          id: MenuConstants.classesListId,
          title: l10n.subMenuClassesList,
          route: AppRoutesNames.classesList,
        ),
      ],
    );
  }

  /// Menu Disciplines avec ses sous-menus
  static MenuItem _createDisciplinesMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.disciplinesMenuId,
      title: l10n.menuDisciplines,
      icon: Icons.school_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.disciplinesDashboardId,
          title: l10n.subMenuDashboard,
          route: AppRoutesNames.disciplinesDashboard,
        ),
        SubMenuItem(
          id: MenuConstants.presencesId,
          title: l10n.subMenuAttendance,
          route: AppRoutesNames.presences,
        ),
        SubMenuItem(
          id: MenuConstants.justificationsId,
          title: l10n.subMenuAttendanceJustifications,
          route: AppRoutesNames.justifications,
        ),
        SubMenuItem(
          id: MenuConstants.disciplinesListId,
          title: l10n.subMenuDisciplinesList,
          route: AppRoutesNames.disciplinesList,
        ),
      ],
    );
  }

  /// Menu Cours : Emploi du temps, Mes cours (le programme), Mes évaluations.
  static MenuItem _createCoursesMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.coursesMenuId,
      title: l10n.menuCourses,
      icon: Icons.menu_book_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.timetableId,
          title: l10n.subMenuTimetable,
          route: AppRoutesNames.timetable,
        ),
        SubMenuItem(
          id: MenuConstants.courseProgrammeId,
          title: l10n.subMenuCourseProgramme,
          route: AppRoutesNames.courseProgramme,
        ),
        SubMenuItem(
          id: MenuConstants.classJournalId,
          title: l10n.subMenuClassJournal,
          route: AppRoutesNames.classJournal,
        ),
        SubMenuItem(
          id: MenuConstants.myCoursesId,
          title: l10n.subMenuMyCourses,
          route: AppRoutesNames.myCourses,
        ),
      ],
    );
  }

  /// Menu Orga pédagogique : les programmes de l'école.
  static MenuItem _createTeachingMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.teachingMenuId,
      title: l10n.menuTeaching,
      icon: Icons.layers_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.schoolProgrammesId,
          title: l10n.subMenuSchoolProgrammes,
          route: AppRoutesNames.schoolProgrammes,
        ),
        SubMenuItem(
          id: MenuConstants.classCoursesId,
          title: l10n.subMenuClassCourses,
          route: AppRoutesNames.classCourses,
        ),
        SubMenuItem(
          id: MenuConstants.classEvaluationsId,
          title: l10n.subMenuClassEvaluations,
          route: AppRoutesNames.classEvaluations,
        ),
        SubMenuItem(
          id: MenuConstants.teacherJournalsId,
          title: l10n.subMenuTeacherJournals,
          route: AppRoutesNames.teacherJournals,
        ),
      ],
    );
  }

  /// Menu Agenda & Horaires : le calendrier scolaire, puis l'emploi du temps
  /// par classe.
  static MenuItem _createAgendaMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.agendaMenuId,
      title: l10n.menuAgenda,
      icon: Icons.event_note_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.schoolCalendarId,
          title: l10n.subMenuSchoolCalendar,
          route: AppRoutesNames.schoolCalendar,
        ),
        SubMenuItem(
          id: MenuConstants.classTimetableId,
          title: l10n.subMenuClassTimetable,
          route: AppRoutesNames.classTimetable,
        ),
      ],
    );
  }

  /// Menu Résultats : le tableau de bord, la saisie des notes, les résultats par classe, le
  /// palmarès, puis les bulletins scellés.
  static MenuItem _createResultatsMenu(AppLocalizations l10n) {
    return MenuItem(
      id: MenuConstants.resultatsMenuId,
      title: l10n.menuResultats,
      icon: Icons.leaderboard_outlined,
      subMenus: [
        SubMenuItem(
          id: MenuConstants.resultatsTableauId,
          title: l10n.subMenuDashboard,
          route: AppRoutesNames.resultatsTableau,
        ),
        SubMenuItem(
          id: MenuConstants.resultatsSaisieId,
          title: l10n.subMenuResultatsSaisie,
          route: AppRoutesNames.resultatsSaisie,
        ),
        SubMenuItem(
          id: MenuConstants.resultatsClasseId,
          title: l10n.subMenuResultatsClasse,
          route: AppRoutesNames.resultatsClasse,
        ),
        SubMenuItem(
          id: MenuConstants.resultatsPalmaresId,
          title: l10n.palmaresMenu,
          route: AppRoutesNames.resultatsPalmares,
        ),
        SubMenuItem(
          id: MenuConstants.resultatsBulletinsId,
          title: l10n.bulletinsMenu,
          route: AppRoutesNames.resultatsBulletins,
        ),
        SubMenuItem(
          id: MenuConstants.resultatsDocumentsId,
          title: l10n.docMenu,
          route: AppRoutesNames.resultatsDocuments,
        ),
      ],
    );
  }
}

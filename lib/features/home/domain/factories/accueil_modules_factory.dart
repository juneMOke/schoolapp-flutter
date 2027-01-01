import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/home/domain/entity/accueil_module.dart';
import 'package:school_app_flutter/features/home/domain/factories/accueil_module_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Construit les pavés modules de la page d'accueil avec leur copy localisée,
/// leur teinte (spec couleurs §02) et leur mappage de navigation (spec §11).
///
/// Les libellés de sous-modules réutilisent les titres de sous-menus existants
/// pour rester cohérents avec la sidebar (le `\n` de « Composition des classes »
/// est neutralisé). Les titres de pavés réutilisent les titres de menus.
///
/// Un module qui a un tableau de bord le déclare par [_dashboard] : la ligne
/// est mise en avant et la carte s'ouvre dessus. Les autres (Cours, Résultats,
/// Communication, Configuration) s'ouvrent sur leur premier sous-module (cf.
/// `AccueilModule.entry`).
class AccueilModulesFactory {
  const AccueilModulesFactory._();

  /// [permissions] filtre la grille (ADR-014) : une ligne de sous-module
  /// inaccessible disparaît, et une carte dont plus aucune ligne ne subsiste
  /// disparaît avec elle — une carte vide serait une porte sur rien.
  ///
  /// Les exigences viennent de `kModuleAccessRegistry`, partagé avec la barre
  /// latérale : les deux surfaces montrent donc exactement le même périmètre.
  /// `isSubMenuOffered` y ajoute les écrans retirés par décision produit
  /// (`kHiddenSubMenus`), lus depuis la même source pour la même raison.
  static List<AccueilModule> create(
    AppLocalizations l10n, {
    required List<String>? permissions,
  }) {
    final all = [
      _inscriptions(l10n),
      _finances(l10n),
      _feeControl(l10n),
      _boutique(l10n),
      _treasury(l10n),
      _expenses(l10n),
      _hrPersonnel(l10n),
      _hrPresence(l10n),
      _hrPayroll(l10n),
      _classes(l10n),
      _cours(l10n),
      _teaching(l10n),
      _agenda(l10n),
      _resultats(l10n),
      _disciplines(l10n),
      _communication(l10n),
      _configuration(l10n),
    ];

    final visible = <AccueilModule>[];
    for (final module in all) {
      final subModules = module.subModules
          .where((sub) => isSubMenuOffered(sub.target.subMenuId, permissions))
          .toList(growable: false);
      if (subModules.isEmpty) continue;
      visible.add(module.copyWith(subModules: subModules));
    }
    return visible;
  }

  /// Sous-module « Tableau de bord » — libellé partagé avec la sidebar.
  /// [title] reprend celui du sous-menu quand le module a sa propre clé.
  static AccueilSubModule _dashboard(
    AppLocalizations l10n, {
    required String menuId,
    required String subMenuId,
    String? title,
  }) {
    final label = title ?? l10n.subMenuDashboard;
    return AccueilSubModule(
      label: label,
      isDashboard: true,
      target: AccueilNavTarget(
        menuId: menuId,
        subMenuId: subMenuId,
        title: label,
      ),
    );
  }

  /// Sous-module ordinaire. [label] permet de neutraliser un retour à la ligne
  /// présent dans le libellé de sidebar sans perdre le titre d'origine, qui
  /// reste celui affiché par la barre supérieure une fois la page ouverte.
  static AccueilSubModule _page({
    required String menuId,
    required String subMenuId,
    required String title,
    String? label,
  }) {
    return AccueilSubModule(
      label: label ?? title,
      target: AccueilNavTarget(
        menuId: menuId,
        subMenuId: subMenuId,
        title: title,
      ),
    );
  }

  static AccueilModule _inscriptions(AppLocalizations l10n) {
    const menuId = MenuConstants.inscriptionsMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuInscriptions,
      description: l10n.accueilModuleInscriptionsDescription,
      icon: Icons.person_add_alt_1_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _dashboard(
          l10n,
          menuId: menuId,
          subMenuId: MenuConstants.inscriptionsDashboardId,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.premiereInscriptionId,
          title: l10n.subMenuFirstRegistration,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.reInscriptionsId,
          title: l10n.subMenuReRegistrations,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.preInscriptionsId,
          title: l10n.subMenuPreRegistrations,
        ),
      ],
    );
  }

  static AccueilModule _finances(AppLocalizations l10n) {
    const menuId = MenuConstants.financesMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuFinances,
      description: l10n.accueilModuleFinancesDescription,
      icon: Icons.account_balance_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _dashboard(
          l10n,
          menuId: menuId,
          subMenuId: MenuConstants.financesDashboardId,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.facturationsId,
          title: l10n.subMenuBilling,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.ticketPrinterId,
          title: l10n.subMenuTicketPrinter,
        ),
        // Finances v2 · frais et échéances : même arborescence que le menu.
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.finFeesId,
          title: l10n.finFeesSubMenu,
        ),
      ],
    );
  }

  /// Le contrôle des frais — une carte propre, comme le menu.
  ///
  /// La synthèse d'abord, les noms ensuite : l'en-tête ouvre le tableau de
  /// bord, qui pose la question, et la seconde ligne mène à l'écran qui donne
  /// les noms. Finances porte les gestes de caisse ; ce module n'en accomplit
  /// aucun — il regarde qui a réglé.
  static AccueilModule _feeControl(AppLocalizations l10n) {
    const menuId = MenuConstants.recouvrementMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuRecouvrement,
      description: l10n.accueilModuleFeeControlDescription,
      icon: Icons.fact_check_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _dashboard(
          l10n,
          menuId: menuId,
          subMenuId: MenuConstants.recouvrementDashboardId,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.recouvrementControlId,
          title: l10n.subMenuFeeControl,
        ),
      ],
    );
  }

  /// La boutique — une carte propre, comme le menu : tableau de bord, puis la
  /// caisse.
  static AccueilModule _boutique(AppLocalizations l10n) {
    const menuId = MenuConstants.boutiqueMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuBoutique,
      description: l10n.accueilModuleBoutiqueDescription,
      icon: Icons.storefront_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _dashboard(
          l10n,
          menuId: menuId,
          subMenuId: MenuConstants.boutiqueDashboardId,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.boutiqueAchatsId,
          title: l10n.subMenuBoutiqueTill,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.boutiqueStockId,
          title: l10n.boutiqueStockMenu,
        ),
      ],
    );
  }

  /// Les dépenses — une carte propre, comme le menu : tableau de bord, puis
  /// le registre des frais de fonctionnement.
  static AccueilModule _expenses(AppLocalizations l10n) {
    const menuId = MenuConstants.expenseMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuExpenses,
      description: l10n.accueilModuleExpenseDescription,
      icon: Icons.account_balance_wallet_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _dashboard(
          l10n,
          menuId: menuId,
          subMenuId: MenuConstants.expenseDashboardId,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.expenseRegisterId,
          title: l10n.subMenuExpenseRegister,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.expenseQueueId,
          title: l10n.subMenuExpenseQueue,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.expenseSalariesId,
          title: l10n.subMenuExpenseSalaries,
        ),
      ],
    );
  }

  /// Orga pédagogique — les programmes de l'école.
  static AccueilModule _teaching(AppLocalizations l10n) {
    const menuId = MenuConstants.teachingMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuTeaching,
      description: l10n.accueilModuleTeachingDescription,
      icon: Icons.layers_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.schoolProgrammesId,
          title: l10n.subMenuSchoolProgrammes,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.classCoursesId,
          title: l10n.subMenuClassCourses,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.classEvaluationsId,
          title: l10n.subMenuClassEvaluations,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.teacherJournalsId,
          title: l10n.subMenuTeacherJournals,
        ),
      ],
    );
  }

  /// Agenda & Horaires — le calendrier scolaire (puis l'emploi du temps).
  static AccueilModule _agenda(AppLocalizations l10n) {
    const menuId = MenuConstants.agendaMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuAgenda,
      description: l10n.accueilModuleAgendaDescription,
      icon: Icons.event_note_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.schoolCalendarId,
          title: l10n.subMenuSchoolCalendar,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.classTimetableId,
          title: l10n.subMenuClassTimetable,
        ),
      ],
    );
  }

  /// La trésorerie — une carte propre, comme le menu.
  static AccueilModule _treasury(AppLocalizations l10n) {
    const menuId = MenuConstants.treasuryMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuTreasury,
      description: l10n.accueilModuleTreasuryDescription,
      icon: Icons.savings_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _dashboard(
          l10n,
          menuId: menuId,
          subMenuId: MenuConstants.treasuryDashboardId,
          title: l10n.subMenuTreasuryDashboard,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.treasuryClosingId,
          title: l10n.subMenuTreasuryClosing,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.treasuryConfigId,
          title: l10n.subMenuTreasuryConfig,
        ),
      ],
    );
  }

  /// RH · Personnel — une carte propre, comme le menu.
  static AccueilModule _hrPersonnel(AppLocalizations l10n) {
    const menuId = MenuConstants.hrPersonnelMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuHrPersonnel,
      description: l10n.accueilModuleHrPersonnelDescription,
      icon: Icons.groups_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _dashboard(
          l10n,
          menuId: menuId,
          subMenuId: MenuConstants.hrPersonnelDashboardId,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.hrPersonnelFileId,
          title: l10n.subMenuHrPersonnelFile,
        ),
      ],
    );
  }

  /// RH · Paie — une carte propre, comme le menu.
  static AccueilModule _hrPayroll(AppLocalizations l10n) {
    const menuId = MenuConstants.hrPayrollMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuHrPayroll,
      description: l10n.accueilModuleHrPayrollDescription,
      icon: Icons.payments_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _dashboard(
          l10n,
          menuId: menuId,
          subMenuId: MenuConstants.hrPayrollDashboardId,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.hrPayrollPaymentsId,
          title: l10n.subMenuPayrollPayments,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.hrPayrollRecordsId,
          title: l10n.subMenuPayrollRecords,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.hrPayrollAdvancesId,
          title: l10n.subMenuPayrollAdvances,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.hrPayrollArrearsId,
          title: l10n.subMenuPayrollArrears,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.hrPayrollSettingsId,
          title: l10n.subMenuPayrollSettings,
        ),
      ],
    );
  }

  /// RH · Présences — une carte propre, comme le menu.
  static AccueilModule _hrPresence(AppLocalizations l10n) {
    const menuId = MenuConstants.hrPresenceMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuHrPresence,
      description: l10n.accueilModuleHrPresenceDescription,
      icon: Icons.event_available_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _dashboard(
          l10n,
          menuId: menuId,
          subMenuId: MenuConstants.hrPresenceDashboardId,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.hrPresenceFicheId,
          title: l10n.subMenuHrPresenceFiche,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.hrPresenceRegisterId,
          title: l10n.subMenuHrPresenceRegister,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.hrPresenceRecapId,
          title: l10n.subMenuHrPresenceRecap,
        ),
      ],
    );
  }

  /// La communication aux parents — les communiqués.
  static AccueilModule _communication(AppLocalizations l10n) {
    const menuId = MenuConstants.communicationMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuCommunication,
      description: l10n.accueilModuleCommunicationDescription,
      icon: Icons.campaign_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.communicationAnnouncementsId,
          title: l10n.subMenuAnnouncements,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.communicationTemplatesId,
          title: l10n.subMenuAnnouncementTemplates,
        ),
      ],
    );
  }

  static AccueilModule _classes(AppLocalizations l10n) {
    const menuId = MenuConstants.classesMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuClasses,
      description: l10n.accueilModuleClassesDescription,
      icon: Icons.grid_view_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _dashboard(
          l10n,
          menuId: menuId,
          subMenuId: MenuConstants.classesDashboardId,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.organisationId,
          title: l10n.subMenuOrganization,
          label: l10n.subMenuOrganization.replaceAll('\n', ' '),
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.classesListId,
          title: l10n.subMenuClassesList,
        ),
      ],
    );
  }

  /// Cours — pas de tableau de bord : l'en-tête ouvre « Emploi du temps »,
  /// premier sous-module de la liste (spec §03, note « page d'entrée »).
  static AccueilModule _cours(AppLocalizations l10n) {
    const menuId = MenuConstants.coursesMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuCourses,
      description: l10n.accueilModuleCoursDescription,
      icon: Icons.menu_book_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.timetableId,
          title: l10n.subMenuTimetable,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.courseProgrammeId,
          title: l10n.subMenuCourseProgramme,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.classJournalId,
          title: l10n.subMenuClassJournal,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.myCoursesId,
          title: l10n.subMenuMyCourses,
        ),
      ],
    );
  }

  /// Résultats — le tableau de bord, la saisie des notes, puis les
  /// résultats par classe.
  static AccueilModule _resultats(AppLocalizations l10n) {
    const menuId = MenuConstants.resultatsMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuResultats,
      description: l10n.accueilModuleResultatsDescription,
      icon: Icons.percent,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _dashboard(
          l10n,
          menuId: menuId,
          subMenuId: MenuConstants.resultatsTableauId,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.resultatsSaisieId,
          title: l10n.subMenuResultatsSaisie,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.resultatsClasseId,
          title: l10n.subMenuResultatsClasse,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.resultatsPalmaresId,
          title: l10n.palmaresMenu,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.resultatsBulletinsId,
          title: l10n.bulletinsMenu,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.resultatsDocumentsId,
          title: l10n.docMenu,
        ),
      ],
    );
  }

  static AccueilModule _disciplines(AppLocalizations l10n) {
    const menuId = MenuConstants.disciplinesMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuDisciplines,
      description: l10n.accueilModuleDisciplinesDescription,
      icon: Icons.school_outlined,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _dashboard(
          l10n,
          menuId: menuId,
          subMenuId: MenuConstants.disciplinesDashboardId,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.presencesId,
          title: l10n.subMenuAttendance,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.justificationsId,
          title: l10n.subMenuAttendanceJustifications,
        ),
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.disciplinesListId,
          title: l10n.subMenuDisciplinesList,
        ),
      ],
    );
  }

  /// Configuration — page unique, et la seule carte qui ne serve pas un métier
  /// quotidien : elle n'apparaît qu'à qui détient `school.provisioning.write`,
  /// c'est-à-dire à la direction.
  static AccueilModule _configuration(AppLocalizations l10n) {
    const menuId = MenuConstants.configurationMenuId;
    return AccueilModule(
      id: menuId,
      title: l10n.menuConfiguration,
      description: l10n.accueilModuleConfigurationDescription,
      icon: Icons.tune_rounded,
      tone: AccueilModuleTones.of(menuId),
      subModules: [
        _page(
          menuId: menuId,
          subMenuId: MenuConstants.configurationSchoolId,
          title: l10n.subMenuConfigurationSchool,
        ),
      ],
    );
  }
}

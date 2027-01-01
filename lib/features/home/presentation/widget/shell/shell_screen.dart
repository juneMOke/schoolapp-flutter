import 'package:school_app_flutter/features/result_documents/presentation/pages/documents_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/pages/class_timetable_page.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_page.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_cubit.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/evaluation_tools.dart';
import 'package:school_app_flutter/features/academics/presentation/pages/evaluations_page.dart';
import 'package:school_app_flutter/features/attendances/presentation/pages/attendance_feature_scope.dart';
import 'package:school_app_flutter/features/attendances/presentation/pages/attendance_overview_dashboard_page.dart';
import 'package:school_app_flutter/features/attendances/presentation/pages/attendance_overview_dashboard_scope.dart';
import 'package:school_app_flutter/features/attendances/presentation/register/pages/class_presence_page.dart';
import 'package:school_app_flutter/features/attendances/presentation/justifications/pages/justification_queue_page.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/pages/boutique_stock_page.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/pages/shop_dash_scope.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/pages/boutique_pos_page.dart';
import 'package:school_app_flutter/features/class_courses/presentation/cubit/class_courses_cubit.dart';
import 'package:school_app_flutter/features/class_courses/presentation/pages/class_courses_page.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/pages/class_evaluations_page.dart';
import 'package:school_app_flutter/features/class_journal/presentation/pages/journal_coordinator_page.dart';
import 'package:school_app_flutter/features/class_journal/presentation/pages/journal_feature_scope.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/pages/class_lists_page.dart';
import 'package:school_app_flutter/features/classes/presentation/context/classes_list_intent.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/pages/classes_dash_page.dart';
import 'package:school_app_flutter/features/classes/presentation/pages/classes_feature_scope.dart';
import 'package:school_app_flutter/features/classes/presentation/pages/classes_list_page.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/pages/classes_distribution_page.dart';
import 'package:school_app_flutter/features/communication/presentation/pages/announcement_templates_page.dart';
import 'package:school_app_flutter/features/communication/presentation/pages/announcements_page.dart';
import 'package:school_app_flutter/features/configuration/presentation/pages/configuration_settings_page.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/cubit/school_programmes_cubit.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/pages/school_programmes_page.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_sheet_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/pages/teacher_journals_page.dart';
import 'package:school_app_flutter/features/documents/presentation/pages/documents_feature_scope.dart';
import 'package:school_app_flutter/features/documents/presentation/pages/documents_page.dart';
import 'package:school_app_flutter/features/enrollment/presentation/pages/enrollment_feature_scope.dart';
import 'package:school_app_flutter/features/enrollment/presentation/pages/dashboard_v2/ins_tdb_page.dart';
import 'package:school_app_flutter/features/enrollment/presentation/pages/dashboard_v2/ins_tdb_scope.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/pages/first_enrollment_page.dart';
import 'package:school_app_flutter/features/enrollment/presentation/pages/pre_registrations_page.dart';
import 'package:school_app_flutter/features/enrollment/presentation/pages/re_registrations_page.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/pages/expense_overview_page.dart';
import 'package:school_app_flutter/features/expense/presentation/pages/expense_feature_scope.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/pages/expense_queue_v2_page.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/pages/salaries_page.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/pages/expense_register_v2_page.dart';
import 'package:school_app_flutter/features/treasury/presentation/pages/cash_closing_page.dart';
import 'package:school_app_flutter/features/treasury/presentation/pages/cash_registers_page.dart';
import 'package:school_app_flutter/features/treasury/presentation/pages/treasury_dashboard_page.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/pages/fin_fees_page.dart';
import 'package:school_app_flutter/features/finance/presentation/pages/finance_feature_scope.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/pages/fin_dash_screen.dart';
import 'package:school_app_flutter/features/home/presentation/pages/accueil_page.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/pages/hr_dashboard_page.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/pages/hr_personnel_file_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_dashboard_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_fiche_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_recap_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_register_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_advances_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_arrears_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_dashboard_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_settings_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_records_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/pages/payroll_payments_page.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/pages/fee_control_feature_scope.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/pages/fee_control_page.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/pages/recouvrement_dashboard_page.dart';
import 'package:school_app_flutter/features/cotes/presentation/pages/cote_saisie_page.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_feature_scope.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_page.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/pages/results_dashboard_page.dart';
import 'package:school_app_flutter/features/class_results/presentation/pages/class_results_page.dart';
import 'package:school_app_flutter/features/palmares/presentation/pages/palmares_home_page.dart';
import 'package:school_app_flutter/features/cotes/presentation/pages/cotes_feature_scope.dart';
import 'package:school_app_flutter/features/schedule/presentation/pages/teacher_timetable_page.dart';
import 'package:school_app_flutter/features/schedule/presentation/pages/schedule_feature_scope.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/teacher_courses_cubit.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/pages/teacher_courses_page.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_under_construction.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/pages/cashier_page.dart';
import 'package:school_app_flutter/features/finance/presentation/pages/ticket_printer_settings_page.dart';

/// L'écran que la coquille affiche pour un sous-menu.
///
/// Un sous-menu déclaré au registre DOIT avoir son cas ici : sans lui, il tombe
/// dans le `default` et affiche « page en cours de développement », sans la
/// moindre erreur (`shell_sub_menu_coverage_test.dart` le garde).
class ShellScreen extends StatelessWidget {
  final String? subMenuId;

  /// Titre de l'écran, montré par le `default`.
  final String title;

  const ShellScreen({super.key, required this.subMenuId, required this.title});

  @override
  Widget build(BuildContext context) {
    switch (subMenuId) {
      case MenuConstants.accueilId:
        return const AccueilPage();
      case MenuConstants.inscriptionsDashboardId:
        // Tableau de bord v2 ; l'écran v1 part au lot L10.
        return const InsTdbScope(child: InsTdbPage());
      // Key distinct par sous-menu : sans elle, Flutter réutilise le même
      // Element `EnrollmentFeatureScope` (même type, même emplacement dans le
      // switch) en basculant entre ces 3 pages — son State n'est alors jamais
      // remonté, et le EnrollmentLocalListBloc qu'il fournit (résolu une
      // seule fois dans initState) reste le MÊME pour les 3, faisant
      // apparaître les résultats périmés d'une page sur les deux autres.
      case MenuConstants.preInscriptionsId:
        return const EnrollmentFeatureScope(
          key: ValueKey(MenuConstants.preInscriptionsId),
          child: PreRegistrationsPage(),
        );
      case MenuConstants.reInscriptionsId:
        return const EnrollmentFeatureScope(
          key: ValueKey(MenuConstants.reInscriptionsId),
          child: ReRegistrationsPage(),
        );
      case MenuConstants.premiereInscriptionId:
        return const EnrollmentFeatureScope(
          key: ValueKey(MenuConstants.premiereInscriptionId),
          child: FirstEnrollmentPage(),
        );
      // Key distinct par sous-menu : sans elle, Flutter réutilise le même
      // Element quand DEUX cas de ce switch rendent le même type de scope au
      // même emplacement. Son State n'est alors jamais remonté, donc
      // `initState` — et les pulls Finance + Inscription qu'il déclenche pour
      // hydrater le cache local, sa raison d'être — ne rejouent pas en entrant
      // sur le second écran. C'est ce qui arrivait entre Facturation et
      // Contrôle des frais, avant que ce dernier devienne un module à part.
      // La Facturation est aujourd'hui seule sous `FinanceFeatureScope` ; la
      // clé reste, pour que le piège ne se rouvre pas au prochain écran ajouté
      // sous ce scope.
      case MenuConstants.facturationsId:
        // Finances v2 · encaissement (recherche, compte, encaisser).
        return const FinanceFeatureScope(
          key: ValueKey(MenuConstants.facturationsId),
          child: CashierPage(),
        );
      // Même page que la route hors coquille `/finances/boutique`. Elle peint
      // son propre `AppPageBackground`, comme les réglages de Configuration, et
      // s'insère donc ici telle quelle.
      //
      // ⚠️ Sans ce cas, la caisse tombait dans le `default` : le menu latéral y
      // menait bel et bien, et l'écran répondait « page en cours de
      // développement » — alors que la route existait et que le module était
      // entier. Un sous-menu déclaré au registre DOIT avoir son cas ici.
      case MenuConstants.ticketPrinterId:
        return const TicketPrinterSettingsPage();
      case MenuConstants.boutiqueAchatsId:
        return const BoutiquePosPage();

      case MenuConstants.boutiqueDashboardId:
        return const ShopDashScreen();
      case MenuConstants.boutiqueStockId:
        return const BoutiqueStockPage();
      // Les trois écrans des dépenses partagent le même type de scope au même
      // emplacement du switch : une clé par sous-menu, sinon Flutter recycle
      // l'Element et le pull de montage ne rejoue pas en passant de l'un à
      // l'autre.
      case MenuConstants.communicationAnnouncementsId:
        return const AnnouncementsPage();
      case MenuConstants.communicationTemplatesId:
        return const AnnouncementTemplatesPage();
      case MenuConstants.expenseDashboardId:
        return const ExpenseFeatureScope(
          key: ValueKey(MenuConstants.expenseDashboardId),
          child: ExpenseOverviewPage(),
        );
      case MenuConstants.expenseRegisterId:
        return const ExpenseFeatureScope(
          key: ValueKey(MenuConstants.expenseRegisterId),
          child: ExpenseRegisterV2Page(),
        );
      case MenuConstants.expenseQueueId:
        return const ExpenseFeatureScope(
          key: ValueKey(MenuConstants.expenseQueueId),
          child: ExpenseQueueV2Page(),
        );
      case MenuConstants.expenseSalariesId:
        return const SalariesPage(
          key: ValueKey(MenuConstants.expenseSalariesId),
        );
      case MenuConstants.treasuryDashboardId:
        return const TreasuryDashboardPage();
      case MenuConstants.treasuryClosingId:
        return const CashClosingPage();
      case MenuConstants.treasuryConfigId:
        return const CashRegistersPage();
      case MenuConstants.schoolCalendarId:
        return const SchoolCalendarPage();
      case MenuConstants.classTimetableId:
        return const ClassTimetablePage();
      case MenuConstants.hrPayrollDashboardId:
        return const PayrollDashboardPage();
      case MenuConstants.hrPayrollPaymentsId:
        return const PayrollPaymentsPage();
      case MenuConstants.hrPayrollRecordsId:
        return const PayrollRecordsPage();
      case MenuConstants.hrPayrollAdvancesId:
        return const PayrollAdvancesPage();
      case MenuConstants.hrPayrollArrearsId:
        return const PayrollArrearsPage();
      case MenuConstants.hrPayrollSettingsId:
        return const PayrollSettingsPage();
      case MenuConstants.hrPersonnelDashboardId:
        return const HrDashboardPage();
      case MenuConstants.hrPersonnelFileId:
        return const HrPersonnelFilePage();
      case MenuConstants.hrPresenceDashboardId:
        return const HrPresenceDashboardPage();
      case MenuConstants.hrPresenceFicheId:
        return const HrPresenceFichePage();
      case MenuConstants.hrPresenceRecapId:
        return const HrPresenceRecapPage();
      case MenuConstants.hrPresenceRegisterId:
        return const HrPresenceRegisterPage();
      // Scope PROPRE depuis que le contrôle est un module à part : plus rien
      // ne le partage avec la Facturation, donc plus de `ValueKey` à poser
      // pour empêcher Flutter de recycler l'`Element` de l'autre écran — les
      // deux types diffèrent, le State ne peut plus être réutilisé.
      // Deux écrans, deux `Key` : ils partagent le MÊME type de scope au même
      // emplacement du switch, et sans clé Flutter recyclerait l'Element en
      // basculant de l'un à l'autre — son State ne serait jamais remonté, donc
      // les pulls d'hydratation ne rejoueraient pas.
      case MenuConstants.recouvrementDashboardId:
        return const FeeControlFeatureScope(
          key: ValueKey(MenuConstants.recouvrementDashboardId),
          child: RecouvrementDashboardPage(),
        );
      case MenuConstants.recouvrementControlId:
        return const FeeControlFeatureScope(
          key: ValueKey(MenuConstants.recouvrementControlId),
          child: FeeControlPage(),
        );
      case MenuConstants.documentsStudentId:
        return const DocumentsFeatureScope(
          key: ValueKey(MenuConstants.documentsStudentId),
          child: DocumentsPage(),
        );
      case MenuConstants.financesDashboardId:
        // Finances v2 · tableau de bord.
        return const FinDashScreen(
          key: ValueKey(MenuConstants.financesDashboardId),
        );
      // Finances v2 · frais et échéances
      case MenuConstants.finFeesId:
        return const TightTextTheme(
          key: ValueKey(MenuConstants.finFeesId),
          child: FinFeesPage(),
        );
      // Key distinct par sous-menu : même raison que pour EnrollmentFeatureScope
      // ci-dessus — les 4 cas partagent ClassesFeatureScope (voire ClassesListPage,
      // même type, seul l'intent diffère) au même emplacement du switch ; sans Key,
      // Flutter réutiliserait le même State (donc les mêmes blocs, résultats de
      // recherche et roster déjà chargé) en basculant entre Classes/Organisation/
      // Liste classes/Liste disciplines.
      case MenuConstants.classesDashboardId:
        return const ClassesFeatureScope(
          key: ValueKey(MenuConstants.classesDashboardId),
          child: ClassesDashPage(),
        );
      case MenuConstants.organisationId:
        return const ClassesFeatureScope(
          key: ValueKey(MenuConstants.organisationId),
          child: ClassesDistributionPage(),
        );
      case MenuConstants.classesListId:
        return const ClassesFeatureScope(
          key: ValueKey(MenuConstants.classesListId),
          child: ClassListsPage(),
        );
      case MenuConstants.presencesId:
        return const AttendanceFeatureScope(child: ClassPresencePage());
      case MenuConstants.justificationsId:
        return const AttendanceFeatureScope(
          key: ValueKey(MenuConstants.justificationsId),
          child: JustificationQueuePage(),
        );
      case MenuConstants.disciplinesListId:
        return const ClassesFeatureScope(
          key: ValueKey(MenuConstants.disciplinesListId),
          child: ClassesListPage(intent: ClassesListIntent.disciplinesList()),
        );
      case MenuConstants.disciplinesDashboardId:
        return const AttendanceOverviewDashboardScope(
          child: AttendanceOverviewDashboardPage(),
        );
      case MenuConstants.myCoursesId:
        return BlocProvider<EvaluationsCubit>(
          key: const ValueKey(MenuConstants.myCoursesId),
          create: (_) => GetIt.instance<EvaluationsCubit>(),
          child: EvaluationsPage(tools: GetIt.instance<EvaluationTools>()),
        );
      case MenuConstants.courseProgrammeId:
        return BlocProvider<TeacherCoursesCubit>(
          key: const ValueKey(MenuConstants.courseProgrammeId),
          create: (_) => GetIt.instance<TeacherCoursesCubit>(),
          child: const TeacherCoursesPage(),
        );
      case MenuConstants.schoolProgrammesId:
        return BlocProvider<SchoolProgrammesCubit>(
          create: (_) => GetIt.instance<SchoolProgrammesCubit>(),
          child: const SchoolProgrammesPage(),
        );
      case MenuConstants.classCoursesId:
        return BlocProvider<ClassCoursesCubit>(
          create: (_) => GetIt.instance<ClassCoursesCubit>(),
          child: const ClassCoursesPage(),
        );
      case MenuConstants.classEvaluationsId:
        return BlocProvider<ClassEvaluationsCubit>(
          create: (_) => GetIt.instance<ClassEvaluationsCubit>(),
          child: const ClassEvaluationsPage(),
        );
      case MenuConstants.teacherJournalsId:
        return MultiBlocProvider(
          providers: [
            BlocProvider<TeacherJournalsCubit>(
              create: (_) => GetIt.instance<TeacherJournalsCubit>(),
            ),
            BlocProvider<TeacherSheetCubit>(
              create: (_) => GetIt.instance<TeacherSheetCubit>(),
            ),
          ],
          child: const TeacherJournalsPage(),
        );
      case MenuConstants.timetableId:
        return const ScheduleFeatureScope(child: TeacherTimetablePage());
      case MenuConstants.classJournalId:
        return const JournalFeatureScope(child: JournalCoordinatorPage());
      case MenuConstants.resultatsTableauId:
        return const ResultsDashboardPage();
      case MenuConstants.resultatsClasseId:
        return const ClassResultsPage();
      case MenuConstants.resultatsSaisieId:
        return const CotesFeatureScope(child: CoteSaisiePage());
      case MenuConstants.resultatsPalmaresId:
        return const PalmaresHomePage();
      case MenuConstants.resultatsBulletinsId:
        return const BulletinsFeatureScope(child: BulletinsPage());
      case MenuConstants.resultatsDocumentsId:
        return const ResultDocumentsHomePage();
      // Même page que la route hors coquille `/configuration/settings`, qui
      // reste servie pour le lien profond. Elle ne monte ni Scaffold ni AppBar
      // — elle peint son propre `AppPageBackground` — donc elle s'insère ici
      // telle quelle, sans chrome à démonter.
      case MenuConstants.configurationSchoolId:
        return const ConfigurationSettingsPage();
      default:
        return ShellUnderConstruction(title: title);
    }
  }
}

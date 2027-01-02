import 'package:school_app_flutter/core/auth/permission_policy.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';

/// Exigence d'accès d'un sous-module (ADR-014 §2.5).
class ModuleAccess {
  /// Permissions référencées par le vocabulaire de l'APK.
  final List<Perm> requires;

  /// Conjonction plutôt que disjonction — réservée aux écrans dont l'action
  /// franchit deux frontières d'autorité en un appel.
  final bool requiresAll;

  const ModuleAccess(this.requires, {this.requiresAll = false});
}

/// Exigences des **actions d'écriture** gardées, nommées une fois et lues par
/// les widgets comme par les tests (ADR-014 §2.11).
///
/// Elles sont ici, et non en littéral dans chaque widget, pour deux raisons.
/// D'abord la conjonction d'inscription était écrite à quatre endroits : quatre
/// occasions de diverger sur un contrôle d'accès. Ensuite, une conjonction que
/// **aucun rôle du template ne détient** bloque un métier au lieu de le
/// protéger — le corollaire appris à l'implémentation serveur — et cela ne se
/// vérifie que si la liste des exigences est énumérable.
///
/// Les deux valeurs viennent du chemin de POUSSÉE, pas du POST en ligne : les
/// points d'entrée `/sync` scellent une pièce numérotée en écrivant, donc
/// exigent `editique.write` en plus. Un 403 de permission n'y détruit plus la
/// saisie : le moteur la retient jusqu'au retour du droit (ADR-014 §13.3,
/// `outbox_permission_guard.dart`).

/// Créer, amorcer ou valider un dossier d'inscription (`POST /sync/enrollments`).
///
/// **Conjonction** : ce point d'entrée scelle une attestation en inscrivant,
/// d'où `editique.write` en plus.
const ModuleAccess kEnrollmentSubmitAccess = ModuleAccess([
  Perm.enrollmentWrite,
  Perm.editiqueWrite,
], requiresAll: true);

/// Instruire un cas disciplinaire : créer, faire avancer, classer sans suite,
/// commenter (`POST /sync/disciplinary-cases`).
///
/// Les quatre gestes partagent un agrégat et un point d'entrée : les séparer
/// laisserait la porte ouverte sur trois d'entre eux, ce qui est précisément ce
/// qui était arrivé.
/// **`discipline.write` seul** : `POST /sync/disciplinary-cases` n'exige rien
/// d'autre. Y ajouter `editique.write` par symétrie avec les deux exigences
/// voisines fermerait le module au surveillant général — ce serait bloquer un
/// métier, pas le protéger.
const ModuleAccess kDisciplineInstructAccess = ModuleAccess([
  Perm.disciplineWrite,
]);

/// Lire la Facturation — la fiche financière d'un élève, ses créances et ses
/// paiements.
///
/// **Disjonction** : la fiche montre les créances ET les paiements, mais le
/// secrétariat n'a que les premières. Lui fermer l'écran entier lui retirerait
/// une lecture qu'il détient.
///
/// Nommée plutôt que recopiée parce qu'elle sort désormais du menu : les états
/// vides de la caisse offrent « Ouvrir la facturation », et cette porte doit se
/// fermer exactement quand celle du menu se ferme. Deux copies de la même
/// exigence divergent au premier ajustement, et la divergence se verrait ici
/// comme un lien qui mène à un refus.
const ModuleAccess kBillingReadAccess = ModuleAccess([
  Perm.financeChargeRead,
  Perm.financePaymentRead,
]);

/// Encaisser un paiement (`POST /sync/payments`).
///
/// **Conjonction** : ce point d'entrée scelle le reçu en encaissant.
const ModuleAccess kPaymentCollectAccess = ModuleAccess([
  Perm.financePaymentWrite,
  Perm.editiqueWrite,
], requiresAll: true);

/// Enregistrer cette tablette pour le carnet de reçus (direction).
const ModuleAccess kDeviceEnrollAccess = ModuleAccess([
  Perm.financeDeviceEnroll,
]);

/// Imposer un taux de change autre que celui de l'école, sur le versement en
/// cours (guichet d'encaissement, bloc « Taux du jour »).
///
/// **Ni conjonction ni repli sur la grille** : corriger un taux ne change qu'un
/// versement, réécrire la grille change ce que toute l'école doit. Les fondre
/// donnerait le second à qui ne doit détenir que le premier.
///
/// ⚠️ **Délibérément ABSENTE de [kGuardedWriteActions] pour l'instant.** Aucun
/// rôle du template serveur ne détient encore `finance.rate.override` ; l'y
/// inscrire ferait rougir — à raison — le test « aucune exigence n'est hors de
/// portée de tous », qui dit qu'une exigence que personne ne détient est une
/// fonction inaccessible plutôt que protégée. **À inscrire le jour où le serveur
/// la sème**, en même temps que la copie du template dans
/// `role_journeys_test.dart` — et pas avant, sous peine d'ajuster un attendu
/// pour faire passer un test.
const ModuleAccess kRateOverrideAccess = ModuleAccess([
  Perm.financeRateOverride,
]);

/// Encaisser une vente boutique (`POST /sync/boutique/sales`), et réclamer son
/// reçu (`POST /boutique/sales/{id}/receipt`).
///
/// **Conjonction**, pour la même raison que l'encaissement de frais : ces deux
/// points d'entrée scellent une pièce numérotée en écrivant, et le serveur les
/// garde littéralement par `@RequiresBothPermissions`. Les deux routes exigent
/// la même paire — c'est pourquoi il n'y en a qu'une ici : réclamer un reçu
/// n'est pas un geste plus léger qu'encaisser, c'est le même scellement.
const ModuleAccess kBoutiqueCollectAccess = ModuleAccess([
  Perm.boutiqueSaleWrite,
  Perm.editiqueWrite,
], requiresAll: true);

/// Remettre un article déjà payé (`POST /sync/boutique/deliveries`). Aucune
/// pièce n'est scellée : le droit de vendre suffit.
const ModuleAccess kBoutiqueDeliverAccess = ModuleAccess([
  Perm.boutiqueSaleWrite,
]);

/// Réceptionner, ou confirmer un inventaire sans écart.
const ModuleAccess kBoutiqueStockWriteAccess = ModuleAccess([
  Perm.boutiqueStockWrite,
]);

/// Inventaire avec écart et comptage de départ : même point d'entrée, avec le
/// droit de corriger en plus. La direction seule : hors de
/// [kGuardedWriteActions], comme [kBoutiqueSaleCancelAccess] et
/// [kBoutiqueCatalogWriteAccess].
const ModuleAccess kBoutiqueStockAdjustAccess = ModuleAccess([
  Perm.boutiqueStockWrite,
  Perm.boutiqueStockAdjust,
], requiresAll: true);

/// Annuler une vente du jour.
const ModuleAccess kBoutiqueSaleCancelAccess = ModuleAccess([
  Perm.boutiqueSaleCancel,
]);

/// Créer, modifier, tarifer ou retirer un article, et reprendre un catalogue.
const ModuleAccess kBoutiqueCatalogWriteAccess = ModuleAccess([
  Perm.boutiqueCatalogWrite,
]);

/// Enregistrer un appel — le geste de celui qui constate (`POST /sync/attendance`).
const ModuleAccess kAttendanceRecordAccess = ModuleAccess([
  Perm.attendanceWrite,
]);

/// Corriger un appel **déjà enregistré**, pour un jour **révolu**
/// (`POST /sync/attendance`, même point d'entrée).
///
/// **Conjonction** : c'est la même écriture, plus le droit d'arbitrer. Il
/// garde, pour un jour passé, la réouverture (refaire le constat : liste,
/// statut, heure) **et la justification après coup** — le motif porte le
/// verdict justifiée / injustifiée, et poser « maladie » sur l'absence
/// d'hier efface une absence injustifiée d'un registre qui sert à convoquer
/// une famille (plan back, correction 3). Il garde aussi la clôture du mois.
/// Prendre l'appel en retard, ou rectifier et justifier celui du jour, reste
/// le geste de celui qui constate et n'exige que [kAttendanceRecordAccess].
///
/// ⚠️ Masquer n'est pas cosmétique ici. Cette écriture part par l'outbox, où un
/// 403 est classé TERMINAL : sans la garde, l'enseignant corrigerait hors ligne,
/// croirait avoir corrigé, et la saisie mourrait plus tard sans rattrapage.
const ModuleAccess kAttendanceAmendAccess = ModuleAccess([
  Perm.attendanceWrite,
  Perm.attendanceAmend,
], requiresAll: true);

/// Créer, modifier, dupliquer ou basculer une dépense
/// (`POST /sync/expenses`).
///
/// ⚠️ Masquer n'est pas cosmétique : l'écriture part par l'outbox, où un 403
/// est terminal — offert sans le droit, le geste mourrait plus tard, en
/// silence, sur une saisie que l'économe croit enregistrée.
const ModuleAccess kExpenseWriteAccess = ModuleAccess([Perm.expenseWrite]);

/// Prendre, remplacer ou retirer la photo d'un élève
/// (`PUT`/`DELETE /sync/students/{id}/photo`). Semée au secrétariat et à la
/// direction ; masquée sans elle, comme toute écriture qui part par l'outbox.
const ModuleAccess kStudentPhotoWriteAccess = ModuleAccess([
  Perm.studentPhotoWrite,
]);

/// Marquer « à renvoyer », lever, promettre (`POST /sync/recovery-marks`,
/// `/sync/payment-promises`). Masquée sans elle : le geste part par
/// l'outbox, où un 403 est terminal.
const ModuleAccess kRecoveryFollowUpWriteAccess = ModuleAccess([
  Perm.financeRecoveryWrite,
]);

/// Répartir, placer, transférer, rééquilibrer, annuler (Classes v2).
const ModuleAccess kClassroomAssignAccess = ModuleAccess([
  Perm.classroomAssign,
]);

/// Désigner le titulaire d'une classe : le préfet et la direction.
const ModuleAccess kHomeroomTeacherWriteAccess = ModuleAccess([
  Perm.classroomWrite,
]);

/// Désactiver ou réactiver un élève inscrit (`POST /sync/enrollment-suspensions`).
/// Masquée sans elle : le geste part par l'outbox, où un 403 est terminal.
const ModuleAccess kEnrollmentSuspendAccess = ModuleAccess([
  Perm.enrollmentSuspend,
]);

/// Corriger le niveau d'un élève inscrit
/// (`POST /sync/enrollment-level-corrections`). Masquée sans elle : le geste
/// part par l'outbox, où un 403 est terminal.
const ModuleAccess kEnrollmentLevelCorrectAccess = ModuleAccess([
  Perm.enrollmentLevelCorrect,
]);

/// Créer ou modifier la fiche d'un agent (`POST /sync/staff-members`). Poser
/// un contrat et verser une pièce ont leurs propres droits.
const ModuleAccess kStaffWriteAccess = ModuleAccess([Perm.hrStaffWrite]);

/// Pointer, justifier, effacer, valider et rouvrir le rapport du jour
/// (`POST /sync/staff-attendance`, gestes de jour).
///
/// ⚠️ Masquer n'est pas cosmétique : ces écritures partent par l'outbox, où
/// un 403 est terminal.
const ModuleAccess kStaffAttendanceWriteAccess = ModuleAccess([
  Perm.hrAttendanceWrite,
]);

/// Régler l'heure de début et la tolérance, clore le mois — le directeur, pas
/// le censeur.
const ModuleAccess kStaffAttendanceManageAccess = ModuleAccess([
  Perm.hrAttendanceManage,
]);

/// Rouvrir un mois clos, tant que sa paie n'est pas validée — la direction
/// seule. ⚠️ Le geste part par l'outbox, où un 403 est terminal.
const ModuleAccess kStaffAttendanceReopenAccess = ModuleAccess([
  Perm.hrAttendanceReopen,
]);

/// Lire la paie : montants, taux horaires, « Voir sa paie du mois »
/// (`hr.pay.read`) — l'économe et la direction.
const ModuleAccess kPayrollReadAccess = ModuleAccess([Perm.hrPayRead]);

/// Préparer la paie, la soumettre, verser un salaire, accorder une avance,
/// tenir le profil de paie d'un agent (`hr.pay.write`).
///
/// ⚠️ Masquer n'est pas cosmétique : ces écritures partent par l'outbox, où
/// un 403 est terminal.
const ModuleAccess kPayrollWriteAccess = ModuleAccess([Perm.hrPayWrite]);

/// Valider, renvoyer ou rouvrir la paie, et régler ses paramètres — la
/// direction (`hr.pay.manage`). Ni conjonction avec [kPayrollWriteAccess], ni
/// repli sur elle : valider n'est pas préparer.
const ModuleAccess kPayrollManageAccess = ModuleAccess([Perm.hrPayManage]);

/// Déclarer un paiement ou un arriéré déjà autorisé hors de l'application, y
/// joindre une preuve, annuler sa déclaration signalée (`hr.pay.declare`,
/// Paie v2). Ni repli sur [kPayrollWriteAccess], ni conjonction : préparer
/// n'est pas s'autoriser soi-même.
const ModuleAccess kPayrollDeclareAccess = ModuleAccess([Perm.hrPayDeclare]);

/// Retirer une dépense du registre, ou la restaurer
/// (`POST /sync/expenses/{id}/deletion`). Retirer n'est pas saisir : une école
/// peut confier l'un sans l'autre.
const ModuleAccess kExpenseWithdrawAccess = ModuleAccess([Perm.expenseDelete]);

/// Accorder ou refuser une demande (`POST /sync/expenses/{id}/decision`).
///
/// **Ni conjonction avec [kExpenseWriteAccess], ni repli sur elle** : décider
/// n'est pas saisir. Les fondre donnerait le droit de trancher à quiconque peut
/// déposer une demande, et le circuit ne garderait plus rien. La propriété, en
/// revanche, n'entre pas en compte : seule la direction décide, y compris sur
/// ses PROPRES demandes — refuser l'auto-approbation les aurait gelées pour
/// toujours (A11 abandonnée, `DEPENSES_PLAN.md` §13 ; le serveur n'émet pas
/// `SELF_APPROVAL_FORBIDDEN`, le code n'est plus reconnu qu'en lecture).
const ModuleAccess kExpenseDecideAccess = ModuleAccess([Perm.expenseDecide]);

/// Arrêter une dépense récurrente : son demandeur, ou la direction. La
/// propriété se juge à l'écran, puis au serveur.
const ModuleAccess kExpenseStopRecurrenceAccess = ModuleAccess([
  Perm.expenseWrite,
  Perm.expenseDecide,
]);

/// Constater le décaissement d'une demande accordée
/// (`POST /sync/expenses/{id}/payment`).
///
/// Séparée de la décision parce que ce ne sont pas les mêmes mains : la
/// direction accorde, l'économat décaisse. Une école qui confie les deux au
/// même compte le fera en lui donnant les deux droits — c'est son choix, et il
/// reste lisible.
const ModuleAccess kExpensePayAccess = ModuleAccess([Perm.expensePay]);

/// Joindre une pièce facultative à une dépense (v2 §2.4) : celui qui dépose
/// la demande, ou celui qui la paie.
const ModuleAccess kExpenseAttachAccess = ModuleAccess([
  Perm.expenseWrite,
  Perm.expensePay,
]);

/// Annuler une décision déjà rendue et ramener la demande en attente
/// (`POST /sync/expenses/{id}/reopen`).
///
/// Le filet de la direction, et le seul geste du circuit qui défait. Le donner
/// à qui dépose reviendrait à lui donner le dernier mot sur son propre refus.
const ModuleAccess kExpenseReopenAccess = ModuleAccess([Perm.expenseReopen]);

/// Déclarer une dépense déjà payée, photo du bon comprise
/// (`POST /sync/expenses/declarations`, v3). C'est aussi l'interrupteur de la
/// déclaration (F35) : sans ce droit, le bon de sortie ne propose que
/// « pour autorisation ».
const ModuleAccess kExpenseDeclareAccess = ModuleAccess([Perm.expenseDeclare]);

/// ⚠️ **Les trois accès du circuit — et celui de la déclaration — sont
/// délibérément ABSENTS de
/// [kGuardedWriteActions]**, pour la raison exacte de [kRateOverrideAccess] :
/// aucun rôle du template serveur ne détient encore `expense.decide`,
/// `expense.pay` ni `expense.reopen`. Les y inscrire ferait rougir — à raison —
/// le test « aucune exigence n'est hors de portée de tous ». **À inscrire le
/// jour où le back sème ces droits (lots C0→C3)**, en même temps que la copie
/// du template dans `role_journeys_test.dart`, et pas avant.

/// Lire les communiqués, et ce qu'un élève a reçu (Recouvrement v3).
const ModuleAccess kAnnouncementReadAccess = ModuleAccess([
  Perm.communicationAnnouncementRead,
]);

/// Rédiger, programmer, envoyer ou annuler un communiqué aux parents
/// (`/api/v1/announcements`, en ligne). L'envoi est irréversible et ne passe
/// par aucun circuit de validation : masquer le geste est le seul garde-fou
/// de la tablette.
const ModuleAccess kAnnouncementSendAccess = ModuleAccess([
  Perm.communicationAnnouncementSend,
]);

/// Créer, modifier ou supprimer un modèle de communiqué. Une autorité à part :
/// réécrire un modèle change ce que toute l'école enverra ensuite.
const ModuleAccess kAnnouncementTemplateWriteAccess = ModuleAccess([
  Perm.communicationTemplateWrite,
]);

/// Créer, modifier ou annoncer une évaluation sur le cours d'un enseignant :
/// la direction et la direction des études.
const ModuleAccess kEvaluationDirectionAccess = ModuleAccess([
  Perm.academicsEvaluationManage,
]);

/// Publier le sujet, le corrigé ou les notes d'une évaluation aux parents :
/// l'enseignant du cours, ou la direction pour toute l'école.
const ModuleAccess kEvaluationPublishAccess = ModuleAccess([
  Perm.academicsEvaluationPublish,
  Perm.academicsPublicationManage,
]);

/// Créer une caisse, ajuster le montant qu'elle détient, rouvrir une journée :
/// le promoteur seul (`POST /treasury/cash-registers…`).
const ModuleAccess kTreasuryRegisterWriteAccess = ModuleAccess([
  Perm.treasuryRegisterWrite,
]);

/// Clôturer une caisse, répondre à une ligne arrivée après une clôture : la
/// caissière ou le promoteur (`POST /treasury/days/{date}/closures…`).
const ModuleAccess kTreasuryCloseAccess = ModuleAccess([Perm.treasuryClose]);

/// Clôturer une étape ou une période : sceller un bulletin numéroté par élève.
/// Les deux droits, comme le serveur (direction, administration académique).
const ModuleAccess kBulletinsClotureAccess = ModuleAccess([
  Perm.academicsGradeSeal,
  Perm.editiqueWrite,
], requiresAll: true);

/// Marquer des bulletins scellés comme remis aux parents, et annuler une
/// remise le jour même (`POST /academics/bulletins/remises…`).
const ModuleAccess kBulletinsRemiseAccess = ModuleAccess([
  Perm.academicsBulletinDeliver,
]);

/// Clôturer une période pour toute l'école depuis le tableau de bord
/// Résultats : sceller, comme l'écran Bulletins, et lire les chiffres.
const ModuleAccess kResultsCloseAccess = ModuleAccess([
  Perm.academicsStatsRead,
  Perm.academicsGradeSeal,
  Perm.editiqueWrite,
], requiresAll: true);

/// Rouvrir la dernière période close, avec un motif : la direction seule
/// (D1). Hors de [kGuardedWriteActions], comme la mise en service : aucun
/// rôle opérationnel n'a à la porter.
const ModuleAccess kPeriodReopenAccess = ModuleAccess([
  Perm.academicsStatsRead,
  Perm.academicsPeriodReopen,
], requiresAll: true);

/// Toutes les actions d'écriture gardées, avec le libellé qui sert aux
/// messages d'échec. Énumérées pour qu'un test puisse vérifier qu'aucune n'est
/// hors de portée de tous les rôles.
const Map<String, ModuleAccess> kGuardedWriteActions = {
  'valider une inscription': kEnrollmentSubmitAccess,
  'encaisser un paiement': kPaymentCollectAccess,
  'encaisser une vente boutique': kBoutiqueCollectAccess,
  'remettre un article payé': kBoutiqueDeliverAccess,
  'réceptionner un article': kBoutiqueStockWriteAccess,
  'émettre une pièce': ModuleAccess([Perm.editiqueWrite]),
  'clôturer une étape (bulletins)': kBulletinsClotureAccess,
  'marquer un bulletin comme remis': kBulletinsRemiseAccess,
  'clôturer une période pour l\'école': kResultsCloseAccess,
  'enregistrer un appel': kAttendanceRecordAccess,
  'corriger un appel d\'un jour révolu': kAttendanceAmendAccess,
  'instruire un cas disciplinaire': kDisciplineInstructAccess,
  'créer une évaluation / saisir des notes': ModuleAccess([
    Perm.academicsGradeWrite,
  ]),
  'créer une évaluation pour un enseignant': kEvaluationDirectionAccess,
  'publier une évaluation aux parents': kEvaluationPublishAccess,
  'répartir ou affecter des élèves': kClassroomAssignAccess,
  'désigner le titulaire d\'une classe': kHomeroomTeacherWriteAccess,
  'enregistrer une dépense': kExpenseWriteAccess,
  'retirer une dépense': kExpenseWithdrawAccess,
  'photographier un élève': kStudentPhotoWriteAccess,
  'désactiver ou réactiver un élève': kEnrollmentSuspendAccess,
  'suivre le recouvrement (renvois, promesses)': kRecoveryFollowUpWriteAccess,
  'corriger le niveau d\'un élève': kEnrollmentLevelCorrectAccess,
  'envoyer un communiqué aux parents': kAnnouncementSendAccess,
  'tenir les modèles de communiqué': kAnnouncementTemplateWriteAccess,
};

/// **Source unique** du mapping sous-module → permissions requises.
///
/// La grille d'accueil et la barre latérale décrivent la même arborescence
/// depuis deux fabriques distinctes. Si chacune déclarait ses exigences, elles
/// divergeraient au premier ajout — et la divergence porterait sur des droits :
/// une tuile offerte à l'accueil, absente du menu, ou l'inverse. Les deux lisent
/// donc cette table, et un test les compare pour le vérifier.
///
/// C'est du **vocabulaire d'UI** : le serveur ne connaît ni les modules ni les
/// icônes, seulement les permissions (§2.5). Changer ce mapping est un
/// redéploiement client assumé ; donner ou retirer un droit reste, lui, une
/// opération 100 % serveur.
const Map<String, Map<String, ModuleAccess>> kModuleAccessRegistry = {
  MenuConstants.inscriptionsMenuId: {
    MenuConstants.inscriptionsDashboardId: ModuleAccess([
      Perm.enrollmentStatsRead,
    ]),
    // La liste s'ouvre en lecture (spec Inscriptions v1 §0 : sans droit
    // d'agir, les dossiers s'ouvrent en consultation). Créer, modifier ou
    // réinscrire restent gardés par `kEnrollmentSubmitAccess` sur les gestes.
    MenuConstants.premiereInscriptionId: ModuleAccess([Perm.enrollmentRead]),
    MenuConstants.reInscriptionsId: ModuleAccess([Perm.enrollmentRead]),
    MenuConstants.preInscriptionsId: ModuleAccess([Perm.enrollmentRead]),
  },
  MenuConstants.financesMenuId: {
    MenuConstants.financesDashboardId: ModuleAccess([Perm.financeStatsRead]),
    // Même exigence que le lien « Ouvrir la facturation » des états vides de la
    // caisse : une seule définition, pour que les deux portes s'ouvrent et se
    // ferment ensemble.
    MenuConstants.facturationsId: kBillingReadAccess,
    // Qui encaisse ET sort des tickets règle son imprimante. `editique.read`
    // seul ouvrait le menu Finances au secrétariat, pour ce seul écran.
    MenuConstants.ticketPrinterId: kTicketPrinterSettingsAccess,
    // Finances v2 · frais et échéances : la lecture du barème ouvre l'écran ;
    // écrire (`finance.grid.write`) se garde dans la page, qui se lit sans
    // bouton pour qui ne l'a pas.
    MenuConstants.finFeesId: ModuleAccess([Perm.financeGridRead]),
  },
  // Le contrôle ne lit que des créances et leur solde : `finance.charge.read`
  // suffit, et c'est exactement ce que détient le secrétariat. Qui le détient
  // franchit aussi la disjonction de la Facturation, donc la fiche financière
  // ouverte depuis cet écran reste atteignable — alors même que le contrôle a
  // quitté le module Finances pour le sien.
  MenuConstants.recouvrementMenuId: {
    // Recouvrement v2 (arbitrage du 2026-11-22) : le tableau de bord est
    // calculé par le serveur, et ses chiffres sont sous `finance.stats.read`,
    // comme les autres tableaux de bord. Sa liste nominative demande en plus
    // `finance.charge.read` : sans ce second droit, les chiffres restent et la
    // liste dit ce qui lui manque (403 en place).
    MenuConstants.recouvrementDashboardId: ModuleAccess([
      Perm.financeStatsRead,
    ]),
    MenuConstants.recouvrementControlId: ModuleAccess([Perm.financeChargeRead]),
  },
  MenuConstants.boutiqueMenuId: {
    // La caisse s'OUVRE sur la seule lecture des ventes — encaisser est gardé à
    // part, par [kBoutiqueCollectAccess]. Exiger ici la paire d'écriture
    // fermerait l'écran à qui a le droit de consulter la caisse du jour sans
    // tenir le guichet.
    //
    // `boutique.catalog.read` n'est PAS exigé de la caisse, et c'est délibéré : sans elle le
    // serveur caviarde la section `boutiqueArticles` du référentiel à `null`,
    // et l'écran doit dire « catalogue non communiqué » — pas rester
    // inatteignable. Un écran fermé n'apprend rien ; un écran qui nomme le
    // droit manquant, si.
    // Le tableau de bord lit les MÊMES ventes — au serveur, sous la même
    // permission, qui est aussi celle de R8 et R9 : même droit. Le distinguer
    // n'inventerait qu'une permission que le serveur ne connaît pas.
    MenuConstants.boutiqueDashboardId: ModuleAccess([Perm.boutiqueSaleRead]),
    MenuConstants.boutiqueAchatsId: ModuleAccess([Perm.boutiqueSaleRead]),
    // Cette page EST le catalogue : sans le droit de le lire, elle n'aurait
    // rien à montrer.
    MenuConstants.boutiqueStockId: ModuleAccess([Perm.boutiqueCatalogRead]),
  },
  MenuConstants.expenseMenuId: {
    // Les deux écrans lisent la MÊME liste locale : même droit. Écrire et
    // retirer sont gardés à part, geste par geste ([kExpenseWriteAccess],
    // [kExpenseWithdrawAccess]) — un compte qui consulte doit pouvoir lire le
    // registre sans pouvoir le modifier.
    MenuConstants.expenseDashboardId: ModuleAccess([Perm.expenseRead]),
    MenuConstants.expenseRegisterId: ModuleAccess([Perm.expenseRead]),
    // La file LIT la même liste locale : `expense.read` suffit. Lui demander
    // `expense.decide` la fermerait à celui qui dépose — or il doit y voir sa
    // demande attendre, et pouvoir la relancer ou la retirer.
    MenuConstants.expenseQueueId: ModuleAccess([Perm.expenseRead]),
    // La Paie vue de la caisse : le droit de la Paie, pas celui des dépenses.
    // Verser est gardé geste par geste ([kPayrollWriteAccess]).
    MenuConstants.expenseSalariesId: ModuleAccess([Perm.hrPayRead]),
  },
  // Les trois écrans de la trésorerie se LISENT sous `treasury.read` ; créer,
  // ajuster et clôturer sont gardés geste par geste.
  MenuConstants.treasuryMenuId: {
    MenuConstants.treasuryDashboardId: ModuleAccess([Perm.treasuryRead]),
    MenuConstants.treasuryClosingId: ModuleAccess([Perm.treasuryRead]),
    MenuConstants.treasuryConfigId: ModuleAccess([Perm.treasuryRead]),
  },
  // Le calendrier se LIT sous `calendar.read` ; ajouter, créer, dupliquer et
  // publier sont gardés geste par geste (K10).
  MenuConstants.agendaMenuId: {
    MenuConstants.schoolCalendarId: ModuleAccess([Perm.calendarRead]),
    // Les versions publiées de toutes les classes descendent sous
    // `schedule.read` (A17) ; construire et publier sous `schedule.write`.
    MenuConstants.classTimetableId: ModuleAccess([Perm.scheduleRead]),
  },
  // RH · Personnel : les deux écrans lisent le fichier local du personnel
  // sous `hr.staff.read`. Tant que le serveur ne sème pas ce droit, le module
  // reste masqué. Créer ou modifier une fiche reste gardé geste par geste
  // ([kStaffWriteAccess]).
  MenuConstants.hrPersonnelMenuId: {
    MenuConstants.hrPersonnelDashboardId: ModuleAccess([Perm.hrStaffRead]),
    MenuConstants.hrPersonnelFileId: ModuleAccess([Perm.hrStaffRead]),
  },
  // RH · Présences : tout se lit sous `hr.attendance.read` ; pointer, valider,
  // clore et régler restent gardés geste par geste (write / manage).
  MenuConstants.hrPresenceMenuId: {
    MenuConstants.hrPresenceDashboardId: ModuleAccess([Perm.hrAttendanceRead]),
    MenuConstants.hrPresenceFicheId: ModuleAccess([Perm.hrAttendanceRead]),
    MenuConstants.hrPresenceRegisterId: ModuleAccess([Perm.hrAttendanceRead]),
    MenuConstants.hrPresenceRecapId: ModuleAccess([Perm.hrAttendanceRead]),
  },
  // RH · Paie : tout se lit sous `hr.pay.read` — le barème aussi, que
  // l'économe consulte ; préparer et verser, valider et régler, modifier le
  // barème sont gardés geste par geste (write / manage).
  MenuConstants.hrPayrollMenuId: {
    // Le tableau de bord lit les mêmes lignes que le livre : même droit. Son
    // PDF nominatif (Q7) est servi sous `hr.pay.read` seul.
    MenuConstants.hrPayrollDashboardId: ModuleAccess([Perm.hrPayRead]),
    MenuConstants.hrPayrollPaymentsId: ModuleAccess([Perm.hrPayRead]),
    MenuConstants.hrPayrollRecordsId: ModuleAccess([Perm.hrPayRead]),
    MenuConstants.hrPayrollAdvancesId: ModuleAccess([Perm.hrPayRead]),
    MenuConstants.hrPayrollArrearsId: ModuleAccess([Perm.hrPayRead]),
    MenuConstants.hrPayrollSettingsId: ModuleAccess([Perm.hrPayRead]),
  },
  MenuConstants.communicationMenuId: {
    // Lire suffit à ouvrir la liste et le détail ; écrire et envoyer sont
    // gardés geste par geste ([kAnnouncementSendAccess]).
    MenuConstants.communicationAnnouncementsId: ModuleAccess([
      Perm.communicationAnnouncementRead,
    ]),
    // Les modèles se lisent avec le même droit ; les écrire est gardé à part
    // ([kAnnouncementTemplateWriteAccess]).
    MenuConstants.communicationTemplatesId: ModuleAccess([
      Perm.communicationAnnouncementRead,
    ]),
  },
  MenuConstants.classesMenuId: {
    MenuConstants.classesDashboardId: ModuleAccess([Perm.classroomStatsRead]),
    MenuConstants.organisationId: ModuleAccess([Perm.classroomRead]),
    MenuConstants.classesListId: ModuleAccess([Perm.classroomRead]),
  },
  MenuConstants.disciplinesMenuId: {
    MenuConstants.disciplinesDashboardId: ModuleAccess([
      Perm.attendanceStatsRead,
    ]),
    MenuConstants.presencesId: ModuleAccess([Perm.attendanceRead]),
    // Le flux et la décision exigent tous deux `attendance.amend`.
    MenuConstants.justificationsId: ModuleAccess([Perm.attendanceAmend]),
    MenuConstants.disciplinesListId: ModuleAccess([Perm.disciplineRead]),
  },
  MenuConstants.coursesMenuId: {
    // L'emploi du temps **d'un professeur** : le sien, ou celui qu'on choisit
    // avec `teacher.read`. `schedule.read` seul lit les classes (Agenda).
    MenuConstants.timetableId: ModuleAccess([
      Perm.scheduleRead,
      Perm.academicsCourseRead,
    ], requiresAll: true),
    MenuConstants.courseProgrammeId: ModuleAccess([Perm.academicsCourseRead]),
    MenuConstants.classJournalId: ModuleAccess([Perm.academicsCourseRead]),
    MenuConstants.myCoursesId: ModuleAccess([Perm.academicsCourseRead]),
  },
  MenuConstants.teachingMenuId: {
    MenuConstants.schoolProgrammesId: ModuleAccess([
      Perm.academicsProgrammeManage,
    ]),
    MenuConstants.classCoursesId: ModuleAccess([Perm.academicsCourseWrite]),
    MenuConstants.classEvaluationsId: ModuleAccess([
      Perm.academicsEvaluationReview,
    ]),
    MenuConstants.teacherJournalsId: ModuleAccess([
      Perm.academicsJournalReview,
    ]),
  },
  MenuConstants.resultatsMenuId: {
    MenuConstants.resultatsTableauId: ModuleAccess([Perm.academicsStatsRead]),
    MenuConstants.resultatsClasseId: ModuleAccess([Perm.academicsResultRead]),
    MenuConstants.resultatsSaisieId: ModuleAccess([Perm.academicsGradeEnter]),
    MenuConstants.resultatsPalmaresId: ModuleAccess([Perm.academicsResultRead]),
    MenuConstants.resultatsBulletinsId: ModuleAccess([
      Perm.academicsResultRead,
    ]),
    MenuConstants.resultatsDocumentsId: ModuleAccess([
      Perm.academicsResultRead,
    ]),
  },
  MenuConstants.documentsMenuId: {
    MenuConstants.documentsStudentId: ModuleAccess([Perm.editiqueRead]),
  },
  // Les réglages de l'école, une fois celle-ci en service. Même exigence que
  // l'assistant dont ils rouvrent les écrans : ce sont les mêmes champs, sur la
  // même école — les fermer moins fort ici ouvrirait par la porte de derrière
  // ce que `kStandaloneRouteAccess` garde par la porte d'entrée.
  MenuConstants.configurationMenuId: {
    MenuConstants.configurationSchoolId: ModuleAccess([
      Perm.schoolProvisioningWrite,
    ]),
  },
};

/// Sous-modules **retirés de la navigation par décision produit**, sans rapport
/// avec les droits (2026-09-01 : Réinscription et Pré-inscription, « pour le
/// moment » ; Réinscription rétablie le 2026-11-30 avec la refonte
/// Inscriptions v1).
///
/// Volontairement séparé de [kModuleAccessRegistry] : un écran masqué n'est pas
/// un écran interdit. Les mêler dirait à un porteur légitime qu'il n'a pas le
/// droit, là où l'écran est simplement retiré — et le jour où on le rétablit,
/// on ne saurait plus lequel des deux motifs le tenait fermé.
///
/// Conséquences, à connaître avant d'y toucher :
///  - les deux surfaces de navigation (barre latérale et grille d'accueil)
///    lisent cette liste par [isSubMenuOffered], donc ne peuvent pas diverger ;
///  - la **route reste gardée par les seules permissions** : un lien direct
///    vers `/inscriptions/re-inscriptions` ouvre encore l'écran pour qui a
///    `enrollment.read`. C'est délibéré — plus rien n'y mène dans l'UI, et
///    fermer la route ici rendrait un refus de droits mensonger.
///
/// Pour rétablir un écran : retirer son identifiant de cette liste. Rien
/// d'autre n'a été démonté.
const Set<String> kHiddenSubMenus = {MenuConstants.preInscriptionsId};

/// Vrai si [subMenuId] doit être **offert par la navigation** : ni masqué par
/// décision produit, ni fermé par les droits.
///
/// C'est ce que les deux fabriques appellent — jamais [canAccessSubMenu] en
/// direct, qui ne répond qu'à la question des droits et sert la garde de route.
bool isSubMenuOffered(String subMenuId, List<String>? permissions) =>
    !kHiddenSubMenus.contains(subMenuId) &&
    canAccessSubMenu(subMenuId, permissions);

/// Vrai si [subMenuId] est accessible avec [permissions].
///
/// Un sous-module **non déclaré** est visible : la table décrit ce qui est
/// gardé, et l'accueil (item feuille, sans sous-menu) n'a rien à garder. C'est
/// le seul endroit du dispositif où l'absence ouvre — ailleurs, tout échoue
/// vers le refus. La contrepartie est le test qui vérifie que chaque
/// sous-menu réellement offert par les fabriques figure bien ici.
bool canAccessSubMenu(String subMenuId, List<String>? permissions) {
  final access = _accessOf(subMenuId);
  if (access == null) return true;
  if (permissions == null) return false;
  return canAccess(
    requires: access.requires,
    permissions: permissions,
    requiresAll: access.requiresAll,
  );
}

/// Vrai si [menuId] doit apparaître : au moins un de ses sous-modules est
/// accessible. Un menu sans sous-module déclaré (l'accueil) reste visible.
bool canAccessMenu(String menuId, List<String>? permissions) {
  final subMenus = kModuleAccessRegistry[menuId];
  if (subMenus == null) return true;
  return subMenus.keys.any((id) => canAccessSubMenu(id, permissions));
}

/// Routes de premier niveau, **hors coquille** : leur second segment est un mot
/// littéral (`detail`) et non un identifiant de sous-menu, si bien qu'elles
/// échappaient à la garde ci-dessous.
///
/// Le détail/wizard d'inscription est la seule de la production à ce jour.
/// Plancher `enrollment.read` et non l'exigence d'écriture : la même route sert
/// la consultation d'un dossier finalisé, que la comptabilité détient
/// légitimement. L'écriture reste gardée sur ses propres boutons, par
/// [kEnrollmentSubmitAccess].
///
/// **Ne pas déclarer `enrollments` dans [kModuleAccessRegistry]** : le test
/// d'accord menu↔garde exigerait alors qu'il soit visible au menu, où il n'a
/// rien à faire. `configuration`, lui, y figure — et c'est délibéré : ses
/// réglages sont bel et bien offerts au menu (cf. ci-dessus), et les deux
/// déclarations exigent la même permission, si bien que l'accord tient.
const Map<String, ModuleAccess> kStandaloneRouteAccess = {
  'enrollments': ModuleAccess([Perm.enrollmentRead]),
  // L'assistant de mise en service : hors coquille parce qu'il doit être
  // atteignable AVANT que l'école ait une année académique — donc avant que la
  // coquille et son menu aient quoi que ce soit à afficher.
  //
  // Cette entrée garde AUSSI `/configuration/settings`, atteint en lien profond
  // hors coquille : `canAccessLocation` s'arrête au premier segment. Le registre
  // ci-dessus décide, lui, de la visibilité au menu et du rendu en coquille.
  //
  // `school.provisioning.write`, jamais `platform.school.provision` : cf.
  // [Perm.schoolProvisioningWrite].
  'configuration': ModuleAccess([Perm.schoolProvisioningWrite]),
  // La séance photo : plein écran hors coquille, au-dessus des listes
  // d'inscription. Un lien profond n'y mène pas sans le droit de photographier.
  'student-photo': kStudentPhotoWriteAccess,
};

/// Imprimer les tickets de caisse dus (« Tickets à imprimer », son bandeau,
/// l'invite de l'écran de succès). **`editique.read`** : c'est le pull des
/// pièces qui apporte le numéro définitif — sans ce droit, la file ne se
/// remplirait jamais de rien d'imprimable (réponse du back du 2026-10-28).
///
/// Encaisser exige déjà `editique.write`, et les gabarits serveur donnent
/// toujours la lecture avec l'écriture ; mais les droits se règlent école par
/// école, et rien n'interdit de retirer l'une sans l'autre.
const ModuleAccess kTicketPrintAccess = ModuleAccess([Perm.editiqueRead]);

/// Finances ▸ Imprimante de tickets : le guichet qui encaisse et imprime.
const ModuleAccess kTicketPrinterSettingsAccess = ModuleAccess([
  Perm.editiqueRead,
  Perm.financePaymentRead,
], requiresAll: true);

/// « Relancer » le reçu qu'un accusé n'a pas rapporté
/// (`POST /finance/payments/{id}/receipt`).
const ModuleAccess kTicketReceiptRetryAccess = ModuleAccess([
  Perm.editiqueWrite,
]);

/// Pages imbriquées SOUS un sous-menu, et plus fermées que lui : leur segment
/// littéral, n'importe où après le sous-menu, ajoute son exigence à la sienne.
const Map<String, ModuleAccess> kNestedRouteAccess = {
  MenuConstants.ticketsToPrintSegment: kTicketPrintAccess,
};

/// Vrai si [location] est atteignable avec [permissions].
///
/// Les routes de la coquille ont la forme `/{menu}/{sousMenu}[/…]` : le second
/// segment **est** l'identifiant de sous-menu de cette table. La garde de route
/// n'a donc pas sa propre déclaration — elle interroge la même source que la
/// grille d'accueil et la barre latérale, ce qu'exige l'invariant « une seule
/// politique côté client » (ADR-014 §2.9). Les routes de premier niveau, elles,
/// passent par [kStandaloneRouteAccess].
///
/// Les chemins à un seul segment (`/home`, `/login`, `/splash`) et ceux dont le
/// second segment n'est déclaré nulle part (galerie de composants en debug)
/// passent : les tables décrivent ce qui est gardé, pas ce qui existe.
bool canAccessLocation(Uri location, List<String>? permissions) {
  final segments = location.pathSegments;
  if (segments.isEmpty) return true;

  final standalone = kStandaloneRouteAccess[segments.first];
  if (standalone != null) {
    return canAccess(
      requires: standalone.requires,
      permissions: permissions,
      requiresAll: standalone.requiresAll,
    );
  }

  if (segments.length < 2) return true;
  if (!canAccessSubMenu(segments[1], permissions)) return false;
  for (final segment in segments.skip(2)) {
    final nested = kNestedRouteAccess[segment];
    if (nested == null) continue;
    final allowed = canAccess(
      requires: nested.requires,
      permissions: permissions,
      requiresAll: nested.requiresAll,
    );
    if (!allowed) return false;
  }
  return true;
}

ModuleAccess? _accessOf(String subMenuId) {
  for (final subMenus in kModuleAccessRegistry.values) {
    final access = subMenus[subMenuId];
    if (access != null) return access;
  }
  return null;
}

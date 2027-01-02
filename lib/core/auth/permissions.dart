/// Catalogue des permissions connues du client (ADR-014 §2.6/§2.7).
///
/// **Le typage vit ici, jamais sur le fil.** L'ensemble reçu du serveur reste
/// un ensemble OUVERT de chaînes (`AuthState.permissions`) : une permission
/// inédite y survit intacte, ce qu'un `enum + UNKNOWN` à la désérialisation
/// détruirait en fusionnant toutes les inconnues en un seul jeton. Cet enum ne
/// sert donc **qu'à référencer** les permissions que le code connaît — registre
/// de modules, gardes d'action, garde de route — pour y gagner l'autocomplétion
/// et l'erreur de compilation sur une faute de frappe.
///
/// Ne jamais s'en servir pour parser une réponse serveur : le catalogue serveur
/// peut grandir sans release de l'application, et une valeur absente d'ici doit
/// simplement être ignorée en silence.
///
/// **Une valeur sur le fil ne se renomme pas** (ADR-014 §2.7) : une fois une
/// école seedée, la chaîne est une donnée en base *et* une constante compilée
/// dans l'APK. La renommer imposerait une migration de données **et** une
/// release client. Le test `permissions_test.dart` fige la table complète
/// `(nom, valeur)` pour qu'un glissement ne puisse pas être involontaire.
///
/// Le préfixe est le nom du contexte métier, jamais un synonyme : `finance`
/// (pas `billing`), `enrollment`, `attendance`, `academics`, `discipline`.
enum Perm {
  // ── Inscriptions ──────────────────────────────────────────────────────────
  enrollmentRead('enrollment.read'),
  enrollmentWrite('enrollment.write'),
  enrollmentDelete('enrollment.delete'),
  enrollmentStatsRead('enrollment.stats.read'),

  /// Désactiver ou réactiver un élève inscrit (`POST /sync/enrollment-suspensions`).
  ///
  /// Séparée de [enrollmentWrite] : suspendre retire l'élève des appels, des
  /// notes et du recouvrement sans toucher à son dossier. Semée au secrétariat
  /// et à la direction.
  enrollmentSuspend('enrollment.suspend'),

  /// Corriger le niveau d'un élève inscrit
  /// (`POST /sync/enrollment-level-corrections`).
  ///
  /// Séparée de [enrollmentWrite] et de [enrollmentSuspend] : le geste
  /// remplace les créances de l'élève par celles de la grille d'un autre
  /// niveau, il déplace donc de l'argent dû. Semée à la direction et au
  /// secrétariat (D2). ⚠️ Déclarée avant que le serveur ne la sème (lot back B).
  enrollmentLevelCorrect('enrollment.level.correct'),

  // ── Finances ──────────────────────────────────────────────────────────────
  // `charge` (créances), `payment` (caisse) et `grid` (grille tarifaire) sont
  // trois autorités distinctes : encaisser n'est pas réécrire les montants de
  // l'école, qui sont sa source unique de vérité monétaire.
  financeChargeRead('finance.charge.read'),
  financeChargeWrite('finance.charge.write'),
  financeChargeDelete('finance.charge.delete'),
  financePaymentRead('finance.payment.read'),
  financePaymentWrite('finance.payment.write'),

  /// Annuler un versement, seul ou en le remplaçant (« Corriger »).
  ///
  /// Séparée de [financePaymentWrite] : encaisser ajoute de l'argent à la
  /// caisse, annuler en retire — y compris sur un jour déjà clos. Le serveur
  /// exige en plus `editique.cancel`, puisque le reçu est annulé avec le
  /// versement.
  financePaymentCancel('finance.payment.cancel'),

  /// Enregistrer ou révoquer une tablette de caisse (carnet de reçus, audit
  /// FAC-01) — la direction seule (DIRECTOR, SUPER_ADMIN, contrat S1).
  financeDeviceEnroll('finance.device.enroll'),
  financeGridRead('finance.grid.read'),
  financeGridWrite('finance.grid.write'),
  financeStatsRead('finance.stats.read'),

  /// Marquer un élève « à renvoyer », lever la marque, poser ou annuler une
  /// promesse de paiement (Recouvrement v3, § 2). Semée pour ACCOUNTANT et
  /// DIRECTOR : le percepteur qui tient le contrôle des frais l'a.
  financeRecoveryWrite('finance.recovery.write'),

  /// Imposer au guichet un taux de change **autre** que celui de l'école, sur
  /// un versement en cours.
  ///
  /// Séparée de [financeGridWrite] à dessein. Les deux touchent à la vérité
  /// monétaire, mais pas à la même échelle : réécrire la grille change ce que
  /// TOUTE l'école doit, corriger un taux ne change qu'un versement, devant le
  /// parent qui a posé les billets. Se rabattre sur `finance.grid.write`
  /// donnerait à qui peut corriger un taux le pouvoir de réécrire les montants
  /// de l'école entière — exactement la fusion que l'ADR-014 §125 refuse.
  ///
  /// ⚠️ **Semée par le serveur avant que cette garde ne serve à quelque chose.**
  /// Tant qu'aucun rôle ne la détient, le déclencheur est masqué pour tous : le
  /// taux de l'école s'applique, ce qui est le repli sûr — mais la fonction est
  /// alors inaccessible, pas protégée.
  financeRateOverride('finance.rate.override'),

  // ── Boutique ──────────────────────────────────────────────────────────────
  // Caisse point-de-vente (ADR-020). La scission `catalog` / `sale` reprend
  // celle de `finance.grid` / `finance.payment`, et pour la même raison : si
  // celui qui tient la caisse pouvait réécrire la grille, l'interdiction du
  // prix libre ne garderait plus rien — il suffirait de baisser le prix, de
  // vendre, puis de le remettre. Le catalogue reste à la direction ; la
  // comptabilité le LIT sans pouvoir l'écrire.
  boutiqueCatalogRead('boutique.catalog.read'),
  boutiqueCatalogWrite('boutique.catalog.write'),
  boutiqueSaleRead('boutique.sale.read'),
  boutiqueSaleWrite('boutique.sale.write'),

  /// Réception, et inventaire conforme (Boutique v2).
  boutiqueStockWrite('boutique.stock.write'),

  /// Inventaire avec écart, et comptage de départ : la direction.
  boutiqueStockAdjust('boutique.stock.adjust'),
  boutiqueSaleCancel('boutique.sale.cancel'),

  // ── Dépenses ──────────────────────────────────────────────────────────────
  // Le registre des frais de fonctionnement. Retirer n'est pas saisir : une
  // école peut confier la saisie sans confier le retrait — même frontière que
  // l'extourne face à l'encaissement.
  expenseRead('expense.read'),
  expenseWrite('expense.write'),
  expenseDelete('expense.delete'),
  // Le circuit de validation (v2) nomme trois gestes de plus, et la frontière
  // y est celle qu'on trace partout ailleurs ici : déposer n'est pas accorder,
  // et accorder n'est pas décaisser. Annuler une décision est le filet de la
  // direction — jamais un geste de guichet, sans quoi celui qu'on vient de
  // refuser déferait son propre refus.
  //
  // ⚠️ **Déclarées AVANT que le serveur ne les sème**, comme
  // `finance.rate.override`. C'est sans danger dans ce sens : un ensemble
  // effectif qui ne les porte pas masque les gestes, la demande reste en
  // attente, et rien ne part dans l'outbox pour y mourir en 403. Mais tant que
  // la livraison back C0→C3 ne les a pas semées, décider est inaccessible à
  // toute l'école — c'est pourquoi elles ne figurent pas non plus dans
  // `kGuardedWriteActions`.
  expenseDecide('expense.decide'),
  expensePay('expense.pay'),
  expenseReopen('expense.reopen'),
  // La déclaration (v3) : payer d'abord, faire viser ensuite. Une autorité à
  // part, donnée à la caissière et à la direction seulement — déclarer fait
  // sortir l'argent de la caisse sans accord préalable dans l'application.
  // Viser et signaler reprennent `expense.decide`.
  //
  // ⚠️ Déclarée avant que le back ne la sème, comme les trois précédentes :
  // sans elle, l'écran ne propose que « pour autorisation », et c'est ce qui
  // rend le front livrable avant le back (F35). Hors de `kGuardedWriteActions`
  // pour la même raison.
  expenseDeclare('expense.declare'),

  // ── Trésorerie ────────────────────────────────────────────────────────────
  // Les caisses en espèces (une par devise), leur clôture du soir et leur
  // configuration. Lire n'est pas clôturer, et clôturer n'est pas tenir les
  // caisses : la caissière (ACCOUNTANT) lit et clôture, le préfet
  // (ACADEMIC_ADMIN) lit, le promoteur (DIRECTOR) fait tout — y compris créer
  // une caisse, ajuster son montant et rouvrir la journée.
  //
  // ⚠️ **Déclarées avant que le serveur ne les sème** (lot back T1), comme le
  // circuit des dépenses : tant qu'elles manquent, le menu reste masqué et
  // aucun geste ne part. Elles ne figurent donc pas encore dans
  // `kGuardedWriteActions`.
  treasuryRead('treasury.read'),
  treasuryClose('treasury.close'),
  treasuryRegisterWrite('treasury.register.write'),

  // ── Communication ───────────────────────────────────────────────────────
  // Les communiqués aux parents (WhatsApp). Lire n'est pas envoyer : la
  // portée et la liste se consultent sans pouvoir prévenir une seule famille.
  // Les modèles sont une troisième autorité — les réécrire change ce que toute
  // l'école enverra ensuite. Semées sur la Direction et le Secrétariat par la
  // migration serveur V180, effectives à la reconnexion.
  communicationAnnouncementRead('communication.announcement.read'),
  communicationAnnouncementSend('communication.announcement.send'),
  communicationTemplateWrite('communication.template.write'),

  // ── Ressources humaines ────────────────────────────────────────────────────
  // Le fichier du personnel. Trois autorités, arrêtées avec le back le
  // 2026-09-29 : tenir les fiches (`staff`), voir et poser les contrats et leurs
  // montants (`pay`), voir et verser les pièces du dossier (`document`). La
  // scission est ce qui permet au secrétariat de tenir les dossiers sans voir
  // les salaires, et au Pointage de connaître le type de contrat d'un agent
  // sans en voir le montant.
  //
  // Le serveur n'annonce les flux `STAFF_CONTRACTS` et `STAFF_DOCUMENTS` qu'à
  // qui détient `hr.pay.read` et `hr.document.read` : sans elles, la tablette
  // ne reçoit ni montant ni pièce, et « masqué » se lit dans le plan de
  // synchro, pas dans un champ vide.
  //
  // ⚠️ **Déclarées AVANT que le serveur ne les sème** (lot back H0), comme
  // `expense.decide`. Aucun écran ne les consulte encore : le module RH n'a pas
  // de route, et aucune n'est donc dans `kGuardedWriteActions`.
  hrStaffRead('hr.staff.read'),
  hrStaffWrite('hr.staff.write'),
  hrPayRead('hr.pay.read'),
  hrPayWrite('hr.pay.write'),
  // La Paie (sous-module C) : `read` voit le livre, `write` prépare, soumet,
  // verse et accorde une avance ; `manage` valide, renvoie, rouvre et règle.
  // DIRECTOR et SUPER_ADMIN seuls. Déclaré avant que le serveur ne le sème
  // (lot back P0) : sans lui, les gestes de la direction restent masqués.
  hrPayManage('hr.pay.manage'),
  // Déclarer un paiement dont l'accord a été donné hors de l'application
  // (Paie v2, contrat §1.3) : ACCOUNTANT, DIRECTOR et SUPER_ADMIN. Déclaré
  // avant que le serveur ne le sème (lot back B1) : sans lui, déclarer reste
  // masqué.
  hrPayDeclare('hr.pay.declare'),
  hrDocumentRead('hr.document.read'),
  hrDocumentWrite('hr.document.write'),
  // Le Pointage du personnel (sous-module B), arrêté avec le back le
  // 2026-09-29 : `read` voit le registre, `write` pointe, justifie, efface,
  // valide et rouvre le jour ; `manage` règle l'heure de début et la
  // tolérance, et clôt le mois. DIRECTOR et SUPER_ADMIN les trois,
  // ACADEMIC_ADMIN read et write.
  hrAttendanceRead('hr.attendance.read'),
  hrAttendanceWrite('hr.attendance.write'),
  hrAttendanceManage('hr.attendance.manage'),
  // Rouvrir un mois clos (contrat « Paie au mois M », 2026-10-28) : plus haut
  // que la clôture, la direction seule.
  hrAttendanceReopen('hr.attendance.reopen'),

  // ── Classes ───────────────────────────────────────────────────────────────
  classroomRead('classroom.read'),
  classroomWrite('classroom.write'),
  // Répartir les élèves sans pouvoir créer de classe (Classes v2, décision 1) :
  // SECRETARY, ACADEMIC_ADMIN, DIRECTOR, SUPER_ADMIN.
  classroomAssign('classroom.assign'),
  classroomDelete('classroom.delete'),
  classroomStatsRead('classroom.stats.read'),

  // ── Présence ──────────────────────────────────────────────────────────────
  attendanceRead('attendance.read'),
  attendanceWrite('attendance.write'),
  attendanceDelete('attendance.delete'),
  attendanceAmend('attendance.amend'),
  attendanceStatsRead('attendance.stats.read'),

  // ── Discipline ────────────────────────────────────────────────────────────
  disciplineRead('discipline.read'),
  disciplineWrite('discipline.write'),
  disciplineDelete('discipline.delete'),

  // ── Académique ────────────────────────────────────────────────────────────
  // `academicsGradeSeal` est délibérément séparée de `academicsGradeWrite` :
  // sceller un bulletin n'est pas saisir les notes qui le composent.
  academicsCourseRead('academics.course.read'),
  academicsCourseWrite('academics.course.write'),
  academicsCourseDelete('academics.course.delete'),
  academicsGradeRead('academics.grade.read'),
  academicsGradeWrite('academics.grade.write'),
  academicsGradeSeal('academics.grade.seal'),
  // Marquer un bulletin scellé comme remis, ou annuler la remise le jour
  // même (direction, administration académique, secrétariat).
  academicsBulletinDeliver('academics.bulletin.deliver'),
  // Saisir les cotes finales d'une classe (Résultats ▸ Saisie des notes) : le
  // rôle dédié `GRADE_CLERK` et le directeur. Rien à voir avec
  // `academicsGradeWrite`, qui porte les notes d'une évaluation : l'enseignant
  // n'écrit pas ici.
  academicsGradeEnter('academics.grade.enter'),
  academicsResultRead('academics.result.read'),
  // Résultats ▸ Tableau de bord : les chiffres de toute l'école (direction,
  // administration académique).
  academicsStatsRead('academics.stats.read'),

  /// Relancer les enseignants à qui il manque des notes (Résultats v2).
  academicsTeacherRemind('academics.teacher.remind'),
  // Rouvrir une période close (motif obligatoire) : la direction seule.
  academicsPeriodReopen('academics.period.reopen'),
  academicsReferentialRead('academics.referential.read'),
  academicsReferentialWrite('academics.referential.write'),
  // Le programme de cours : seul le professeur affecté au cours écrit ; la
  // direction le lit sous `academicsCourseRead`.
  academicsProgrammeWrite('academics.programme.write'),

  // Fixer le programme de l'école (chapitres, ordre, leçons laissées de côté) :
  // la direction et le conseiller pédagogique, en ligne.
  academicsProgrammeManage('academics.programme.manage'),
  // Journal des enseignants : lire la semaine de tous, viser, remarquer,
  // relancer. La direction et le conseiller pédagogique, en ligne.
  academicsJournalReview('academics.journal.review'),
  // Évaluations d'une classe : lire celles de tous les cours ; `manage` crée,
  // modifie et annonce une épreuve à venir sur le cours d'un enseignant. La
  // direction et le conseiller pédagogique, en ligne.
  academicsEvaluationReview('academics.evaluation.review'),
  academicsEvaluationManage('academics.evaluation.manage'),
  // Publier aux parents le sujet, le corrigé ou les notes d'une évaluation
  // (WhatsApp) : l'enseignant pour son cours ; `academics.publication.manage`
  // pour la direction, sur tout cours de l'école (sans garde de propriété).
  academicsEvaluationPublish('academics.evaluation.publish'),
  academicsPublicationManage('academics.publication.manage'),

  // ── Éditique ──────────────────────────────────────────────────────────────
  // `editiqueCancel` est séparée de `editiqueWrite` : une pièce émise ne se
  // supprime pas, elle s'annule — et annuler n'est pas produire.
  editiqueRead('editique.read'),
  editiqueWrite('editique.write'),
  editiqueCancel('editique.cancel'),

  // ── École ─────────────────────────────────────────────────────────────────
  schoolRead('school.read'),
  schoolWrite('school.write'),

  /// Paramétrer son établissement : déclarer l'année, l'offre pédagogique et la
  /// grille tarifaire, puis activer l'école (`POST /provisioning/apply`).
  ///
  /// **À ne pas confondre avec [platformSchoolProvision]**, qui crée un
  /// établissement depuis la plateforme et n'appartient à aucune école. Celle-ci
  /// est scopée-école comme toutes les autres, semée par la migration serveur
  /// V93 sur `DIRECTOR` et `SUPER_ADMIN`, et c'est elle — jamais l'autre — que
  /// la garde du module Configuration confronte. Se tromper de jeton livrerait
  /// un module que personne ne peut ouvrir, sans erreur visible.
  ///
  /// Elle garde un geste qui écrit dans **quatre** modules en une transaction :
  /// se rabattre sur l'une des quatre autorités concernées l'ouvrirait à qui
  /// n'en détient qu'un quart.
  schoolProvisioningWrite('school.provisioning.write'),

  // ── Élèves ────────────────────────────────────────────────────────────────
  studentRead('student.read'),
  studentWrite('student.write'),

  /// Prendre, remplacer ou retirer la photo d'un élève.
  ///
  /// Séparée de [studentWrite] : la photo se gère hors du dossier, y compris
  /// sur un dossier verrouillé, et le serveur ne l'accorde qu'au secrétariat
  /// et à la direction. Le front montre ou cache les gestes sur elle, jamais
  /// sur le rôle.
  studentPhotoWrite('student.photo.write'),

  /// Pièces jointes du dossier d'un élève (refonte Inscriptions v1, R10) :
  /// les lire, et les verser ou retirer.
  studentDocumentRead('student.document.read'),
  studentDocumentWrite('student.document.write'),

  // ── Enseignants ───────────────────────────────────────────────────────────
  teacherRead('teacher.read'),
  teacherWrite('teacher.write'),

  // ── Emploi du temps ───────────────────────────────────────────────────────
  scheduleRead('schedule.read'),
  scheduleWrite('schedule.write'),

  // ── Calendrier scolaire ───────────────────────────────────────────────────
  /// Consulter les calendriers publiés ; un brouillon n'est servi qu'avec un
  /// droit d'écriture ci-dessous (K10).
  calendarRead('calendar.read'),

  /// Interrogations et examens de l'école (direction, conseiller pédagogique).
  calendarAssessmentWrite('calendar.assessment.write'),

  /// Vie de l'école : réunions, fêtes, remises de bulletins.
  calendarLifeWrite('calendar.life.write'),

  /// Congés propres à l'école.
  calendarHolidayWrite('calendar.holiday.write'),

  /// Créer, dupliquer et publier un calendrier (direction).
  calendarPublish('calendar.publish'),

  // ── Administration (aucun consommateur dans l'APK à ce jour) ──────────────
  // Comptes et définitions de rôle : ces écrans vivent côté serveur/back-office.
  // Elles sont déclarées ici pour que le catalogue client reste le miroir exact
  // du catalogue serveur — c'est ce miroir qui rend une dérive détectable.
  authUserRead('auth.user.read'),
  authUserWrite('auth.user.write'),
  authPermissionRead('auth.permission.read'),
  authPermissionWrite('auth.permission.write'),

  // ── Périmètre PLATEFORME — hors du modèle scopé-école ─────────────────────
  /// **Ne peut jamais apparaître dans un ensemble effectif.** Le provisionnement
  /// d'établissement n'appartient à aucune école : la permission n'est jamais
  /// semée, l'édition la refuse, et le résolveur l'ignore (ADR-014 §2.13). La
  /// déclarer ici n'ouvre donc rien — elle existe pour que le miroir du
  /// catalogue soit complet, et pour qu'un `PermissionGate` qui la référencerait
  /// un jour se lise immédiatement comme une impasse.
  platformSchoolProvision('platform.school.provision');

  const Perm(this.wire);

  /// Valeur telle qu'elle circule dans `LoginResponse.permissions` et telle
  /// qu'elle est stockée en base côté serveur. C'est cette chaîne — jamais le
  /// nom Dart — qu'on cherche dans l'ensemble effectif d'une session.
  final String wire;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/auth/permission_policy.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';

/// Fige la table `(nom, valeur sur le fil)` du catalogue client (ADR-014 §2.7).
///
/// Une valeur sur le fil ne se renomme pas : une fois une école seedée, la
/// chaîne est une donnée en base **et** une constante compilée dans l'APK. Ce
/// test est là pour qu'un glissement — une faute de frappe, un renommage
/// automatique de l'IDE — ne puisse pas passer en silence sur un contrôle
/// d'accès.
void main() {
  // Recopié depuis `PermissionType.Wire` du back-end. Toute divergence est
  // soit un ajout serveur à répercuter, soit une faute à corriger — jamais
  // quelque chose à « faire passer » en ajustant l'attendu sans vérifier.
  const expected = <Perm, String>{
    Perm.enrollmentRead: 'enrollment.read',
    Perm.enrollmentWrite: 'enrollment.write',
    Perm.enrollmentDelete: 'enrollment.delete',
    Perm.enrollmentStatsRead: 'enrollment.stats.read',
    Perm.enrollmentSuspend: 'enrollment.suspend',
    Perm.enrollmentLevelCorrect: 'enrollment.level.correct',
    Perm.financeChargeRead: 'finance.charge.read',
    Perm.financeChargeWrite: 'finance.charge.write',
    Perm.financeChargeDelete: 'finance.charge.delete',
    Perm.financePaymentRead: 'finance.payment.read',
    Perm.financePaymentWrite: 'finance.payment.write',
    Perm.financePaymentCancel: 'finance.payment.cancel',
    Perm.financeDeviceEnroll: 'finance.device.enroll',
    Perm.financeGridRead: 'finance.grid.read',
    Perm.financeGridWrite: 'finance.grid.write',
    Perm.financeStatsRead: 'finance.stats.read',
    Perm.financeRecoveryWrite: 'finance.recovery.write',
    Perm.financeRateOverride: 'finance.rate.override',
    Perm.boutiqueCatalogRead: 'boutique.catalog.read',
    Perm.boutiqueCatalogWrite: 'boutique.catalog.write',
    Perm.boutiqueSaleRead: 'boutique.sale.read',
    Perm.boutiqueSaleWrite: 'boutique.sale.write',
    Perm.boutiqueStockWrite: 'boutique.stock.write',
    Perm.boutiqueStockAdjust: 'boutique.stock.adjust',
    Perm.boutiqueSaleCancel: 'boutique.sale.cancel',
    Perm.communicationAnnouncementRead: 'communication.announcement.read',
    Perm.communicationAnnouncementSend: 'communication.announcement.send',
    Perm.communicationTemplateWrite: 'communication.template.write',
    Perm.expenseRead: 'expense.read',
    Perm.expenseWrite: 'expense.write',
    Perm.expenseDelete: 'expense.delete',
    Perm.expenseDecide: 'expense.decide',
    Perm.expensePay: 'expense.pay',
    Perm.expenseReopen: 'expense.reopen',
    Perm.expenseDeclare: 'expense.declare',
    Perm.treasuryRead: 'treasury.read',
    Perm.treasuryClose: 'treasury.close',
    Perm.treasuryRegisterWrite: 'treasury.register.write',
    Perm.hrStaffRead: 'hr.staff.read',
    Perm.hrStaffWrite: 'hr.staff.write',
    Perm.hrPayRead: 'hr.pay.read',
    Perm.hrPayWrite: 'hr.pay.write',
    Perm.hrPayManage: 'hr.pay.manage',
    Perm.hrPayDeclare: 'hr.pay.declare',
    Perm.hrDocumentRead: 'hr.document.read',
    Perm.hrDocumentWrite: 'hr.document.write',
    Perm.hrAttendanceRead: 'hr.attendance.read',
    Perm.hrAttendanceWrite: 'hr.attendance.write',
    Perm.hrAttendanceManage: 'hr.attendance.manage',
    Perm.hrAttendanceReopen: 'hr.attendance.reopen',
    Perm.classroomRead: 'classroom.read',
    Perm.classroomWrite: 'classroom.write',
    Perm.classroomAssign: 'classroom.assign',
    Perm.classroomDelete: 'classroom.delete',
    Perm.classroomStatsRead: 'classroom.stats.read',
    Perm.attendanceRead: 'attendance.read',
    Perm.attendanceWrite: 'attendance.write',
    Perm.attendanceDelete: 'attendance.delete',
    Perm.attendanceAmend: 'attendance.amend',
    Perm.attendanceStatsRead: 'attendance.stats.read',
    Perm.disciplineRead: 'discipline.read',
    Perm.disciplineWrite: 'discipline.write',
    Perm.disciplineDelete: 'discipline.delete',
    Perm.academicsCourseRead: 'academics.course.read',
    Perm.academicsCourseWrite: 'academics.course.write',
    Perm.academicsProgrammeWrite: 'academics.programme.write',
    Perm.academicsProgrammeManage: 'academics.programme.manage',
    Perm.academicsJournalReview: 'academics.journal.review',
    Perm.academicsEvaluationReview: 'academics.evaluation.review',
    Perm.academicsEvaluationManage: 'academics.evaluation.manage',
    Perm.academicsEvaluationPublish: 'academics.evaluation.publish',
    Perm.academicsPublicationManage: 'academics.publication.manage',
    Perm.academicsCourseDelete: 'academics.course.delete',
    Perm.academicsGradeRead: 'academics.grade.read',
    Perm.academicsGradeWrite: 'academics.grade.write',
    Perm.academicsGradeSeal: 'academics.grade.seal',
    Perm.academicsBulletinDeliver: 'academics.bulletin.deliver',
    Perm.academicsGradeEnter: 'academics.grade.enter',
    Perm.academicsResultRead: 'academics.result.read',
    Perm.academicsStatsRead: 'academics.stats.read',
    Perm.academicsTeacherRemind: 'academics.teacher.remind',
    Perm.academicsPeriodReopen: 'academics.period.reopen',
    Perm.academicsReferentialRead: 'academics.referential.read',
    Perm.academicsReferentialWrite: 'academics.referential.write',
    Perm.editiqueRead: 'editique.read',
    Perm.editiqueWrite: 'editique.write',
    Perm.editiqueCancel: 'editique.cancel',
    Perm.schoolRead: 'school.read',
    Perm.schoolWrite: 'school.write',
    Perm.schoolProvisioningWrite: 'school.provisioning.write',
    Perm.studentRead: 'student.read',
    Perm.studentWrite: 'student.write',
    Perm.studentPhotoWrite: 'student.photo.write',
    Perm.studentDocumentRead: 'student.document.read',
    Perm.studentDocumentWrite: 'student.document.write',
    Perm.teacherRead: 'teacher.read',
    Perm.teacherWrite: 'teacher.write',
    Perm.scheduleRead: 'schedule.read',
    Perm.scheduleWrite: 'schedule.write',
    Perm.calendarRead: 'calendar.read',
    Perm.calendarAssessmentWrite: 'calendar.assessment.write',
    Perm.calendarLifeWrite: 'calendar.life.write',
    Perm.calendarHolidayWrite: 'calendar.holiday.write',
    Perm.calendarPublish: 'calendar.publish',
    Perm.authUserRead: 'auth.user.read',
    Perm.authUserWrite: 'auth.user.write',
    Perm.authPermissionRead: 'auth.permission.read',
    Perm.authPermissionWrite: 'auth.permission.write',
    Perm.platformSchoolProvision: 'platform.school.provision',
  };

  test(
    'le catalogue compte 109 permissions (v1.8 du catalogue serveur + RH + programme + publication + désactivation + réouverture + trésorerie)',
    () {
      // 48 → 49 : `attendance.amend` sépare corriger un appel d'un jour révolu de
      // le prendre. Un ajout, pas un renommage — aucune ligne de
      // `school_role_permission` ne référence la valeur neuve, donc rien à
      // migrer ; mais le serveur doit la connaître avant que cette release ne
      // pose la garde, sinon elle ferme une porte que personne ne peut ouvrir.
      //
      // 49 → 50 : `school.provisioning.write`, semée par la migration serveur V93
      // sur `DIRECTOR` et `SUPER_ADMIN`. Ajout également, et le serveur la connaît
      // déjà — c'est le client qui rattrapait son retard.
      //
      // 50 → 54 : les quatre droits de la caisse boutique (ADR-020), semés sur
      // tout le parc par la migration serveur V97. La scission `catalog` / `sale`
      // n'est pas une symétrie de façade : la comptabilité tient la caisse et LIT
      // le catalogue, mais ne l'écrit pas — sinon l'interdiction du prix libre à
      // la caisse ne garderait plus rien.
      //
      // 54 → 57 : les trois droits du registre des dépenses, semés sur la
      // Direction, le Super admin et la Comptabilité par la migration serveur
      // V133. Retirer (`expense.delete`) est nommé à part de saisir : une école
      // peut confier l'un sans l'autre.
      //
      // 57 → 58 : `finance.rate.override`, qui garde la correction d'un taux au
      // guichet. ⚠️ **Le client la déclare AVANT que le serveur ne la sème** —
      // l'inverse des ajouts précédents. C'est sans danger dans ce sens : un
      // ensemble effectif qui ne la porte pas masque le déclencheur, et le taux de
      // l'école s'applique. Mais tant que le template serveur ne l'accorde à
      // personne, la correction de taux est **inaccessible à toute l'école** — et
      // c'est pour cela que l'exigence n'est pas encore inscrite dans
      // `kGuardedWriteActions` : elle y ferait rougir, à raison, le test « aucune
      // exigence n'est hors de portée de tous ».
      //
      // 58 → 61 : les trois gestes du circuit de validation des dépenses
      // (`expense.decide`, `expense.pay`, `expense.reopen`). ⚠️ **Mêmes réserves
      // que `finance.rate.override` ci-dessus, et pour la même raison** : le
      // client les déclare avant que le serveur ne les sème (livraison back
      // C0→C3). D'ici là aucun rôle ne les détient, décider reste inaccessible à
      // toute l'école, et c'est pourquoi les trois `ModuleAccess` correspondants
      // sont hors de `kGuardedWriteActions`.
      //
      // 61 → 62 : `finance.payment.cancel`, qui garde l'annulation et la
      // correction d'un versement. Le serveur la connaît DÉJÀ (elle garde sa
      // route d'annulation en ligne) et la sème : les comptes de caisse de La
      // Fontaine la détiennent. C'est le client qui rattrape son retard.
      //
      // 62 → 68 : les six droits du fichier du personnel (`hr.staff.*`,
      // `hr.pay.*`, `hr.document.*`), arrêtés avec le back le 2026-09-29.
      // ⚠️ **Déclarés avant que le serveur ne les sème** (lot back H0), comme les
      // gestes du circuit des dépenses : aucun écran ne les consulte encore.
      //
      // 68 → 71 : les trois droits du Pointage (`hr.attendance.read`, `.write`,
      // `.manage`), arrêtés avec le back le 2026-09-29.
      //
      // 71 → 72 : `hr.pay.manage`, qui garde valider, renvoyer et rouvrir la
      // paie, et ses réglages (DIRECTOR, SUPER_ADMIN). ⚠️ Déclaré avant que le
      // serveur ne le sème (lot back P0).
      //
      // 73 → 74 : `academics.programme.write`, écrire le programme de cours.
      // 74 → 76 : `academics.evaluation.publish` (son cours) et
      // `academics.publication.manage` (toute l'école), publier aux parents.
      // 72 → 73 : `student.photo.write`, prendre ou retirer la photo d'un élève
      // (SECRETARY, DIRECTOR, SUPER_ADMIN — migration back V161).
      // 76 → 77 : `enrollment.suspend`, désactiver ou réactiver un élève
      // (SECRETARY, DIRECTOR — migration back V170).
      // 77 → 80 : les trois droits des communiqués aux parents
      // (`communication.announcement.read`, `.send`,
      // `communication.template.write`), semés sur SECRETARY et DIRECTOR par
      // la migration back V180.
      // 80 → 81 : `hr.attendance.reopen`, rouvrir un mois clos du Pointage
      // (DIRECTOR, SUPER_ADMIN — migration back V199, contrat « Paie au
      // mois M » du 2026-10-28).
      // 81 → 82 : `academics.grade.enter`, saisir les cotes d'une classe
      // (`GRADE_CLERK`, DIRECTOR — contrat « Saisie des notes » du 2026-11-01).
      // ⚠️ Déclarée avant que le serveur ne la sème (lot back 2).
      // 82 → 83 : `enrollment.level.correct`, corriger le niveau d'un élève
      // (DIRECTOR, SECRETARY — étude « Changer un élève de niveau », D2).
      // ⚠️ Déclarée avant que le serveur ne la sème (lot back B).
      // 83 → 86 : `treasury.read`, `treasury.close`,
      // `treasury.register.write` — la trésorerie (contrat PR back #222).
      // ⚠️ Déclarées avant que le serveur ne les sème (lot back T1).
      // 86 → 91 : `calendar.read`, `calendar.assessment.write`,
      // `calendar.life.write`, `calendar.holiday.write`,
      // `calendar.publish` — le calendrier scolaire (doc unifié K10).
      // ⚠️ Déclarées avant que le serveur ne les sème (lot back CAL-2).
      // 91 → 92 : `expense.declare`, déclarer une dépense déjà payée
      // (ACCOUNTANT, DIRECTOR, SUPER_ADMIN — contrat déclaration et visa).
      // ⚠️ Déclarée avant que le serveur ne la sème (F35).
      // 92 → 94 : `student.document.read`, `student.document.write` — les
      // pièces jointes du dossier de l'élève (refonte Inscriptions v1, R10,
      // secrétariat et direction).
      // 94 → 95 : `finance.device.enroll`, enregistrer une tablette de
      // caisse (carnet de reçus, direction — contrat S1, back V242).
      // 95 → 97 : `academics.stats.read` (le tableau de bord Résultats,
      // direction et ACADEMIC_ADMIN) et `academics.period.reopen` (rouvrir
      // une période close, direction seule — D1) ; contrat
      // RESULTATS_TABLEAU_CONTRAT_BACK §1.1.
      // ⚠️ Déclarées avant que le serveur ne les sème (lot back RTB).
      // 97 → 98 : `finance.recovery.write`, marquer « à renvoyer » et
      // promettre (Recouvrement v3, § 2 — ACCOUNTANT, DIRECTOR, back V251).
      // 98 → 99 : `academics.bulletin.deliver`, marquer un bulletin comme
      // remis (Bulletins v1, contrat §1.2 — DIRECTOR, ACADEMIC_ADMIN,
      // SECRETARY, back V256). ⚠️ Déclarée avant que le serveur ne la sème.
      // 99 → 100 : `academics.teacher.remind`, relancer les enseignants à qui il
      // manque des notes (Résultats v2, lot 2 ; direction et préfet des études).
      // 100 → 103 : `boutique.stock.write` (réception et inventaire conforme,
      // comptabilité et direction), `boutique.stock.adjust` et
      // `boutique.sale.cancel` (direction) — Boutique v2, contrat §5.
      // ⚠️ Déclarées avant que le serveur ne les sème.
      // 104 → 105 : `hr.pay.declare`, déclarer un paiement (Paie v2).
      // 103 → 104 : `classroom.assign`, répartir et transférer les élèves
      // (Classes v2 ; secrétariat, préfet des études, direction).
      // 105 → 106 : `academics.programme.manage`, fixer le programme de
      // l'école (direction, conseiller pédagogique ; Cours v2, vague 2).
      expect(Perm.values, hasLength(109));
    },
  );

  // La confusion coûteuse : deux permissions au nom voisin, dont une seule
  // ouvre quoi que ce soit. Si un jour l'une prenait la valeur de l'autre, la
  // garde du module Configuration se brancherait sur une impasse et le module
  // resterait fermé à tout le monde, sans le dire.
  test('provisionner SON école n\'est pas provisionner UNE école', () {
    expect(
      Perm.schoolProvisioningWrite.wire,
      isNot(Perm.platformSchoolProvision.wire),
    );
    expect(Perm.schoolProvisioningWrite.wire, 'school.provisioning.write');
    expect(Perm.platformSchoolProvision.wire, 'platform.school.provision');
  });

  // Contrepartie du test « périmètre plateforme inatteignable » ci-dessous :
  // celle-ci, elle, DOIT arriver dans un ensemble effectif — c'est tout son
  // objet. Le test tomberait si on la classait par erreur hors du modèle scopé.
  test('provisionner son école est atteignable', () {
    expect(
      canAccess(
        requires: const [Perm.schoolProvisioningWrite],
        permissions: const ['school.provisioning.write'],
      ),
      isTrue,
    );
  });

  // `platform.school.provision` n'appartient à aucune école : jamais semée,
  // refusée à l'édition, ignorée par le résolveur (ADR-014 §2.13). Elle ne peut
  // donc JAMAIS arriver dans un ensemble effectif — la garder déclarée sert le
  // miroir du catalogue, pas l'autorisation.
  test('le périmètre plateforme est déclaré mais inatteignable', () {
    expect(
      canAccess(
        requires: const [Perm.platformSchoolProvision],
        permissions: Perm.values
            .where((p) => p != Perm.platformSchoolProvision)
            .map((p) => p.wire)
            .toList(),
      ),
      isFalse,
    );
  });

  test('chaque permission porte exactement sa valeur sur le fil', () {
    for (final perm in Perm.values) {
      expect(
        perm.wire,
        expected[perm],
        reason:
            'Valeur sur le fil de ${perm.name} — un renommage impose une '
            'migration de données ET une release client.',
      );
    }
  });

  test('aucune permission oubliée dans la table figée', () {
    expect(expected.keys, containsAll(Perm.values));
  });

  test('aucune valeur sur le fil en double', () {
    final wires = Perm.values.map((p) => p.wire).toList();
    expect(wires.toSet(), hasLength(wires.length));
  });

  test('convention de nommage : domaine.action en minuscules pointillées', () {
    for (final perm in Perm.values) {
      expect(
        perm.wire,
        matches(RegExp(r'^[a-z]+(\.[a-z]+)+$')),
        reason: '${perm.name} sort de la convention DOMAINE_ACTION',
      );
    }
  });
}

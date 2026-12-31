part of 'tenant_migrations.dart';

/// v68 — la Paie v2 (doc tablette « Paie v2 — adaptation tablette »,
/// 2026-10-24).
///
/// Un seul palier pour toute la livraison, comme à la v66 : chaque lot y
/// ajoute ses colonnes et ses tables, toutes gardées. Additif — une école qui
/// ne règle rien est payée comme en v1.
///
/// - `ref_payroll_settings` : diviseur de jours (26) et retenue d'absence
///   (coupée). Le forfait IPR et la CNSS voyagent dans `by_currency`.
/// - `staff_members.grade` : le grade de l'agent, lu par l'état de paie. Pas
///   de re-pull : le champ naît vide au serveur, il ne descend qu'une fois
///   saisi, donc avec une ligne modifiée.
/// - `payroll_variables` : jours prestés (NJP), prise en charge (PC/E),
///   montant fixe versé et son motif.
/// - `payroll_payout_policies` : le taux de versement du mois.
/// - `payroll_arrears_priorities` : le drapeau « priorité » des arriérés.
/// - `expenses.staff_advance` : le bloc R.H. d'une avance au personnel
///   déposée comme dépense (B5). Pas de re-pull : le type naît avec Q4.
/// - `salary_advances.expense_id` : la demande dont l'avance est née — une
///   demande rouverte puis repayée en porte plusieurs, d'identifiants
///   différents. Pas de re-pull : aucune avance n'en naît avant Q4.
/// v69 — le barème élargi du back (Q8) : charges patronales, plafonds
/// d'avance, PC/E activable, intitulés de signature du bulletin. Un palier à
/// lui, et non la v68 élargie : une tablette d'essai déjà passée en v68 ne
/// les recevrait jamais.
///
/// Toutes nullables : `NULL` = pas encore servi par le serveur, et donc ni
/// montré ni remonté. Pas de re-pull : le socle redescend à chaque ouverture.
Future<void> _payrollWideSettings(DatabaseExecutor db) =>
    _addColumns(db, 'ref_payroll_settings', const {
      'cnss_employer_permille': 'INTEGER',
      'inpp_permille': 'INTEGER',
      'onem_permille': 'INTEGER',
      'advance_max_percent': 'INTEGER',
      'loan_max_months': 'INTEGER',
      'childcare_enabled': 'INTEGER',
      'signature_beneficiary_label': 'TEXT',
      'signature_director_label': 'TEXT',
      'signature_cashier_label': 'TEXT',
    });

Future<void> _payrollV2(DatabaseExecutor db) async {
  await _addColumns(db, 'ref_payroll_settings', const {
    'work_days_divisor': 'INTEGER NOT NULL DEFAULT 26',
    'absence_deduction_enabled': 'INTEGER NOT NULL DEFAULT 0',
  });
  await _addColumns(db, 'staff_members', const {'grade': 'TEXT'});
  await _addColumns(db, 'payroll_variables', const {
    'worked_days': 'INTEGER',
    'childcare_in_cents': 'INTEGER',
    'fixed_payout_in_cents': 'INTEGER',
    'fixed_payout_reason': 'TEXT',
  });
  await _addColumns(db, 'expenses', const {'staff_advance': 'TEXT'});
  await _addColumns(db, 'salary_advances', const {'expense_id': 'TEXT'});
  await _createTables(db, const [
    payrollPayoutPoliciesTable,
    payrollArrearsPrioritiesTable,
  ]);
}

/// v220 — les paiements de la Paie v2 (contrat `PAIE_V2_CONTRAT_BACK`) :
/// paiements, lignes, éléments, gestes, preuves, arriérés créés à la main et
/// leurs versements ; le paiement d'un versement de salaire ; le bloc
/// `payments` des réglages.
///
/// Rien n'est repris : un versement d'avant n'a pas de paiement, et la file
/// d'envoi reste telle quelle. Les versements oublient leur curseur — une
/// version antérieure a pu recevoir des `paymentId` sans les lire — et le
/// socle le sien, pour que les réglages arrivent.
Future<void> _payrollPayments(DatabaseExecutor db) async {
  await _createTables(db, payrollPaymentTables);
  await _addColumns(db, 'payroll_disbursements', const {
    'payment_id': 'TEXT',
    'after_closing': 'INTEGER NOT NULL DEFAULT 0',
    'push_entry_id': 'TEXT',
  });
  await _addColumns(db, 'ref_payroll_settings', const {
    'payments': 'TEXT',
    'settings_version': 'INTEGER',
  });
  Future<bool> exists(String table) async =>
      (await db.rawQuery('PRAGMA table_info($table)')).isNotEmpty;
  if (await exists('payroll_disbursements')) {
    await db.execute(_ifNotExists(kPayrollDisbursementsPaymentIndexSql));
  }
  if (await exists('sync_meta')) {
    await db.execute(
      "DELETE FROM sync_meta WHERE resource = 'payroll_disbursements' "
      "OR resource LIKE 'payroll\\_disbursements@%' ESCAPE '\\' "
      "OR resource LIKE 'enrollment\\_referential%' ESCAPE '\\'",
    );
  }
}

import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_declaration_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_write_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/payment_in_force_sql.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_pending_probe.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// [CashPendingProbe] sur la base de la tablette.
///
/// L'outbox partagée ne porte ni devise ni date : on compte donc **sur les
/// tables métier**, par la devise reçue (lignes de perçu pour les versements
/// et les ventes, colonne unique pour les dépenses et la paie).
///
/// **Aucune borne de date.** La sonde ne sert qu'aujourd'hui, et tout fait
/// d'argent encore sur la tablette pèse sur le reste d'aujourd'hui, quel que
/// soit son jour : un encaissement de la veille non clôturée manque à
/// l'ouverture, une vente du dimanche compte pour le lundi, le remplaçant
/// d'une correction garde l'instant de son origine. Le serveur range chacun
/// sur sa journée ; la tablette, elle, n'a qu'à savoir que **quelque chose**
/// n'est pas parti.
///
/// « En attente » veut dire : partira encore. Chaque famille se joint donc à
/// son entrée d'outbox `PENDING`, par l'identifiant d'**entrée** que son
/// écrivain lui donne : un élément refusé par le serveur (« à régulariser »)
/// ou une entrée empoisonnée ne partira plus sans un geste, et ne bloque pas
/// la clôture.
class CashPendingProbeSql implements CashPendingProbe {
  final Database _db;

  const CashPendingProbeSql(this._db);

  static final String _pendingOutbox = OutboxStatus.pending.dbValue;
  static final String _synced = SyncState.synced.dbValue;
  static final String _pendingSync = SyncState.pendingSync.dbValue;

  @override
  Future<int> pendingFor(TreasuryCurrency currency) async {
    final code = currency.code;
    var total = 0;
    for (final query in [
      _payments,
      _corrections,
      _shopSales,
      _cashExpenses,
      _cashDeclarations,
      _cashDeclarationCancellations,
      _cashPayroll,
      _cashPayrollCancellations,
      _cashManualArrears,
      _cashManualArrearCancellations,
      _cashPayrollDeclarationCancellations,
      _cashAdvances,
      _cashAdvanceCancellations,
    ]) {
      final rows = await _db.rawQuery(query, [code]);
      total += (rows.first['c'] as int?) ?? 0;
    }
    return total;
  }

  /// L'entrée `PENDING` dont l'identifiant vaut [idExpr] (une expression SQL).
  static String _entryPending(String idExpr) =>
      'EXISTS (SELECT 1 FROM ${OutboxDao.table} o '
      "WHERE o.id = $idExpr AND o.status = '$_pendingOutbox')";

  /// L'entrée `PENDING` d'un agrégat dont l'identifiant d'agrégat est l'id de
  /// la ligne (versements, corrections, ventes).
  static String _outboxPending(String type, String idExpr) =>
      'EXISTS (SELECT 1 FROM ${OutboxDao.table} o '
      "WHERE o.aggregate_type = '$type' AND o.aggregate_id = $idExpr "
      "AND o.status = '$_pendingOutbox')";

  /// Un versement **en espèces** : le mobile money, la carte, n'entrent
  /// jamais en caisse (contrat Finances v2 §2.5 ; `FeeCashLedger` du serveur).
  static String _cash(String alias) =>
      "COALESCE($alias.method, 'CASH') = 'CASH'";

  /// Le versement [alias] touche la caisse de la devise `?1` : une ligne de
  /// perçu dans cette devise, ou la monnaie rendue dans cette devise (guichet
  /// v2, §2.2 B — une SORTIE de la caisse francs, sous le même versement).
  static String _touches(String alias) =>
      '(EXISTS (SELECT 1 FROM payment_tenders t WHERE t.payment_id = $alias.id '
      'AND t.currency = ?1 AND t.amount_in_cents > 0) '
      """OR $alias.change_given LIKE '%"currency":"' || ?1 || '"%')""";

  /// (a) Versements de frais en espèces encore à envoyer, perçus ou rendus
  /// dans la devise.
  static String get _payments =>
      '''
      SELECT COUNT(*) AS c
      FROM payments p
      WHERE p.sync_status <> '$_synced'
        AND ${PaymentInForceSql.inForce('p')}
        AND ${_cash('p')}
        AND ${_touches('p')}
        AND ${_outboxPending('PAYMENT', 'p.id')}
      ''';

  /// (b) Corrections et annulations encore à envoyer, sur un versement en
  /// espèces (ou son remplaçant) perçu ou rendu dans la devise. Celle d'un
  /// mobile money n'a aucun effet de caisse (U10).
  static String get _corrections =>
      '''
      SELECT COUNT(DISTINCT pc.id) AS c
      FROM payment_corrections pc
      JOIN payments p
        ON p.id = pc.payment_id OR p.id = pc.replacement_payment_id
      WHERE pc.status = 'PENDING'
        AND ${_cash('p')}
        AND ${_touches('p')}
        AND ${_outboxPending('PAYMENT_CORRECTION', 'pc.id')}
      ''';

  /// (c) Ventes boutique encore à envoyer, perçues dans la devise, ou dont la
  /// monnaie est sortie de la caisse en francs.
  static String get _shopSales =>
      '''
      SELECT COUNT(*) AS c
      FROM boutique_sales s
      WHERE s.sync_status = '$_pendingSync'
        AND (
          EXISTS (SELECT 1 FROM boutique_sale_tenders t
            WHERE t.sale_id = s.id AND t.currency = ?1
              AND t.amount_in_cents > 0)
          OR (?1 = '${CurrencyCode.cdf}' AND s.change_given_in_cents > 0)
        )
        AND ${_outboxPending('BOUTIQUE_SALE', 's.id')}
      ''';

  /// (d) Paiements de dépenses en espèces encore à envoyer. Un geste a son
  /// entrée à lui (`EXPENSE_GESTURE:{message}`) : un message resté
  /// `PENDING_SYNC` sur une entrée morte (corps illisible, empoisonnement) ne
  /// bloque pas la caisse pour toujours.
  static String get _cashExpenses =>
      '''
      SELECT COUNT(*) AS c
      FROM expense_messages m
      JOIN expenses e ON e.id = m.expense_id
      WHERE m.act = 'PAYMENT' AND m.sync_status = '$_pendingSync'
        AND e.funding_source = 'CASH'
        AND e.currency = ?
        AND ${_entryPending("'${ExpenseWriteDao.gestureAggregateType}:' || m.id")}
      ''';

  /// (d') Déclarations de dépenses en espèces encore à envoyer (v3, F46) :
  /// l'argent est sorti à la saisie, le serveur ne l'a pas encore vu. Une
  /// déclaration refusée (« à régulariser ») n'a plus d'entrée `PENDING` et
  /// ne bloque donc pas la clôture.
  static String get _cashDeclarations =>
      '''
      SELECT COUNT(*) AS c
      FROM expenses e
      WHERE e.mode = 'DECLARATION' AND e.funding_source = 'CASH'
        AND e.currency = ?
        AND ${_entryPending("'${ExpenseDeclarationDao.aggregateType}:' || e.id")}
      ''';

  /// (d'') Annulations de déclarations en espèces encore à envoyer : l'argent
  /// revient au tiroir. Un geste a son entrée à lui (`EXPENSE_GESTURE:{message}`).
  static String get _cashDeclarationCancellations =>
      '''
      SELECT COUNT(*) AS c
      FROM expense_messages m
      JOIN expenses e ON e.id = m.expense_id
      WHERE m.act = 'REOPENING' AND m.sync_status = '$_pendingSync'
        AND e.mode = 'DECLARATION' AND e.funding_source = 'CASH'
        AND e.currency = ?
        AND ${_entryPending("'${ExpenseWriteDao.gestureAggregateType}:' || m.id")}
      ''';

  /// (e) Versements de salaire en espèces encore à envoyer. Leur agrégat est
  /// la ligne de paie (`payroll-line:…`), pas le versement : on joint par
  /// l'identifiant d'entrée — la sienne, ou celle du paiement ou de la
  /// déclaration qui le porte avec d'autres (Paie v2).
  static String get _cashPayroll =>
      '''
      SELECT COUNT(*) AS c
      FROM payroll_disbursements d
      WHERE d.mode = 'CASH' AND d.currency = ?
        AND ${_entryPending("COALESCE(d.push_entry_id, '${PayrollOutbox.disbursement}:' || d.id)")}
      ''';

  /// (f) Annulations de versements de salaire en espèces : l'argent revient
  /// au tiroir.
  static String get _cashPayrollCancellations =>
      '''
      SELECT COUNT(*) AS c
      FROM payroll_disbursements d
      WHERE d.mode = 'CASH' AND d.currency = ?
        AND d.cancellation_id IS NOT NULL
        AND ${_entryPending("'${PayrollOutbox.disbursementCancellation}:' || d.cancellation_id")}
      ''';

  /// (f') Versements en espèces d'arriérés créés à la main encore à envoyer,
  /// et leurs annulations : une table à part, la même caisse.
  static String get _cashManualArrears =>
      '''
      SELECT COUNT(*) AS c
      FROM payroll_manual_arrear_disbursements d
      WHERE d.mode = 'CASH' AND d.currency = ?
        AND ${_entryPending('d.push_entry_id')}
      ''';

  static String get _cashManualArrearCancellations =>
      '''
      SELECT COUNT(*) AS c
      FROM payroll_manual_arrear_disbursements d
      WHERE d.mode = 'CASH' AND d.currency = ?
        AND d.cancellation_id IS NOT NULL
        AND ${_entryPending("'${PayrollOutbox.manualDisbursementCancellation}:' || d.cancellation_id")}
      ''';

  /// (f'') Annulations de déclarations de paie encore à envoyer : le serveur
  /// annulera tous leurs versements, l'argent revient au tiroir.
  static String get _cashPayrollDeclarationCancellations =>
      '''
      SELECT COUNT(*) AS c
      FROM payroll_payment_gestures g
      JOIN payroll_payments p ON p.id = g.owner_id
      WHERE g.kind = 'CANCEL_DECLARATION' AND g.owner_kind = 'PAYMENT'
        AND p.currency = ?1
        AND ${_entryPending("'${PayrollOutbox.paymentGesture}:' || g.id")}
        AND (
          EXISTS (SELECT 1 FROM payroll_disbursements d
            WHERE d.payment_id = p.id AND d.mode = 'CASH'
              AND d.cancelled_at IS NULL)
          OR EXISTS (SELECT 1 FROM payroll_manual_arrear_disbursements d
            WHERE d.payment_id = p.id AND d.mode = 'CASH'
              AND d.cancelled_at IS NULL)
        )
      ''';

  /// (g) Avances sur salaire en espèces : le serveur en fait une dépense,
  /// donc une sortie de caisse.
  static String get _cashAdvances =>
      '''
      SELECT COUNT(*) AS c
      FROM salary_advances a
      WHERE a.mode = 'CASH' AND a.currency = ?
        AND ${_entryPending("'${PayrollOutbox.advance}:' || a.id")}
      ''';

  /// (h) Annulations d'avances en espèces.
  static String get _cashAdvanceCancellations =>
      '''
      SELECT COUNT(*) AS c
      FROM salary_advances a
      WHERE a.mode = 'CASH' AND a.currency = ?
        AND a.cancellation_id IS NOT NULL
        AND ${_entryPending("'${PayrollOutbox.advanceCancellation}:' || a.cancellation_id")}
      ''';
}

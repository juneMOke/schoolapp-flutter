import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/payment_in_force_sql.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Une part d'un versement : la créance, le montant, sa devise.
typedef PaidLine = ({String chargeId, int cents, String currency});

/// Une ligne de perçu : reçue dans [currency], pour un frais en [pivot].
typedef ReceivedLine = ({int cents, String currency, String pivot, num rate});

/// Ce qu'un versement en vigueur a mis sur une créance.
typedef ChargeShare = ({
  String chargeId,
  String paymentId,
  int cents,
  DateTime paidAt,
});

/// Une créance du compte, telle que la tablette la connaît.
typedef AccountChargeRow = ({
  String id,
  String? feeTariffId,
  String? feeItemId,
  String? feeItemName,
  String feeCode,
  String label,
  String currency,
  int expectedCents,
  int paidCents,
  String? dueAt,
  int? rank,
  int sortOrder,
});

/// Le compte d'un élève, lu sur la tablette : ses créances de l'année avec
/// le payé en cours, son tuteur, les lignes et les numéros de ses reçus.
class CashierAccountDao {
  final Database _db;

  const CashierAccountDao(this._db);

  Future<List<AccountChargeRow>> chargesOf(
    String studentId,
    String yearId,
  ) async {
    final rows = await _db.rawQuery(
      '''
      SELECT sc.id, sc.fee_tariff_id, sc.fee_item_id, fi.name AS fee_item_name,
             COALESCE(fi.sort_order, 0) AS sort_order,
             sc.fee_code, sc.label, sc.currency, sc.due_at,
             sc.installment_rank,
             sc.expected_amount_in_cents AS expected,
             sc.amount_paid_in_cents
               + ${PaymentInForceSql.pendingPaidForCharge('sc')} AS paid
        FROM student_charges sc
        LEFT JOIN ref_fee_items fi ON fi.id = sc.fee_item_id
       WHERE sc.student_id = ?
         AND (sc.academic_year_id = ? OR sc.academic_year_id IS NULL)
         AND sc.status <> 'CANCELLED'
       ORDER BY sort_order, sc.fee_code, (sc.due_at IS NULL), sc.due_at,
                sc.installment_rank, sc.id
      ''',
      [studentId, yearId],
    );
    return [
      for (final r in rows)
        (
          id: r['id'] as String,
          feeTariffId: r['fee_tariff_id'] as String?,
          feeItemId: r['fee_item_id'] as String?,
          feeItemName: r['fee_item_name'] as String?,
          feeCode: r['fee_code'] as String,
          label: r['label'] as String,
          currency: r['currency'] as String,
          expectedCents: (r['expected'] as int?) ?? 0,
          paidCents: (r['paid'] as int?) ?? 0,
          dueAt: r['due_at'] as String?,
          rank: r['installment_rank'] as int?,
          sortOrder: (r['sort_order'] as int?) ?? 0,
        ),
    ];
  }

  /// L'élève inscrit sur l'année ; `null` s'il ne l'est pas (inscription
  /// annulée, brouillon, autre année).
  Future<AccountStudent?> studentOf(String studentId, String yearId) async {
    final rows = await _db.rawQuery(
      '''
      SELECT s.id, s.last_name, s.surname, s.first_name,
             COALESCE(NULLIF(e.annual_matriculation_number, ''),
                      NULLIF(s.matriculation_number, '')) AS matricule,
             sl.name AS level_name, slg.code AS cycle_code
        FROM enrollments e
        JOIN students s ON s.id = e.student_id
        LEFT JOIN ref_school_levels sl ON sl.id = e.school_level_id
        LEFT JOIN ref_school_level_groups slg
          ON slg.id = e.school_level_group_id
       WHERE e.student_id = ? AND e.academic_year_id = ?
         AND e.status NOT IN ('CANCELLED', 'PRE_REGISTERED')
         AND e.sync_status <> 'DRAFT'
       LIMIT 1
      ''',
      [studentId, yearId],
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    return AccountStudent(
      studentId: r['id'] as String,
      lastName: (r['last_name'] as String?) ?? '',
      surname: (r['surname'] as String?) ?? '',
      firstName: (r['first_name'] as String?) ?? '',
      matricule: r['matricule'] as String?,
      levelName: r['level_name'] as String?,
      cycleCode: r['cycle_code'] as String?,
    );
  }

  /// Le tuteur principal : nom composé à part, téléphone.
  Future<
    ({String? lastName, String? surname, String? firstName, String? phone})?
  >
  guardianOf(String studentId) async {
    final rows = await _db.rawQuery(
      '''
      SELECT p.last_name, p.surname, p.first_name, p.phone_number
        FROM student_parent sp JOIN parents p ON p.id = sp.parent_id
       WHERE sp.student_id = ?
       ORDER BY sp.primary_guardian DESC, p.last_name, p.first_name
       LIMIT 1
      ''',
      [studentId],
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    return (
      lastName: r['last_name'] as String?,
      surname: r['surname'] as String?,
      firstName: r['first_name'] as String?,
      phone: r['phone_number'] as String?,
    );
  }

  /// Les créances réglées par chaque versement, sans les transferts d'une
  /// correction de niveau ni les reports d'une révision du barème : ce n'est
  /// pas de l'argent reçu au guichet.
  Future<Map<String, List<PaidLine>>> chargesPaidBy(
    List<String> paymentIds,
  ) async {
    if (paymentIds.isEmpty) return const {};
    final rows = await _db.rawQuery(
      'SELECT payment_id, student_charge_id, amount_in_cents, currency '
      'FROM payment_allocations '
      'WHERE payment_id IN (${List.filled(paymentIds.length, '?').join(',')}) '
      'AND level_correction_id IS NULL AND revision_id IS NULL '
      'AND refund_due_id IS NULL '
      'AND student_charge_id IS NOT NULL '
      'ORDER BY rowid',
      paymentIds,
    );
    final out = <String, List<PaidLine>>{};
    for (final r in rows) {
      (out[r['payment_id'] as String] ??= []).add((
        chargeId: r['student_charge_id'] as String,
        cents: (r['amount_in_cents'] as num?)?.toInt() ?? 0,
        currency: r['currency'] as String? ?? '',
      ));
    }
    return out;
  }

  /// Ce que le tiroir a reçu pour chaque versement : une ligne par devise
  /// perçue, sa devise de frais et son taux si elle a été convertie.
  Future<Map<String, List<ReceivedLine>>> receivedBy(
    List<String> paymentIds,
  ) async {
    if (paymentIds.isEmpty) return const {};
    final rows = await _db.rawQuery(
      'SELECT payment_id, amount_in_cents, currency, pivot_currency, '
      'rate_micros, rate_text FROM payment_tenders '
      'WHERE payment_id IN (${List.filled(paymentIds.length, '?').join(',')}) '
      'ORDER BY rowid',
      paymentIds,
    );
    final out = <String, List<ReceivedLine>>{};
    for (final r in rows) {
      (out[r['payment_id'] as String] ??= []).add((
        cents: (r['amount_in_cents'] as num?)?.toInt() ?? 0,
        currency: r['currency'] as String? ?? '',
        pivot: r['pivot_currency'] as String? ?? '',
        rate:
            num.tryParse(r['rate_text'] as String? ?? '') ??
            ((r['rate_micros'] as num?) ?? ExchangeRate.scale) /
                ExchangeRate.scale,
      ));
    }
    return out;
  }

  /// Les imputations **en vigueur** des créances de l'élève, reports et
  /// transferts compris, du versement le plus ancien au plus récent.
  Future<List<ChargeShare>> liveSharesOf(
    String studentId,
    String yearId,
  ) async {
    final rows = await _db.rawQuery(
      'SELECT pa.student_charge_id AS charge_id, pa.payment_id, '
      'pa.amount_in_cents, p.paid_at '
      'FROM payment_allocations pa '
      'JOIN payments p ON p.id = pa.payment_id '
      'JOIN student_charges sc ON sc.id = pa.student_charge_id '
      'WHERE sc.student_id = ? '
      'AND (sc.academic_year_id = ? OR sc.academic_year_id IS NULL) '
      'AND ${PaymentInForceSql.inForce('p')} '
      'ORDER BY p.rowid',
      [studentId, yearId],
    );
    return [
      for (final r in rows)
        (
          chargeId: r['charge_id'] as String,
          paymentId: r['payment_id'] as String,
          cents: (r['amount_in_cents'] as num?)?.toInt() ?? 0,
          paidAt: DateTime.parse(r['paid_at'] as String),
        ),
    ];
  }

  /// Le dernier numéro de reçu (RC) de chaque versement.
  Future<Map<String, String>> receiptNumbers(List<String> paymentIds) async {
    if (paymentIds.isEmpty) return const {};
    final rows = await _db.rawQuery(
      'SELECT payment_id, number FROM generated_documents '
      'WHERE doc_domain = ? AND doc_type = ? '
      'AND payment_id IN (${List.filled(paymentIds.length, '?').join(',')}) '
      'ORDER BY created_at ASC',
      ['PAYMENT', 'RC', ...paymentIds],
    );
    return {
      for (final r in rows) r['payment_id'] as String: r['number'] as String,
    };
  }
}

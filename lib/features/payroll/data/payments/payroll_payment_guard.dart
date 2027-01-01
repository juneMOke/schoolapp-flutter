import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_money_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_wire.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// La garde du reste, relue dans la transaction qui écrit le versement : deux
/// touchers, ou une descente arrivée pendant la saisie, ne font jamais verser
/// au-delà du paiement ni du net (contrat Paie v2, §4.3).
abstract final class PayrollPaymentGuard {
  static Future<bool> fits(
    DatabaseExecutor txn,
    String paymentId,
    List<PayrollMoneyPart> parts,
  ) async {
    for (final part in parts) {
      final money = part.disbursement;
      Future<int> live({String? of}) => PayrollPaymentMoneyDao.liveTotal(
        txn,
        source: part.source,
        key: part.key,
        staffMemberId: money.staffMemberId,
        currency: money.amount.currency,
        paymentId: of,
      );
      final amount = money.amount.amountInCents;
      final item = (await txn.rawQuery(
        'SELECT amount_in_cents, paid_in_cents FROM payroll_payment_items '
        'WHERE payment_id = ? AND lower(staff_member_id) = ? '
        'AND source = ? AND item_key = ?',
        [
          paymentId,
          money.staffMemberId.toLowerCase(),
          part.source.wire,
          part.key,
        ],
      )).firstOrNull;
      if (item == null) return false;
      final byPayment = await live(of: paymentId);
      final served = item['paid_in_cents'] as int? ?? 0;
      final paid = byPayment > served ? byPayment : served;
      if (paid + amount > (item['amount_in_cents']! as int)) return false;
      final owed = await _owed(txn, part);
      if (owed != null && await live() + amount > owed) return false;
    }
    return true;
  }

  /// Le net figé, ou le montant de l'arriéré ; `null` : pas encore descendu, le
  /// serveur tranchera.
  static Future<int?> _owed(DatabaseExecutor txn, PayrollMoneyPart part) async {
    final rows = part.isManual
        ? await txn.query(
            'payroll_manual_arrears',
            columns: ['amount_per_staff_in_cents AS owed'],
            where: 'id = ?',
            whereArgs: [part.key],
          )
        : await txn.query(
            'payroll_lines',
            columns: ['net_in_cents AS owed'],
            where: 'month = ? AND lower(staff_member_id) = ? AND currency = ?',
            whereArgs: [
              part.key,
              part.disbursement.staffMemberId.toLowerCase(),
              part.disbursement.amount.currency,
            ],
          );
    return rows.firstOrNull?['owed'] as int?;
  }
}

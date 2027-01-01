import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_cancellation_store.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_disbursement_dao.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_store.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_wire.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_cancellation_dto.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_disbursement_dto.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// L'argent versé par les paiements : les versements de salaire
/// (`payroll_disbursements`) et ceux des arriérés créés à la main, qu'une même
/// entrée de la file (`push_entry_id`) porte ensemble.
///
/// Aucune méthode n'efface une ligne : un refus la marque, une annulation la
/// marque aussi.
class PayrollPaymentMoneyDao {
  final PayrollStore _store;
  final PayrollCancellationStore manualCancellations;

  PayrollPaymentMoneyDao._(this._store)
    : manualCancellations = PayrollCancellationStore(
        _store,
        manualTable,
        PayrollOutbox.paymentDisbursement,
        entryExpression: 'f.push_entry_id',
      );

  factory PayrollPaymentMoneyDao(DatabaseExecutor db) =>
      PayrollPaymentMoneyDao._(PayrollStore(db));

  static const String manualTable = 'payroll_manual_arrear_disbursements';
  static const String salaryTable = PayrollDisbursementDao.table;

  /// Écrit les versements d'une remise, en attente derrière [entryId]. Un
  /// versement refusé que l'on régularise garde son identifiant : c'est le
  /// même argent, sa ligne est reprise, jamais doublée.
  static Future<void> write(
    DatabaseExecutor txn,
    List<PayrollMoneyPart> parts, {
    required String paymentId,
    required String entryId,
    required String schoolId,
    required int nowMs,
    String? authorName,
  }) async {
    for (final part in parts) {
      final money = part.disbursement;
      await PayrollStore.upsert(
        txn,
        part.isManual ? manualTable : salaryTable,
        {'id': money.id},
        {
          'school_id': schoolId,
          'staff_member_id': money.staffMemberId,
          if (part.isManual)
            'arrear_id': part.key
          else ...{
            'month': part.key,
            'validation_gesture_id': money.validationGestureId,
          },
          'amount_in_cents': money.amount.amountInCents,
          'currency': money.amount.currency,
          'mode': money.mode.wire,
          'operator': money.operator?.wire,
          'payout_phone': money.payoutPhone,
          'reference': money.reference,
          'bank_name': money.bankName,
          'bank_account': money.bankAccount,
          'signed_register': money.signedRegister ? 1 : 0,
          'batch_id': money.batchId,
          'paid_at': money.paidAt,
          'payment_id': paymentId,
          'push_entry_id': entryId,
          'author_name': ?authorName,
          'sync_status': RecordSyncState.pending.dbValue,
          'sync_error': null,
          'sync_error_code': null,
          'created_at': nowMs,
        },
      );
    }
  }

  /// L'issue de l'envoi [entryId], pour tous les versements qu'il porte.
  static Future<void> settle(
    DatabaseExecutor txn,
    String entryId,
    RecordSyncState state, {
    String? code,
    String? reason,
  }) async {
    for (final table in [salaryTable, manualTable]) {
      await txn.update(
        table,
        {
          'sync_status': state.dbValue,
          'sync_error': reason,
          'sync_error_code': code,
        },
        where: 'push_entry_id = ?',
        whereArgs: [entryId],
      );
    }
  }

  /// Les versements refusés, à régulariser, rattachés à [paymentId].
  Future<List<PayrollMoneyPart>> refusedOn(String paymentId) => _parts(
    'f.payment_id = ? AND f.sync_status = ? AND f.cancellation_id IS NULL',
    [paymentId, RecordSyncState.failed.dbValue],
  );

  /// Ces versements précis, dans les deux tables.
  Future<List<PayrollMoneyPart>> byIds(Set<String> ids) => ids.isEmpty
      ? Future.value(const [])
      : _parts('f.id IN (${List.filled(ids.length, '?').join(', ')})', [
          ...ids,
        ]);

  Future<List<PayrollMoneyPart>> _parts(
    String where,
    List<Object?> args,
  ) async {
    final salaries = await _store.db.rawQuery(
      'SELECT f.*, ${_status(PayrollDisbursementDao.entryExpression)} '
      'FROM $salaryTable f WHERE $where',
      args,
    );
    return [
      for (final row in salaries)
        PayrollMoneyPart(
          source: PayrollItemSource.payroll,
          key: row['month']! as String,
          disbursement: PayrollDisbursementDao.entityOf(row),
        ),
      for (final manual in await _manual(where, args))
        PayrollMoneyPart(
          source: PayrollItemSource.manual,
          key: manual.arrearId,
          disbursement: manual.disbursement,
        ),
    ];
  }

  static String _status(String entry) => PayrollStore.effectiveStatusColumns(
    'f',
    PayrollOutbox.paymentDisbursement,
    entryExpression: entry,
  );

  Future<List<ManualArrearDisbursement>> manualForSchool(String schoolId) =>
      _manual('f.school_id = ?', [schoolId]);

  Future<List<ManualArrearDisbursement>> _manual(
    String where,
    List<Object?> args,
  ) async {
    final rows = await _store.db.rawQuery(
      'SELECT f.*, a.origin_month AS origin_month, '
      '${_status('f.push_entry_id')} FROM $manualTable f '
      'LEFT JOIN payroll_manual_arrears a ON a.id = f.arrear_id '
      'WHERE $where ORDER BY f.paid_at ASC, f.created_at ASC',
      args,
    );
    return [
      for (final row in rows)
        ManualArrearDisbursement(
          arrearId: row['arrear_id']! as String,
          disbursement: PayrollDisbursementDao.entityOf({
            ...row,
            'month': row['origin_month'] ?? '',
            'validation_gesture_id': '',
          }),
        ),
    ];
  }

  Future<int> applyManualPulled(
    List<ManualDisbursementDto> items, {
    required String schoolId,
    required int nowMs,
  }) async {
    if (items.isEmpty || schoolId.isEmpty) return 0;
    await _store.transaction((txn) async {
      for (final item in items) {
        await applyManual(txn, item, schoolId: schoolId);
      }
    });
    return items.length;
  }

  static Future<void> applyManual(
    DatabaseExecutor txn,
    ManualDisbursementDto item, {
    required String schoolId,
  }) => PayrollStore.upsert(
    txn,
    manualTable,
    {'id': item.id},
    {
      'school_id': schoolId,
      'arrear_id': item.arrearId,
      ...item.columns,
      ...PayrollCancellationStore.serverColumns(
        cancelledAt: item.cancelledAt,
        reason: item.cancellationReason,
      ),
      'sync_status': RecordSyncState.synced.dbValue,
      'sync_error': null,
      'sync_error_code': null,
    },
  );

  Future<void> cancelManual(
    PayrollCancellationRequestDto request, {
    required ManualArrearDisbursement target,
    required String schoolId,
    required int nowMs,
  }) => manualCancellations.request(
    request.targetId,
    cancellationId: request.cancellationId,
    reason: request.reason,
    queued: PayrollQueued(
      entryId: PayrollOutbox.entryId(
        PayrollOutbox.manualDisbursementCancellation,
        request.cancellationId,
      ),
      aggregateType: PayrollOutbox.manualDisbursementCancellation,
      aggregateId: PayrollOutbox.manualLineKey(
        target.arrearId,
        target.disbursement.staffMemberId,
      ),
      payload: request.toJson(),
    ),
    schoolId: schoolId,
    nowMs: nowMs,
  );

  /// Ce qui est déjà sorti, ou en file, sur une origine : la garde du reste,
  /// relue dans la transaction de l'écriture.
  static Future<int> liveTotal(
    DatabaseExecutor txn, {
    required PayrollItemSource source,
    required String key,
    required String staffMemberId,
    required String currency,
    String? paymentId,
  }) async {
    final manual = source == PayrollItemSource.manual;
    final failed = RecordSyncState.failed.dbValue;
    final rows = await txn.rawQuery(
      'SELECT COALESCE(SUM(amount_in_cents), 0) AS total '
      'FROM ${manual ? manualTable : salaryTable} '
      'WHERE ${manual ? 'arrear_id' : 'month'} = ? '
      'AND lower(staff_member_id) = ? AND currency = ? '
      '${paymentId == null ? '' : 'AND payment_id = ? '}'
      "AND sync_status != '$failed' AND cancelled_at IS NULL "
      "AND (cancellation_id IS NULL OR cancellation_status = '$failed')",
      [
        key,
        staffMemberId.toLowerCase(),
        Money.parse(0, currency).currency,
        ?paymentId,
      ],
    );
    return rows.single['total'] as int? ?? 0;
  }
}

/// Un versement d'arriéré créé à la main, tel qu'il descend : la forme d'un
/// versement de salaire, `manualArrearId` tenant lieu de mois.
class ManualDisbursementDto {
  final String id;
  final String arrearId;
  final Map<String, Object?> columns;
  final String? cancelledAt;
  final String? cancellationReason;

  const ManualDisbursementDto._({
    required this.id,
    required this.arrearId,
    required this.columns,
    this.cancelledAt,
    this.cancellationReason,
  });

  static ManualDisbursementDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final arrear = raw['manualArrearId'];
    if (arrear is! String || arrear.isEmpty) return null;
    // Le mois et la validation n'existent pas ici ; le reste se lit par le
    // même lecteur que les versements de salaire.
    final money = PayrollDisbursementDto.tryParse({
      ...raw,
      'month': '2000-01',
      'validationGestureId': '-',
    });
    if (money == null) return null;
    return ManualDisbursementDto._(
      id: money.id,
      arrearId: arrear,
      cancelledAt: money.cancelledAt,
      cancellationReason: money.cancellationReason,
      columns: {
        'staff_member_id': money.staffMemberId,
        'amount_in_cents': money.amountInCents,
        'currency': money.currency,
        'mode': money.mode,
        'operator': money.operator,
        'payout_phone': money.payoutPhone,
        'reference': money.reference,
        'bank_name': money.bankName,
        'bank_account': money.bankAccount,
        'signed_register': money.signedRegister ? 1 : 0,
        'batch_id': money.batchId,
        'paid_at': money.paidAt,
        'payment_id': ?money.paymentId,
        if (money.afterClosing) 'after_closing': 1,
        'author_name': ?money.recordedBy,
        'server_updated_at': money.serverUpdatedAt,
      },
    );
  }
}

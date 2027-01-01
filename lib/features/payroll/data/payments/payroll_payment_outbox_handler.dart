import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_disbursement_dao.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_api.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_money_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_refusal_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_wire.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_thread_dao.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_gesture_outbox_handler.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_outbox_handler.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_member_write_dao.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Une origine d'un paiement : l'agent, la source et sa clé.
typedef PayrollPaymentOrigin = ({String staff, String source, String key});

/// Ce que partagent les envois d'un paiement : l'ordre de la file (contrat
/// Paie v2, §8), et ce qu'un accusé écrit.
///
/// Sur un même mois : éléments variables, brouillon, geste ou déclaration,
/// versements, annulations. Rien n'attend jamais un autre mois.
abstract class PayrollPaymentOutboxHandler
    extends PayrollOutboxHandler<PayrollEnvelope> {
  final PayrollPaymentApi api;
  final PayrollPaymentDao payments;
  final PayrollPaymentRefusalDao refusals;
  final PayrollDisbursementDao disbursements;
  final int Function() now;

  PayrollPaymentOutboxHandler({
    required this.api,
    required this.payments,
    required this.refusals,
    required this.disbursements,
    required super.outbox,
    required super.currentUser,
    required super.extras,
    super.members,
    int Function()? now,
  }) : now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  /// L'enveloppe attendue.
  String get envelope;

  /// Le brouillon que porte la requête : elle-même, ou celui d'une
  /// déclaration.
  static Map<dynamic, dynamic> contentOf(PayrollEnvelope request) =>
      switch (request.body[PayrollPaymentWire.payment]) {
        final Map<dynamic, dynamic> nested => nested,
        _ => request.body,
      };

  String paymentIdOf(PayrollEnvelope request) =>
      request.body.text('paymentId') ?? contentOf(request).text('id') ?? '';

  @override
  PayrollEnvelope? parse(Object? raw) {
    final request = PayrollEnvelope.tryParse(raw, envelope);
    return request == null || paymentIdOf(request).isEmpty ? null : request;
  }

  @override
  Set<String> get waitsFor => PayrollOutbox.paymentSteps;

  /// La fiche et le contrat d'un agent tout neuf partent avant le paiement qui
  /// le nomme ; tout ce que lit le calcul, avant celui qui le verrouille.
  static const Set<String> staffInputs = {
    StaffMemberWriteDao.aggregateType,
    ...PayrollGestureOutboxHandler.contractInputs,
  };

  /// Ce que le brouillon, le geste ou le versement laisse passer d'abord sur
  /// les mêmes mois, les mêmes salaires et les mêmes arriérés.
  Map<String, Set<String>> linkedTo(Iterable<PayrollPaymentOrigin> origins) {
    final others = <String, Set<String>>{};
    for (final origin in origins) {
      if (origin.source == PayrollItemSource.manual.wire) {
        others[PayrollOutbox.manualArrearKey(origin.key)] =
            PayrollOutbox.manualArrearSteps;
        others[PayrollOutbox.manualLineKey(origin.key, origin.staff)] = const {
          PayrollOutbox.manualDisbursementCancellation,
        };
      } else {
        others[PayrollOutbox.monthKey(origin.key)] = PayrollOutbox.monthInputs;
        others[PayrollOutbox.lineKey(origin.key, origin.staff)] =
            PayrollOutbox.lineSteps;
      }
    }
    return others;
  }

  /// Le disponible d'un paiement compte les réserves des autres : ce qui a été
  /// posé avant lui sur eux part avant lui.
  Future<Map<String, Set<String>>> sharingWith(String paymentId) async => {
    for (final id in await payments.sharingWith(paymentId))
      PayrollOutbox.paymentKey(id): PayrollOutbox.paymentSteps,
  };

  static List<PayrollPaymentOrigin> originsOf(Map<dynamic, dynamic> content) {
    final lines = content['lines'];
    return [
      if (lines is List)
        for (final line in lines)
          if (line is Map)
            if (line['items'] case final List<dynamic> items)
              for (final item in items)
                if (item is Map)
                  (
                    staff: line.text('staffMemberId') ?? '',
                    source: item.text('source') ?? '',
                    key:
                        item.text('manualArrearId') ??
                        item.yearMonth('month') ??
                        '',
                  ),
    ];
  }

  /// Range l'accusé : d'abord ce qui était à nous ([own]), puis la version du
  /// serveur, qui fait foi, puis ses versements.
  Future<void> applyAck(
    PayrollPaymentAck ack,
    String schoolId, {
    required Future<void> Function(DatabaseExecutor txn) own,
    String? ackedClientUpdatedAt,
  }) async {
    await payments.store.transaction((txn) async {
      await own(txn);
      final payment = ack.payment;
      if (payment != null) {
        await payments.applyServer(
          txn,
          payment,
          schoolId: schoolId,
          nowMs: now(),
          ackedClientUpdatedAt: ackedClientUpdatedAt,
        );
      }
      for (final manual in ack.manualDisbursements) {
        await PayrollPaymentMoneyDao.applyManual(
          txn,
          manual,
          schoolId: schoolId,
        );
      }
    });
    await disbursements.applyPulled(
      ack.disbursements,
      schoolId: schoolId,
      nowMs: now(),
    );
  }

  static Future<void> acknowledgeGesture(
    DatabaseExecutor txn,
    String gestureId,
  ) => PayrollThreadDao.markGesture(txn, gestureId, RecordSyncState.synced);
}

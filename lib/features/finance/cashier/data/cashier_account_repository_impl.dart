import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/refund_due_dao.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_finance_entities.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/finance_offline_enums.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_account_assembler.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_account_dao.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_account_repository.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/finance_ledger_read_dao.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_exchange_rates_use_case.dart';

class CashierAccountRepositoryImpl implements CashierAccountRepository {
  final CashierAccountDao _dao;
  final FinanceLedgerReadDao _ledger;
  final GetExchangeRatesUseCase _rates;
  final RefundDueDao _refunds;
  final PaymentReceiptResolver _receipts;

  const CashierAccountRepositoryImpl(
    this._dao,
    this._ledger,
    this._rates,
    this._refunds,
    this._receipts,
  );

  @override
  Future<Either<Failure, CashierAccount>> load(
    String studentId,
    String academicYearId,
  ) async {
    try {
      final student = await _dao.studentOf(studentId, academicYearId);
      if (student == null) {
        return const Left(NotFoundFailure('Élève non inscrit sur l’année'));
      }
      final fees = CashierAccountAssembler.feesOf(
        await _dao.chargesOf(studentId, academicYearId),
      );
      final feeOfCharge = {
        for (final f in fees)
          for (final i in f.installments) i.chargeId: f,
      };
      final payments = (await _ledger.getPaymentsByStudent(studentId))
          .where(
            (p) =>
                p.academicYearId == null || p.academicYearId == academicYearId,
          )
          .toList();
      final ids = [for (final p in payments) p.id];
      final lines = await _dao.chargesPaidBy(ids);
      final received = await _dao.receivedBy(ids);
      final shares = await _dao.liveSharesOf(studentId, academicYearId);
      final numbers = await _receiptNumbers(payments);
      final guardian = await _dao.guardianOf(studentId);
      String? name(String? last, String? middle, String? first) {
        final full = PersonNameFormat.full(
          lastName: last ?? '',
          surname: middle ?? '',
          firstName: first ?? '',
        ).trim();
        return full.isEmpty ? null : full;
      }

      return Right(
        CashierAccount(
          student: student,
          guardianName: guardian == null
              ? null
              : name(guardian.lastName, guardian.surname, guardian.firstName),
          guardianPhone: guardian?.phone,
          fees: fees,
          refundsDue: await _refunds.dueOf(studentId, academicYearId),
          payments: [
            for (final p in payments)
              AccountPayment(
                id: p.id,
                receiptNumber: numbers[p.id],
                receiptIssued: p.receiptId != null,
                paidAt: DateTime.parse(p.paidAt),
                amounts: _received(received[p.id]) ?? p.amounts,
                payerName: name(
                  p.payerLastName,
                  p.payerMiddleName,
                  p.payerFirstName,
                ),
                collectedByName:
                    p.collectedByName ??
                    name(p.cashierLastName, null, p.cashierFirstName),
                cancelled: _isCancelled(p),
                cancelledAt: _cancelledAt(p),
                cancelledByName: p.cancelledByName,
                cancellationReasonCode:
                    p.cancellationReasonCode ?? _undone(p)?.reasonCode,
                cancellationReason: p.cancellationReason ?? _undone(p)?.reason,
                allocations: _allocations(p, lines[p.id], feeOfCharge, shares),
                convertedFrom: _converted(received[p.id])?.pivot,
                rate: _converted(received[p.id])?.rate,
                otherMethod:
                    p.method != PaymentMethod.cash &&
                    p.method != PaymentMethod.mobileMoney,
                mobileMoney: p.method == PaymentMethod.mobileMoney,
                operator: p.mobileMoneyOperator,
                externalReference: p.externalReference,
                changeGiven: p.changeGiven,
              ),
          ],
        ),
      );
    } catch (e) {
      return Left(StorageFailure('Lecture du compte impossible : $e'));
    }
  }

  /// Le numéro de chaque reçu : la ligne de cette tablette, sinon celui que le
  /// flux des pièces a appris pour un versement encaissé sur un autre poste.
  Future<Map<String, String>> _receiptNumbers(
    List<LocalPayment> payments,
  ) async {
    final numbers = {
      ...await _dao.receiptNumbers([for (final p in payments) p.id]),
    };
    for (final p in payments) {
      if (p.receiptId == null || numbers.containsKey(p.id)) continue;
      final number = (await _receipts.resolve(p.id)).number;
      if (number != null) numbers[p.id] = number;
    }
    return numbers;
  }

  /// La correction de cette tablette qui a retiré le versement des soldes,
  /// avant que le serveur ne le dise.
  static LocalPaymentCorrection? _undone(LocalPayment p) =>
      (p.correction?.status.removesOrigin ?? false) ? p.correction : null;

  static bool _isCancelled(LocalPayment p) =>
      p.cancelledAt != null || p.status == 'CANCELLED' || _undone(p) != null;

  static DateTime? _cancelledAt(LocalPayment p) {
    final ms = p.cancelledAt ?? _undone(p)?.createdAt;
    return ms == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }

  static MoneyBag? _received(List<ReceivedLine>? lines) => lines == null
      ? null
      : MoneyBag.of([for (final l in lines) Money(l.cents, l.currency)]);

  static ReceivedLine? _converted(List<ReceivedLine>? lines) =>
      lines?.where((l) => l.currency != l.pivot).firstOrNull;

  /// Les parts d'un versement, par frais : soldé ou acompte **juste après
  /// lui**, sur les seules tranches qu'il a touchées — la règle du serveur
  /// (`FeesV2Ledger`), pour que le compte et le journal disent la même chose.
  static List<AccountAllocation> _allocations(
    LocalPayment payment,
    List<PaidLine>? lines,
    Map<String, AccountFee> feeOfCharge,
    List<ChargeShare> shares,
  ) {
    final byFee = <String, (AccountFee, int, String, Set<String>)>{};
    for (final l in lines ?? const <PaidLine>[]) {
      final fee = feeOfCharge[l.chargeId];
      if (fee == null) continue;
      final prev = byFee[fee.key];
      byFee[fee.key] = (
        fee,
        (prev?.$2 ?? 0) + l.cents,
        l.currency,
        {...?prev?.$4, l.chargeId},
      );
    }
    final cancelled = _isCancelled(payment);
    return [
      for (final (fee, cents, currency, charges) in byFee.values)
        AccountAllocation(
          feeKey: fee.key,
          feeName: fee.name,
          settled: cancelled
              ? null
              : charges.every(
                  (id) => _paidUpTo(id, payment, shares) >= _expected(fee, id),
                ),
          amount: Money(cents, currency),
          total: Money(
            charges.fold(0, (sum, id) => sum + _expected(fee, id)),
            fee.currency,
          ),
        ),
    ];
  }

  static int _expected(AccountFee fee, String chargeId) =>
      fee.installments.firstWhere((i) => i.chargeId == chargeId).expectedCents;

  /// Le payé d'une créance, ce versement et ceux qui le précèdent compris ;
  /// à la même seconde, l'ordre d'écriture départage.
  static int _paidUpTo(
    String chargeId,
    LocalPayment payment,
    List<ChargeShare> shares,
  ) {
    final paidAt = DateTime.parse(payment.paidAt);
    var paid = 0;
    var seen = false;
    for (final s in shares) {
      final own = s.paymentId == payment.id;
      seen = seen || own;
      if (s.chargeId != chargeId) continue;
      if (own ||
          s.paidAt.isBefore(paidAt) ||
          (s.paidAt.isAtSameMomentAs(paidAt) && !seen)) {
        paid += s.cents;
      }
    }
    return paid;
  }

  @override
  Future<List<ExchangeRate>> rates() async =>
      (await _rates()).fold((_) => const [], (rates) => rates);
}

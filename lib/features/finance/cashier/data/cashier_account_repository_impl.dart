import 'package:dartz/dartz.dart';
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
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_exchange_rates_use_case.dart';

class CashierAccountRepositoryImpl implements CashierAccountRepository {
  final CashierAccountDao _dao;
  final FinanceLedgerReadDao _ledger;
  final GetExchangeRatesUseCase _rates;

  const CashierAccountRepositoryImpl(this._dao, this._ledger, this._rates);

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
      final numbers = await _dao.receiptNumbers(ids);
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
          payments: [
            for (final p in payments)
              AccountPayment(
                id: p.id,
                receiptNumber: numbers[p.id],
                paidAt: DateTime.parse(p.paidAt),
                amounts: p.amounts,
                payerName: name(
                  p.payerLastName,
                  p.payerMiddleName,
                  p.payerFirstName,
                ),
                collectedByName:
                    p.collectedByName ??
                    name(p.cashierLastName, null, p.cashierFirstName),
                cancelled: p.cancelledAt != null || p.status == 'CANCELLED',
                allocations: _allocations(lines[p.id], feeOfCharge),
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

  static List<AccountAllocation> _allocations(
    List<PaidLine>? lines,
    Map<String, AccountFee> feeOfCharge,
  ) {
    final byFee = <String, (AccountFee, int, String)>{};
    for (final l in lines ?? const <PaidLine>[]) {
      final fee = feeOfCharge[l.chargeId];
      if (fee == null) continue;
      final prev = byFee[fee.key];
      byFee[fee.key] = (fee, (prev?.$2 ?? 0) + l.cents, l.currency);
    }
    return [
      for (final (fee, cents, currency) in byFee.values)
        AccountAllocation(
          feeKey: fee.key,
          feeName: fee.name,
          settled: fee.settled,
          amount: Money(cents, currency),
          total: Money(fee.costCents, fee.currency),
        ),
    ];
  }

  @override
  Future<List<ExchangeRate>> rates() async =>
      (await _rates()).fold((_) => const [], (rates) => rates);
}

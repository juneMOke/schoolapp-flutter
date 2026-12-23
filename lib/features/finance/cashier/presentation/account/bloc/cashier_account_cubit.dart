import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_account_repository.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/account_overview.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/bloc/cashier_account_state.dart';

/// Encaissement v2 ▸ compte de l'élève (R4), lu sur la tablette. Une relecture
/// (fin de synchro, page tirée) garde le compte affiché jusqu'à la réponse.
class CashierAccountCubit extends Cubit<CashierAccountState> {
  final CashierAccountRepository _repository;
  final DateTime Function() _schoolToday;
  final DateTime Function() _now;
  ({String student, String year})? _target;

  CashierAccountCubit(
    this._repository, {
    required DateTime Function() schoolToday,
    DateTime Function()? now,
  }) : _schoolToday = schoolToday,
       _now = now ?? DateTime.now,
       super(const CashierAccountState());

  /// Le jour de l'école : retards et délais se comptent depuis lui.
  DateTime get today => _schoolToday();

  Future<void> load(String studentId, String academicYearId) async {
    if (isClosed) return;
    final target = (student: studentId, year: academicYearId);
    final reload = _target == target && state.account != null;
    _target = target;
    if (!reload) emit(const CashierAccountState());
    final result = await _repository.load(studentId, academicYearId);
    final rates = await _repository.rates();
    if (isClosed || _target != target) return;
    result.fold(
      (failure) => emit(
        reload
            ? state
            : CashierAccountState(
                status: CashierAccountStatus.failure,
                failure: failure,
              ),
      ),
      (account) => emit(
        CashierAccountState(
          status: CashierAccountStatus.ready,
          account: account,
          overview: AccountOverview.of(account.fees, _schoolToday()),
          usdToCdf: ExchangeRates.at(
            rates,
            base: CurrencyCode.usd,
            quote: CurrencyCode.cdf,
            moment: _now(),
          ),
        ),
      ),
    );
  }

  Future<void> refresh() async {
    final target = _target;
    if (target != null) await load(target.student, target.year);
  }
}

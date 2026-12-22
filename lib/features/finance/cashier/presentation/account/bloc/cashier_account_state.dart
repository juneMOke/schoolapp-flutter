import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/account_overview.dart';

enum CashierAccountStatus { loading, ready, failure }

/// Le compte d'un élève tel que l'écran le montre : le compte lu, ce qu'il
/// répond d'abord (R3, R4) et le taux du jour (pourcentage payé).
class CashierAccountState extends Equatable {
  final CashierAccountStatus status;
  final CashierAccount? account;
  final AccountOverview? overview;

  /// Le taux USD → CDF du jour ; `null` s'il n'y en a aucun.
  final ExchangeRate? usdToCdf;
  final Failure? failure;

  const CashierAccountState({
    this.status = CashierAccountStatus.loading,
    this.account,
    this.overview,
    this.usdToCdf,
    this.failure,
  });

  @override
  List<Object?> get props => [status, account, overview, usdToCdf, failure];
}

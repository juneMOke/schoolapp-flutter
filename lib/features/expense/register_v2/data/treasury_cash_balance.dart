import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_cash_balance.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_dashboard_repository.dart';

/// Le solde lu à la Trésorerie, en ligne seulement. Une lecture manquée ou
/// trop lente vaut « inconnu » : elle ne retient jamais un paiement.
class TreasuryCashBalance implements ExpenseCashBalance {
  static const Duration patience = Duration(seconds: 6);

  final TreasuryDashboardRepository _treasury;

  const TreasuryCashBalance(this._treasury);

  @override
  Future<int?> of(String currency) async {
    try {
      final overview = await _treasury.overview().timeout(patience);
      return overview.fold((_) => null, (value) {
        final code = CurrencyCode.normalize(currency);
        for (final entry in value.registers) {
          if (entry.register.currency.code == code) {
            return entry.balanceInCents;
          }
        }
        return null;
      });
    } catch (_) {
      return null;
    }
  }
}

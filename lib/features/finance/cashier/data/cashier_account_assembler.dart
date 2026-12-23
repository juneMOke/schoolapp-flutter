import 'package:school_app_flutter/features/finance/cashier/data/cashier_account_dao.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';

/// Les créances regroupées en frais : par `fee_item_id` dès le palier v207,
/// sinon par nature et devise (une nature n'a qu'une devise par classe).
abstract final class CashierAccountAssembler {
  static List<AccountFee> feesOf(List<AccountChargeRow> charges) {
    final groups = <String, List<AccountChargeRow>>{};
    for (final c in charges) {
      final key = c.feeItemId ?? '${c.feeCode}|${c.currency}';
      (groups[key] ??= []).add(c);
    }
    return [
      for (final entry in groups.entries)
        AccountFee(
          key: entry.key,
          name: entry.value.first.feeItemName ?? _nameOf(entry.value),
          feeCode: entry.value.first.feeCode,
          currency: entry.value.first.currency,
          installments: [
            for (final c in entry.value)
              AccountInstallment(
                chargeId: c.id,
                feeTariffId: c.feeTariffId,
                rank: c.rank,
                label: c.label,
                expectedCents: c.expectedCents,
                paidCents: c.paidCents,
                currency: c.currency,
                dueAt: c.dueAt,
              ),
          ],
        ),
    ];
  }

  /// Le nom d'un frais sans fiche : le libellé de la créance seule, sinon
  /// ce que les libellés des tranches ont en commun (« Frais de scolarité »
  /// pour « Frais de scolarité — T1 », « … — T2 »).
  static String _nameOf(List<AccountChargeRow> charges) {
    final first = charges.first.label;
    if (charges.length == 1) return first;
    var prefix = first;
    for (final c in charges.skip(1)) {
      var n = 0;
      while (n < prefix.length &&
          n < c.label.length &&
          prefix[n] == c.label[n]) {
        n++;
      }
      prefix = prefix.substring(0, n);
    }
    final trimmed = prefix.replaceAll(RegExp(r'[\s\-–—·:,/(]+\w?$'), '').trim();
    return trimmed.length < 3 ? first : trimmed;
  }
}

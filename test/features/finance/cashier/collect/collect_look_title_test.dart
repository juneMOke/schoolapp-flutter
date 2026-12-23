import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

AccountInstallment _tranche(int rank) => AccountInstallment(
  chargeId: 'c$rank',
  rank: rank,
  // Le libellé réel d'une créance répète le nom du frais.
  label: 'Frais de scolarité — T$rank',
  expectedCents: 6000,
  paidCents: 0,
  currency: 'USD',
  dueAt: '2026-09-01',
);

void main() {
  test('une tranche se nomme par son rang, jamais deux fois le frais', () {
    final l10n = lookupAppLocalizations(const Locale('fr'));
    final tranches = [_tranche(1), _tranche(2)];
    final fee = AccountFee(
      key: 'k',
      name: 'Frais de scolarité',
      feeCode: 'TUITION',
      currency: 'USD',
      installments: tranches,
    );
    final line = CollectLine(
      fee: fee,
      installments: [tranches[1]],
      checked: true,
      payIn: 'USD',
      typedCents: null,
      driver: CollectDriver.value,
    );
    expect(CollectLook.title(line, l10n), 'Frais de scolarité · tranche 2');
    expect(
      CollectLook.short(CollectPlan.outcomeOf(line, null)!, l10n),
      'Scolarité · T2',
    );
    // Deux tranches ouvertes : le frais seul, et les tranches touchées.
    final both = CollectLine(
      fee: fee,
      installments: tranches,
      payIn: 'USD',
      typedCents: 7000,
    );
    expect(CollectLook.title(both, l10n), 'Frais de scolarité');
    expect(
      CollectLook.short(CollectPlan.outcomeOf(both, null)!, l10n),
      'Scolarité · T1 + T2',
    );
  });
}

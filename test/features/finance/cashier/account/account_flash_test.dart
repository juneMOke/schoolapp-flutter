import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_flash.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';

import 'cashier_account_harness.dart';

void main() {
  test('après un encaissement, seules les tranches qui ont monté', () {
    final before = josue();
    final after = josue(settled: true);
    final paid = {
      for (final f in before.fees)
        for (final i in f.installments) i.chargeId: i.paidCents,
    };
    final flash = AccountFlash.collected(before, after, 'p');
    final raised = <AccountInstallment>[
      for (final f in after.fees)
        for (final i in f.installments)
          if (i.paidCents > (paid[i.chargeId] ?? i.paidCents)) i,
    ];
    expect(raised, isNotEmpty);
    expect(flash.chargeIds, {for (final i in raised) i.chargeId});
    expect(flash.ofPayment('p'), AppColors.gestureOkSoft);
  });

  test('sans compte d’avant, aucune tranche ne s’éclaire', () {
    expect(AccountFlash.collected(null, josue(), 'p').chargeIds, isEmpty);
  });

  test('un reçu refermé : bleu ; annulé : rouge', () {
    expect(
      AccountFlash.receipt('r', cancelled: false).ofPayment('r'),
      AppColors.gestureInfoSoft,
    );
    expect(
      AccountFlash.receipt('r', cancelled: true).ofPayment('r'),
      AppColors.gestureDangerSoft,
    );
  });

  test('nom court d’un frais', () {
    expect(AccountText.shortFee("Frais d'inscription"), 'Inscription');
    expect(AccountText.shortFee('Frais de scolarité'), 'Scolarité');
    expect(AccountText.shortFee('Frais de la cantine'), 'Cantine');
    expect(AccountText.shortFee('Fournitures scolaires'), 'Fournitures');
    expect(AccountText.shortFee('Activités parascolaires'), 'Activités');
    expect(AccountText.shortFee('Frais scolaires'), 'Frais scolaires');
  });
}

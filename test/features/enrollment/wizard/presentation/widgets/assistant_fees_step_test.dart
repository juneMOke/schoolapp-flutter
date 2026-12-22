import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/fees/assistant_fee_cards.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/grantable_reduction.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_finance_entities.dart';

import '../../assistant_harness.dart';

/// Étape Frais (recette du 22/12) : les réductions se saisissent avant la
/// présentation des frais.
void main() {
  const tariffs = [
    LocalFeeTariff(
      id: 't1',
      feeCode: 'REGISTRATION',
      label: 'Frais d’inscription',
      amountInCents: 7500,
      currency: 'USD',
      schoolLevelId: 'p6',
    ),
  ];
  const reductions = [
    GrantableReduction(code: 'STAFF_CHILD', label: 'Enfant du personnel'),
    GrantableReduction(code: 'LARGE_FAMILY', label: 'Famille nombreuse'),
  ];

  Future<void> openFees(WidgetTester tester, AssistantHarness h) async {
    addTearDown(h.cubit.close);
    await h.pump(tester, window: const Size(1280, 1000));
    h.cubit.updateIdentity(
      const AssistantIdentity(
        lastName: 'KABONGO',
        surname: 'MWAMBA',
        firstName: 'DANIEL',
        dateOfBirth: '2012-01-14',
        birthPlace: 'Kinshasa',
        nationality: 'Congolaise (R.D. Congo)',
        gender: 'MALE',
      ),
    );
    h.cubit.updateTarget(
      const AssistantTarget(
        academicYearId: 'y26',
        levelGroupId: 'pri',
        levelId: 'p6',
        manual: true,
      ),
    );
    for (var i = 0; i < 4; i++) {
      h.cubit.next();
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('les réductions précèdent les frais', (tester) async {
    await openFees(
      tester,
      AssistantHarness(tariffs: tariffs, reductions: reductions),
    );
    final reduction = tester.getRect(find.text('Famille nombreuse'));
    final fees = tester.getRect(find.byType(AssistantFeeCards));
    expect(reduction.bottom, lessThan(fees.top));
  });

  testWidgets('sans réduction offerte, les frais seuls', (tester) async {
    await openFees(tester, AssistantHarness(tariffs: tariffs));
    expect(find.text('Réductions'), findsNothing);
    expect(find.byType(AssistantFeeCards), findsOneWidget);
  });
}

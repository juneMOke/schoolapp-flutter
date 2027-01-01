import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_draft.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_field.dart';

import '../payroll_config_samples.dart';

void main() {
  const saved = payrollConfigSettings;
  const ipr = 'currencyRules.USD.iprFlatInCents';
  late PayrollConfigDraft draft;

  setUp(() => draft = PayrollConfigDraft(saved));
  tearDown(() => draft.dispose());

  test('intact, il rend le barème à l identique', () {
    expect(draft.isDirty, isFalse);
    expect(draft.effective, saved);
  });

  test('les unités : %, coefficient, montant', () {
    draft.controller('onemPermille').text = '0,3';
    draft.controller('overtimeMultiplierPermille').text = '1.5';
    draft.controller(ipr).text = '2,50';
    expect(draft.effective.onemPermille, 3);
    expect(draft.effective.overtimeMultiplierPermille, 1500);
    expect(draft.effective.of('USD').iprFlatInCents, 250);
  });

  test('trop de décimales : refusé, jamais arrondi en silence', () {
    draft.controller('onemPermille').text = '0,25';
    expect(draft.isInvalid('onemPermille'), isTrue);
    expect(draft.effective.onemPermille, saved.onemPermille);
    expect(draft.isDirty, isTrue);
  });

  test('un plafond à 0 veut dire aucun plafond', () {
    final field = PayrollConfigNumbers.limitKey('declarationLimits', 'USD');
    draft.controller(field).text = '500';
    expect(draft.effective.payments.declarationLimits, {'USD': 50000});
    expect(draft.countOf(PayrollSettingsSection.payments), 1);
    draft.controller(field).text = '0';
    expect(draft.effective.payments.declarationLimits, isEmpty);
    expect(draft.isDirty, isFalse);
  });

  test('un autre poste enregistre : l intact suit, la saisie reste', () {
    draft.controller(ipr).text = '3';
    draft.edit((s) => s.copyWith(childcareEnabled: false));
    draft.rebase(saved.copyWith(loanMaxMonths: 9, staffLoansEnabled: false));
    final next = draft.effective;
    expect(next.loanMaxMonths, 9);
    expect(next.staffLoansEnabled, isFalse);
    expect(next.of('USD').iprFlatInCents, 300);
    expect(next.childcareEnabled, isFalse);
    expect(draft.changes.map((change) => change.field), [
      ipr,
      'childcareEnabled',
    ]);
  });

  test('enregistré, il repart du barème rangé', () {
    draft.controller(ipr).text = '3';
    draft.adopt(draft.effective);
    expect(draft.isDirty, isFalse);
    expect(draft.controller(ipr).text, '3,00');
  });

  test('les défauts d une rubrique, puis du barème entier', () {
    draft.resetToDefaults(PayrollSettingsSection.payslip);
    expect(draft.effective.payments.payslipPlace, isNull);
    expect(draft.effective.of('USD').iprFlatInCents, 200);
    draft.resetToDefaults();
    expect(draft.effective.of('USD').iprFlatInCents, 0);
    // Une devise que l'école n'a pas n'apparaît pas ; ses listes restent.
    expect(draft.effective.byCurrency.keys, ['USD']);
    expect(
      draft.effective.payments.approvalMethods,
      saved.payments.approvalMethods,
    );
  });
}

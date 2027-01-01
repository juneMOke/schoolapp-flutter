import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_choice_list.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_impact.dart';

import '../../payroll_config_samples.dart';

void main() {
  const settings = payrollConfigSettings;

  group('PayrollSettingsDiff', () {
    test('rien ne change : rien à montrer', () {
      expect(
        PayrollSettingsDiff.changes(settings, settings.copyWith()),
        isEmpty,
      );
    });

    test('les noms du serveur, dans l ordre des rubriques', () {
      final next = settings.copyWith(
        loanMaxMonths: 6,
        byCurrency: {'USD': settings.of('USD').copyWith(iprFlatInCents: 300)},
        payments: settings.payments.copyWith(
          declarationLimits: const {'USD': 50000},
        ),
      );
      final changes = PayrollSettingsDiff.changes(settings, next);
      expect(changes.map((change) => change.field), [
        'currencyRules.USD.iprFlatInCents',
        'payments.declarationLimits',
        'loanMaxMonths',
      ]);
      expect((changes.first.before, changes.first.after), (200, 300));
    });

    test('un bloc que le serveur ne sert pas ne change jamais', () {
      final old = settings.copyWith(payments: PayrollPaymentSettings.defaults);
      final next = old.copyWith(
        payments: old.payments.copyWith(circuitRequired: true),
      );
      expect(PayrollSettingsDiff.changes(old, next), isEmpty);
    });

    test('ouvrir une déclaration sans plafond, ou lever le plafond', () {
      final limited = settings.copyWith(
        payments: settings.payments.copyWith(
          declarationEnabled: true,
          declarationLimits: const {'USD': 50000},
        ),
      );
      final unlimited = settings.copyWith(
        payments: settings.payments.copyWith(declarationEnabled: true),
      );
      bool opens(from, to) =>
          PayrollSettingsDiff.opensUnlimitedDeclaration(from, to);
      expect(opens(settings, limited), isFalse);
      expect(opens(settings, unlimited), isTrue);
      expect(opens(limited, unlimited), isTrue);
      expect(opens(unlimited, unlimited), isFalse);
    });
  });

  group('PayrollChoiceList', () {
    const list = [
      PayrollChoice(code: 'WHATSAPP', label: 'Par WhatsApp'),
      PayrollChoice(code: 'ORAL', label: 'De vive voix'),
    ];

    test('un code lisible et unique, archivés compris', () {
      final once = PayrollChoiceList.add(list, ' Été à l’école ');
      expect(once.last.label, 'Été à l’école');
      expect(once.last.code, 'ETE_A_L_ECOLE');
      final twice = PayrollChoiceList.add(once, 'ete a l ecole');
      expect(twice.last.code, 'ETE_A_L_ECOLE_2');
      final long = PayrollChoiceList.add(list, 'mot ' * 20);
      expect(long.last.code.length, lessThanOrEqualTo(40));
    });

    test('renommer garde le code', () {
      final next = PayrollChoiceList.rename(list, 'ORAL', 'Au bureau');
      expect(next.last, const PayrollChoice(code: 'ORAL', label: 'Au bureau'));
    });

    test('un choix enregistré s archive, un nouveau s oublie', () {
      final added = PayrollChoiceList.add(list, 'Par courrier');
      final gone = PayrollChoiceList.remove(
        added,
        added.last.code,
        saved: list,
      );
      expect(gone, list);
      final archived = PayrollChoiceList.remove(list, 'ORAL', saved: list);
      expect(archived.last.archived, isTrue);
      expect(PayrollChoiceList.restore(archived, 'ORAL'), list);
    });

    test('le dernier choix actif reste', () {
      expect(PayrollChoiceList.remove([list.first], 'WHATSAPP', saved: list), [
        list.first,
      ]);
    });

    test('vide, en double, trop long, complet', () {
      expect(PayrollChoiceList.check(list, '  '), PayrollChoiceError.required);
      expect(
        PayrollChoiceList.check(list, 'par whatsapp'),
        PayrollChoiceError.twice,
      );
      expect(
        PayrollChoiceList.check(list, 'Par WhatsApp', renaming: 'WHATSAPP'),
        isNull,
      );
      expect(
        PayrollChoiceList.check(list, 'x' * 81),
        PayrollChoiceError.tooLong,
      );
      var full = list;
      for (var n = 3; n <= 10; n++) {
        full = PayrollChoiceList.add(full, 'Choix $n');
      }
      expect(PayrollChoiceList.check(full, 'De trop'), PayrollChoiceError.full);
    });
  });

  group('effet sur la paie en préparation', () {
    test('le net bouge du forfait, agent par agent', () {
      final next = settings.copyWith(
        byCurrency: {'USD': settings.of('USD').copyWith(iprFlatInCents: 300)},
      );
      final impact = PayrollSettingsImpact.of(
        payrollConfigSnapshot(),
        next,
        currentMonth: '2026-10',
      );
      expect(impact.month, '2026-10');
      expect(impact.agents, 2);
      expect(impact.nets.single, (
        currency: 'USD',
        before: 69600,
        after: 69400,
      ));
    });

    test('un mois validé ne bouge pas', () {
      final impact = PayrollSettingsImpact.of(
        payrollConfigSnapshot(),
        settings.copyWith(legalDeductionsEnabled: false),
        currentMonth: '2026-09',
      );
      expect(impact.month, isNull);
      expect(impact.nets, isEmpty);
    });
  });

  group('simulation', () {
    PayrollSettingsSimulation run({int? days, int advance = 0}) =>
        PayrollSettingsSimulation.run(
          settings,
          month: '2026-09',
          currency: 'USD',
          grossInCents: 30000,
          workedDays: days,
          advanceInCents: advance,
        );

    test('300 dollars, l exemple de la maquette', () {
      final result = run();
      expect(result.legalInCents, 200);
      expect(result.line.netInCents, 29800);
      expect(result.employerCostInCents, 34560);
      expect(PayrollSettingsSimulation.dayValue(30000, '2026-09'), 1364);
    });

    test('des jours manqués et une avance se retiennent', () {
      final result = run(days: 21, advance: 5000);
      expect(result.line.deductions.absenceInCents, 1364);
      expect(result.line.advanceInCents, 5000);
      expect(result.line.netInCents, 30000 - 200 - 1364 - 5000);
    });

    test('plus de jours que le mois : aucune absence', () {
      expect(run(days: 40).line.deductions.absenceInCents, 0);
    });
  });
}

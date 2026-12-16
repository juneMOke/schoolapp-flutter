import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/enrollment_fee_summary.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_finance_entities.dart';

LocalFeeTariff _t(
  String code,
  int cents,
  String currency, {
  String level = 'p6',
}) => LocalFeeTariff(
  id: '$code-$currency-$level-$cents',
  feeCode: code,
  label: code,
  amountInCents: cents,
  currency: currency,
  schoolLevelId: level,
);

void main() {
  test('inscription = quatre natures ; un total par devise, USD d abord', () {
    final s = EnrollmentFeeSummary.of(
      schoolLevelId: 'p6',
      tariffs: [
        _t('TUITION', 90000, 'CDF'),
        _t('REGISTRATION', 5000, 'USD'),
        _t('admission', 2500, 'usd'),
        _t('TUITION', 96500, 'USD'),
        _t('APPLICATION', 1000, 'CDF'),
        _t('REGISTRATION', 9999, 'USD', level: 'p5'),
      ],
    );
    expect(s.lines, hasLength(5));
    expect(s.dueAtEnrollment, const [Money(7500, 'USD'), Money(1000, 'CDF')]);
    expect(s.yearTotal, const [Money(104000, 'USD'), Money(91000, 'CDF')]);
  });

  test('sans ligne d inscription : rien à payer à l inscription', () {
    final s = EnrollmentFeeSummary.of(
      schoolLevelId: 'p6',
      tariffs: [_t('TUITION', 100, 'USD')],
    );
    expect(s.dueAtEnrollment, isEmpty);
    expect(s.isEmpty, isFalse);
  });

  test('une ligne sans niveau ne compte pas', () {
    final s = EnrollmentFeeSummary.of(
      schoolLevelId: 'p6',
      tariffs: [
        const LocalFeeTariff(
          id: 'c',
          feeCode: 'REGISTRATION',
          label: 'cycle',
          amountInCents: 100,
          currency: 'USD',
          schoolLevelGroupId: 'pri',
        ),
      ],
    );
    expect(s.isEmpty, isTrue);
  });
}

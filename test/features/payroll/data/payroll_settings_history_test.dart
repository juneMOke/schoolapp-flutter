import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/payroll/data/settings/payroll_settings_history_repository_impl.dart';

void main() {
  test('les versions, leur auteur et leurs changements', () {
    final versions = PayrollSettingsHistoryRepositoryImpl.parse([
      {
        'rank': 2,
        'current': true,
        'at': '2026-12-30T10:00:00Z',
        'by': {'id': 'u-1', 'name': 'MOKE Junior'},
        'changes': [
          {
            'field': 'payments.declarationEnabled',
            'before': false,
            'after': true,
          },
        ],
      },
      {'rank': 1, 'at': '2026-12-01T10:00:00Z', 'by': null},
    ]);
    expect(versions.first.current, isTrue);
    expect(versions.first.authorName, 'MOKE Junior');
    expect(versions.first.changes.single.after, isTrue);
    expect(versions.last.authorName, isNull);
    expect(versions.last.changes, isEmpty);
  });

  test('un corps illisible est une erreur, pas un historique vide', () {
    expect(
      () => PayrollSettingsHistoryRepositoryImpl.parse({'versions': []}),
      throwsA(anything),
    );
  });
}

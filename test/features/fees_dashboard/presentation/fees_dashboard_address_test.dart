import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_filter.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_dashboard_address.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';

void main() {
  test('le défaut ne laisse aucune trace dans l’adresse', () {
    expect(
      const FeesDashboardAddress().toParams().values.every((v) => v == null),
      isTrue,
    );
  });

  test('aller-retour complet', () {
    final address = FeesDashboardAddress(
      window: TillWindow.custom(
        from: DateTime(2026, 9, 1),
        to: DateTime(2026, 9, 5),
      ),
      filter: const FeesPaymentsFilter(
        query: 'kasenda',
        currency: 'CDF',
        classroomId: FeesPaymentsFilter.unassignedClassroom,
        feeCodes: ['TUITION', 'SUPPLIES'],
      ),
      pageIndex: 2,
    );

    final params = address.toParams();
    expect(params[FeesDashboardAddress.periodParam], 'custom');
    expect(params[FeesDashboardAddress.fromParam], '2026-09-01');
    expect(params[FeesDashboardAddress.classroomParam], 'non-affectes');
    expect(params[FeesDashboardAddress.feeCodesParam], 'TUITION,SUPPLIES');
    expect(params[FeesDashboardAddress.pageParam], '3');

    expect(FeesDashboardAddress.fromParams(params), address);
  });

  test('une adresse retouchée retombe sur le défaut, sans échouer', () {
    final address = FeesDashboardAddress.fromParams(const {
      FeesDashboardAddress.periodParam: 'custom',
      FeesDashboardAddress.fromParam: 'hier',
      FeesDashboardAddress.currencyParam: 'EUR',
      FeesDashboardAddress.pageParam: '-4',
      FeesDashboardAddress.feeCodesParam: ' tuition, ,',
    });

    expect(address.window, const TillWindow.day());
    expect(address.filter.currency, isNull);
    expect(address.filter.feeCodes, ['TUITION']);
    expect(address.pageIndex, 0);
  });

  test('des bornes inversées sont remises dans l’ordre', () {
    final address = FeesDashboardAddress.fromParams(const {
      FeesDashboardAddress.periodParam: 'custom',
      FeesDashboardAddress.fromParam: '2026-09-05',
      FeesDashboardAddress.toParam: '2026-09-01',
    });

    expect(address.window.from, DateTime(2026, 9, 1));
    expect(address.window.to, DateTime(2026, 9, 5));
  });

  test('une classe ou une rubrique illisible est ignorée, pas envoyée', () {
    final address = FeesDashboardAddress.fromParams(const {
      FeesDashboardAddress.classroomParam: 'xyz',
      FeesDashboardAddress.feeCodesParam: 'TUITION,frais d’examen',
    });
    expect(address.filter.classroomId, isNull);
    expect(address.filter.feeCodes, ['TUITION']);

    const uuid = '0b6c2f0e-3d1a-4b5c-9e7f-1a2b3c4d5e6f';
    expect(
      FeesDashboardAddress.fromParams(const {
        FeesDashboardAddress.classroomParam: uuid,
      }).filter.classroomId,
      uuid,
    );
  });
}

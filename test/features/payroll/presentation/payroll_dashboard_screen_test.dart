import 'dart:convert';

import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/payroll/data/dashboard/payroll_dashboard_json.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_months.dart';

import '../../../test_helpers/reference_formats.dart';
import '../payroll_dashboard_samples.dart';
import 'payroll_dashboard_harness.dart';

/// RH · Paie ▸ Tableau de bord v2 : l'écran entier, sous un vrai routeur.
void main() {
  late DashboardHarness harness;

  setUp(() => harness = DashboardHarness());

  Future<void> pump(
    WidgetTester tester, {
    List<Perm>? permissions,
    String query = '',
    Size? window = const Size(1280, 5200),
  }) async {
    if (window != null) setTestWindow(tester, window);
    await tester.pumpWidget(
      permissions == null
          ? harness.build(query: query)
          : harness.build(query: query, permissions: permissions),
    );
    await tester.pumpAndSettle();
  }

  const bursar = [Perm.hrPayRead, Perm.hrPayWrite];
  const direction = [Perm.hrPayRead, Perm.hrPayManage];

  testAtReferenceFormats('le tableau de bord de la paie', (
    tester,
    format,
  ) async {
    await pump(tester, window: null);

    expect(find.text('Septembre 2026'), findsOneWidget);
    // La page descend jusqu'à son pied sans rien faire déborder.
    for (final title in [
      'Où va le coût prévu',
      'Où en est la paie',
      'Versements des derniers mois',
      'Prêts et avances',
      'Arriérés par salarié',
      'Ce que chaque salarié perçoit',
    ]) {
      await tester.ensureVisible(find.text(title));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    }
  });

  testAtReferenceFormats('la fenêtre d un agent', (tester, format) async {
    await pump(tester, window: null);
    final name = find.text('KANKU TSHIALA Olivier').last;
    await tester.ensureVisible(name);
    await tester.pumpAndSettle();
    await tester.tap(name);
    await tester.pumpAndSettle();
    expect(find.text('Retenues du mois'), findsOneWidget);
  });

  group('où mènent les gestes', () {
    testWidgets('« Solder » ouvre les Arriérés, dans la coquille', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text('Solder les arriérés'));
      await tester.pumpAndSettle();
      expect(harness.address.path, startsWith('/home/'));
      expect(harness.address.path, contains('arrieres'));
    });

    testWidgets('la direction valide depuis Paiements, sur ce mois', (
      tester,
    ) async {
      harness.answer = (_) => Right(
        PayrollDashboardJson.fromJson(
          payrollDashboardSample(attendanceClosed: true)
            ..['status'] = 'SUBMITTED',
        ),
      );
      await pump(tester, permissions: direction);
      await tester.tap(find.text('Valider la paie'));
      await tester.pumpAndSettle();
      expect(harness.address.path, contains('paie-paiements'));
      expect(harness.address.queryParameters['mois'], '2026-09');
    });

    testWidgets('l économe ne voit pas « Valider »', (tester) async {
      harness.answer = (_) => Right(
        PayrollDashboardJson.fromJson(
          payrollDashboardSample(attendanceClosed: true)
            ..['status'] = 'SUBMITTED',
        ),
      );
      await pump(tester, permissions: bursar);
      expect(find.text('Valider la paie'), findsNothing);
      expect(find.text('Où en est la paie'), findsOneWidget);
    });

    testWidgets('sans le registre, pas de lien vers le récapitulatif', (
      tester,
    ) async {
      await pump(tester, permissions: const [Perm.hrPayRead]);
      expect(find.text('Ouvrir le récapitulatif'), findsNothing);
      expect(find.text('Retenues pour absences'), findsOneWidget);
    });
  });

  group('l adresse', () {
    testWidgets('elle pose le mois, le filtre et la recherche', (tester) async {
      await pump(
        tester,
        query:
            '?mois=2026-08&filtre=${PayrollDashboardFilter.outstanding.address}&q=Ruth',
      );
      final state = harness.cubit.state;
      expect(state.month, '2026-08');
      expect(state.filter, PayrollDashboardFilter.outstanding);
      expect(state.search, 'Ruth');
    });

    testWidgets('un mois ouvert à l écran s y écrit', (tester) async {
      await pump(tester);
      await tester.tap(find.byTooltip('Mois précédent'));
      await tester.pumpAndSettle();
      expect(harness.address.queryParameters['mois'], '2026-08');
    });
  });

  testWidgets('deux devises : la choisie s écrit, un F5 la rend', (
    tester,
  ) async {
    final json = payrollDashboardSample();
    final usd = (json['currencies'] as List).first as Map<String, dynamic>;
    final cdf = jsonDecode(jsonEncode(usd)) as Map<String, dynamic>
      ..['currency'] = 'CDF';
    json['currencies'] = [usd, cdf];
    Either<Failure, PayrollDashboard> answer(String _) =>
        Right(PayrollDashboardJson.fromJson(json));
    harness.answer = answer;
    await pump(tester);
    expect(harness.address.queryParameters, isEmpty);
    await tester.tap(find.text('francs'));
    await tester.pumpAndSettle();
    expect(harness.address.queryParameters['devise'], 'CDF');

    harness = DashboardHarness()..answer = answer;
    await tester.pumpWidget(const SizedBox());
    await pump(tester, query: '?devise=CDF');
    expect(harness.cubit.state.section?.currency, 'CDF');
    await tester.tap(find.text('dollars'));
    await tester.pumpAndSettle();
    expect(harness.address.queryParameters.containsKey('devise'), isFalse);
  });

  testWidgets('le PDF part sur la question de l écran', (tester) async {
    when(
      () => harness.payslips.dashboard(
        any(),
        filter: any(named: 'filter'),
        query: any(named: 'query'),
      ),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    await pump(
      tester,
      query:
          '?mois=2026-08&filtre=${PayrollDashboardFilter.outstanding.address}&q=Ruth',
    );
    await tester.tap(find.text('PDF'));
    await tester.pumpAndSettle();
    verify(
      () => harness.payslips.dashboard(
        '2026-08',
        filter: 'OUTSTANDING',
        query: 'Ruth',
      ),
    ).called(1);
  });

  group('états', () {
    testWidgets('hors ligne avec une photo : datée, et sans PDF', (
      tester,
    ) async {
      harness.answer = (_) => Right(
        PayrollDashboardJson.fromJson(payrollDashboardSample()).cached(),
      );
      await pump(tester);
      expect(find.text('Coût prévu'.toUpperCase()), findsOneWidget);
      expect(find.textContaining('Hors ligne'), findsWidgets);
      await tester.tap(find.text('PDF'), warnIfMissed: false);
      await tester.pumpAndSettle();
      verifyNever(
        () => harness.payslips.dashboard(
          any(),
          filter: any(named: 'filter'),
          query: any(named: 'query'),
        ),
      );
    });

    testWidgets('sans réseau ni photo : l erreur, avec « Réessayer »', (
      tester,
    ) async {
      harness.answer = (_) => const Left(NetworkFailure());
      await pump(tester);
      expect(find.text('Réessayer'), findsOneWidget);
    });

    testWidgets('un refus ne propose pas de réessayer', (tester) async {
      harness.answer = (_) => const Left(UnauthorizedFailure());
      await pump(tester);
      expect(find.byType(EteeloErrorResult), findsOneWidget);
      expect(find.text('Réessayer'), findsNothing);
    });

    testWidgets('aucune paie ce mois : le vide', (tester) async {
      harness.answer = (month) => Right(
        PayrollDashboard(
          month: month,
          status: PayrollMonthStatus.none,
          situationAt: '2026-09-28T09:00:00Z',
        ),
      );
      await pump(tester);
      expect(find.text('Aucune paie pour ce mois'), findsOneWidget);
    });

    testWidgets('un serveur plus ancien : sans circuit ni échéancier', (
      tester,
    ) async {
      final json = payrollDashboardSample()
        ..remove('circuit')
        ..remove('payments')
        ..remove('overDeducted');
      for (final row in json['arrears'] as List) {
        (row as Map).remove('manualDues');
      }
      for (final row in json['advances'] as List) {
        (row as Map).remove('schedule');
      }
      harness.answer = (_) => Right(PayrollDashboardJson.fromJson(json));
      await pump(tester);
      expect(find.text('Où en est la paie'), findsOneWidget);
      expect(find.textContaining('dépassent'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('PayrollDashboardMonths.firstPickable', () {
    PayrollDashboardState state(String month) =>
        PayrollDashboardState(month: month, currentMonth: '2026-09');

    test('les douze mois qui finissent au mois en cours', () {
      expect(PayrollDashboardMonths.firstPickable(state('2026-05')), '2025-10');
    });

    test('un mois plus ancien, atteint aux flèches, reste choisissable', () {
      expect(PayrollDashboardMonths.firstPickable(state('2024-03')), '2024-03');
    });
  });
}

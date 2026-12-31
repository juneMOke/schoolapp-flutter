import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_header.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_advances_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_settings_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dialogs/payroll_advance_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advances_location.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payroll_month_location.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

import '../../staff/staff_builders.dart';
import '../payroll_builders.dart';
import '../payroll_config_samples.dart';
import 'payroll_screen_harness.dart';

/// Les filtres de RH · Paie tenus dans l'adresse : écrits au geste, rendus
/// par un F5 (un écran rebâti à neuf depuis la seule adresse).
void main() {
  PayrollSnapshot snapshot() => PayrollSnapshot(
    members: [
      member('m-1', lastName: 'Mayala', firstName: 'Ruth'),
      member('m-2', lastName: 'Kabeya', firstName: 'Jean'),
    ],
    contractsByMember: {
      'm-1': [contract('m-1', from: '2026-06-01')],
      'm-2': [
        contract('m-2', from: '2026-06-01', kind: StaffContractKind.vacataire),
      ],
    },
    settings: PayrollSettings.defaults,
    profiles: const {},
    headers: {
      '2026-09': const PayrollHeader(
        id: 'p-09',
        month: '2026-09',
        status: PayrollStatus.validated,
        validationGestureId: 'g-v',
      ),
    },
    variables: const {},
    frozenLines: {
      '2026-09': [frozenLine('m-1', '2026-09'), frozenLine('m-2', '2026-09')],
    },
    summaries: const {},
    gestures: const [],
    advances: [advance('m-1')],
    disbursements: const [],
    schoolYears: const [(start: '2026-09-07', end: '2027-07-02')],
    shareTraces: const {},
    hasEverSynced: true,
  );

  Future<void> wide(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('le livre', () {
    testWidgets('contrat et versement s\'inscrivent ; F5 les restitue', (
      tester,
    ) async {
      await wide(tester);
      late GoRouter router;
      Uri address() => router.routeInformationProvider.value.uri;
      await pumpPayrollScreen(
        tester,
        snapshot: snapshot(),
        location: '/home/paie?mois=2026-09',
        child: const PayrollMonthLocation(child: PayrollScreen()),
        onRouter: (r) => router = r,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Permanent').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Non payés').first);
      await tester.pumpAndSettle();

      final written = address();
      expect(written.queryParameters, {
        'mois': '2026-09',
        'contrat': 'permanent',
        'versement': 'unpaid',
      });

      final reopened = await pumpPayrollScreen(
        tester,
        snapshot: snapshot(),
        location: written.toString(),
        child: const PayrollMonthLocation(child: PayrollScreen()),
        onRouter: (r) => router = r,
      );
      await tester.pumpAndSettle();

      expect(reopened.cubit.state.month, '2026-09');
      expect(reopened.cubit.state.contractFilter, StaffContractKind.permanent);
      expect(reopened.cubit.state.payFilter, PayrollPayFilter.unpaid);
      expect(address().queryParameters, written.queryParameters);
    });
  });

  group('la fiche ouverte depuis le livre', () {
    testWidgets('son adresse garde les filtres du livre : le retour après F5 '
        'retrouve le même livre', (tester) async {
      await wide(tester);
      late GoRouter router;
      Uri address() => router.routeInformationProvider.value.uri;
      await pumpPayrollScreen(
        tester,
        snapshot: snapshot(),
        location: '/home/paie?mois=2026-09&versement=unpaid',
        child: const PayrollMonthLocation(child: PayrollScreen()),
        onRouter: (r) => router = r,
      );
      await tester.pumpAndSettle();

      final eye = find.byTooltip("Ouvrir la fiche de l'agent").first;
      await tester.ensureVisible(eye);
      await tester.tap(eye);
      await tester.pumpAndSettle();

      expect(address().path, startsWith('/home/paie/m-'));
      expect(address().queryParameters, {
        'mois': '2026-09',
        'versement': 'unpaid',
        'mois-agent': '2026-09',
      });
    });
  });

  group('les avances', () {
    testWidgets('le filtre s\'inscrit ; F5 le restitue ; « En cours » est '
        'l\'adresse nue', (tester) async {
      await wide(tester);
      late GoRouter router;
      Uri address() => router.routeInformationProvider.value.uri;
      const screen = PayrollAdvancesLocation(child: PayrollAdvancesScreen());
      await pumpPayrollScreen(
        tester,
        snapshot: snapshot(),
        location: '/home/paie-avances',
        child: screen,
        onRouter: (r) => router = r,
      );
      await tester.pumpAndSettle();
      expect(address().toString(), '/home/paie-avances');

      await tester.tap(find.textContaining('Soldées').first);
      await tester.pumpAndSettle();
      expect(address().toString(), '/home/paie-avances?filtre=settled');

      final reopened = await pumpPayrollScreen(
        tester,
        snapshot: snapshot(),
        location: address().toString(),
        child: screen,
        onRouter: (r) => router = r,
      );
      await tester.pumpAndSettle();
      expect(reopened.cubit.state.advanceFilter, PayrollAdvanceFilter.settled);
    });
  });

  group('les raccourcis', () {
    testWidgets('Ctrl+N ouvre « Nouvelle avance »', (tester) async {
      await wide(tester);
      await pumpPayrollScreen(
        tester,
        snapshot: snapshot(),
        child: const PayrollAdvancesScreen(),
      );
      await tester.pumpAndSettle();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(find.byType(PayrollAdvanceDialog), findsOneWidget);
    });

    testWidgets('F5 sur la configuration tire les flux, sans recharger', (
      tester,
    ) async {
      await wide(tester);
      final config = PayrollConfigHarness();
      await config.cubit.loadHistory();
      addTearDown(config.cubit.close);
      final pumped = await pumpPayrollScreen(
        tester,
        snapshot: snapshot(),
        child: BlocProvider.value(
          value: config.cubit,
          child: const PayrollConfigRefresh(child: PayrollSettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      clearInteractions(pumped.signals);
      clearInteractions(config.history);

      final handled = await tester.sendKeyEvent(LogicalKeyboardKey.f5);
      await tester.pumpAndSettle();

      expect(handled, isTrue);
      verify(() => pumped.signals.pull()).called(1);
      // Le socle, qui porte le barème, et l'historique se relisent aussi.
      expect(config.rereads, 1);
      verify(config.history.versions).called(1);
    });
  });
}

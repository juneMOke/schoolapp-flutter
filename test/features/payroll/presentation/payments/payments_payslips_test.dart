import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_deduction.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_gesture.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_deduction_repository.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_payslips_popin.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

import '../../../../test_helpers/reference_formats.dart';
import '../../domain/payments/payment_builders.dart';
import '../../payroll_builders.dart';
import 'payments_harness.dart';

class _MockDeductions extends Mock implements PayrollDeductionRepository {}

StaffMember _agent(String id, String last, String first, {String? phone}) =>
    StaffMember(
      id: id,
      lastName: last,
      firstName: first,
      phoneNumber: phone,
      category: StaffCategory.administrative,
      syncState: RecordSyncState.synced,
    );

/// Août verrouillé : Marthe a un numéro complet, Béatrice n'en a pas.
PayrollSnapshot _locked({
  bool opened = false,
  List<PayrollGesture>? gestures,
}) => snapshotOf(
  members: [
    _agent('m-1', 'NGOYI', 'Marthe', phone: '+243812345678'),
    _agent('m-2', 'NSIMBA', 'Béatrice'),
  ],
  gestures: gestures ?? const [],
  shareTraces: {
    if (opened)
      PayrollSnapshot.traceKey(aug, 'm-1'): const {
        PayrollShareChannel.whatsapp: '2026-09-05T08:00:00.000Z',
      },
  },
);

PayrollSnapshot _draft(PayrollDeductionEntry entry) => snapshotOf(
  members: [_agent('m-1', 'NGOYI', 'Marthe')],
  contracts: {
    'm-1': [contract('m-1', amount: 30000)],
  },
  months: const {aug: PayrollStatus.draft},
  schoolYears: const [(start: '2025-09-01', end: '2027-07-02')],
  deductionTypes: const [
    PayrollDeductionType(id: 'a', label: 'Cartes', sortOrder: 10),
  ],
  deductions: {
    aug: {
      'm-1': [entry],
    },
  },
);

PayrollDeductionEntry _entry({
  String currency = 'USD',
  RecordSyncState state = RecordSyncState.synced,
}) => PayrollDeductionEntry(
  staffMemberId: 'm-1',
  deductionTypeId: 'a',
  amountInCents: 500,
  currency: currency,
  syncState: state,
  syncErrorCode: state == RecordSyncState.failed
      ? 'DEDUCTION_TYPE_TOMBSTONED'
      : null,
);

void main() {
  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  final launched = <String>[];
  var opens = true;

  setUpAll(() {
    PaymentsBench.registerFallbacks();
    registerFallbackValue(PayrollShareChannel.whatsapp);
    registerFallbackValue(_entry());
  });

  setUp(() {
    launched.clear();
    opens = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'launch') {
            launched.add((call.arguments as Map)['url'] as String);
          }
          return opens;
        });
  });

  Future<PaymentsBench> onAugust(
    WidgetTester tester,
    PayrollSnapshot snapshot, {
    PayrollDeductionRepository? deductions,
    Size size = const Size(1280, 800),
    double textScale = 1,
  }) async {
    final bench = PaymentsBench(snapshot: snapshot, deductions: deductions);
    when(
      () => bench.payrolls.recordShare(any(), any(), any()),
    ).thenAnswer((_) async => const Right(unit));
    await bench.pump(tester, size: size, textScale: textScale);
    bench.cubit.setMonth(aug);
    await PaymentsBench.settle(tester);
    return bench;
  }

  Future<void> openPopin(WidgetTester tester) async {
    final button = find.text('Envoyer les bulletins');
    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
    await PaymentsBench.settle(tester);
  }

  testWidgets('un mois verrouillé : WhatsApp s ouvre sur l agent, message '
      'écrit, et la trace est gardée', (tester) async {
    final bench = await onAugust(tester, _locked());
    await openPopin(tester);

    expect(find.byType(PaymentPayslipsPopin), findsOneWidget);
    expect(find.text('0 sur 2 déjà ouverts dans WhatsApp'), findsOneWidget);

    await tester.tap(find.text('Envoyer par WhatsApp').first);
    await PaymentsBench.settle(tester);

    final uri = Uri.parse(launched.single);
    expect(uri.path, '/243812345678');
    expect(uri.queryParameters['text'], contains('Marthe'));
    verify(
      () =>
          bench.payrolls.recordShare(aug, 'm-1', PayrollShareChannel.whatsapp),
    ).called(1);
    // La fenêtre reste ouverte pour l'agent suivant.
    expect(find.byType(PaymentPayslipsPopin), findsOneWidget);
  });

  testWidgets('sans numéro complet, rien à envoyer, et on le dit', (
    tester,
  ) async {
    await onAugust(tester, _locked());
    await openPopin(tester);

    final buttons = tester
        .widgetList<KubaButton>(
          find.descendant(
            of: find.byType(PaymentPayslipsPopin),
            matching: find.widgetWithText(KubaButton, 'Envoyer par WhatsApp'),
          ),
        )
        .toList();
    expect(buttons.map((b) => b.onPressed == null), [false, true]);
  });

  testWidgets('déjà ouvert : la date, et « Renvoyer »', (tester) async {
    await onAugust(tester, _locked(opened: true));
    await openPopin(tester);

    expect(find.text('1 sur 2 déjà ouverts dans WhatsApp'), findsOneWidget);
    expect(find.text('Renvoyer par WhatsApp'), findsOneWidget);
    expect(find.textContaining('Ouvert dans WhatsApp le'), findsOneWidget);
  });

  testWidgets('WhatsApp ne s ouvre pas : on le dit, sans trace', (
    tester,
  ) async {
    opens = false;
    final bench = await onAugust(tester, _locked());
    await openPopin(tester);
    await tester.tap(find.text('Envoyer par WhatsApp').first);
    await PaymentsBench.settle(tester);

    expect(
      find.text("WhatsApp n'a pas pu s'ouvrir sur ce poste."),
      findsOneWidget,
    );
    verifyNever(() => bench.payrolls.recordShare(any(), any(), any()));
  });

  testWidgets('un mois pas encore verrouillé n a pas de bulletin à envoyer', (
    tester,
  ) async {
    await onAugust(tester, _draft(_entry()));
    expect(find.text('Envoyer les bulletins'), findsNothing);
  });

  testAtReferenceFormats('la fenêtre d envoi tient', (tester, format) async {
    final bench = PaymentsBench(snapshot: _locked(opened: true));
    await bench.pump(tester, size: format.size, textScale: format.textScale);
    bench.cubit.setMonth(aug);
    await PaymentsBench.settle(tester);
    await openPopin(tester);
    expect(find.byType(PaymentPayslipsPopin), findsOneWidget);
  });

  group('ce que le mois choisi a à dire', () {
    testWidgets('une retenue dans une autre devise : agent et rubrique', (
      tester,
    ) async {
      await onAugust(tester, _draft(_entry(currency: 'CDF')));
      expect(find.textContaining('Ressaisissez le montant'), findsOneWidget);
      expect(find.textContaining('(Cartes)'), findsOneWidget);
    });

    testWidgets('une retenue refusée se lit, et « J ai lu » l efface', (
      tester,
    ) async {
      final deductions = _MockDeductions();
      when(
        () => deductions.dismissEntry(any(), any()),
      ).thenAnswer((_) async => const Right(unit));
      await onAugust(
        tester,
        _draft(_entry(state: RecordSyncState.failed)),
        deductions: deductions,
      );
      expect(
        find.textContaining('Retenues retirées du calcul'),
        findsOneWidget,
      );

      await tester.tap(find.text("J'ai lu"));
      await PaymentsBench.settle(tester);
      verify(() => deductions.dismissEntry(aug, any())).called(1);
    });

    testWidgets('une réouverture refusée par le serveur', (tester) async {
      await onAugust(
        tester,
        _locked(
          gestures: const [
            PayrollGesture(
              id: 'g-1',
              month: aug,
              kind: PayrollGestureKind.reopen,
              recordedAt: '2026-09-05T08:00:00Z',
              syncState: RecordSyncState.failed,
              syncErrorCode: 'PAYROLL_HAS_DISBURSEMENTS',
            ),
          ],
        ),
      );
      expect(
        find.textContaining('Le serveur a refusé le geste'),
        findsOneWidget,
      );
    });
  });
}

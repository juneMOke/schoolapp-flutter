import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_payment_request.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/payment/expense_pay_dialog.dart';

import 'expense_v2_harness.dart';

final _day = DateTime(2026, 9, 25);
final _expense = Expense(
  id: 'e1',
  number: 'DEP-9103',
  slipNumber: 'BS-2026-0283',
  typeId: 'four',
  title: 'Cahiers et craies',
  amountInCents: 8000,
  currency: 'USD',
  status: ExpenseStatus.approved,
  expenseDate: _day,
  decidedAt: _day,
  decidedByName: 'Moke Junior',
  supplier: 'Librairie Saint-Paul',
  clientUpdatedAt: _day,
);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadExpenseFonts();
  });

  Future<ExpensePaymentRequest? Function()> open(
    WidgetTester tester, {
    Future<int?>? balance,
    List<String> months = const [],
    Size size = const Size(1148, 1200),
    double scale = 1,
    Future<bool> Function(ExpensePaymentRequest request)? onConfirm,
  }) => pumpExpenseDialog<ExpensePaymentRequest>(
    tester,
    (context) => ExpensePayDialog.show(
      context,
      ExpensePayDialog(
        expense: _expense,
        typeLabel: 'Fournitures scolaires',
        cashBalance: balance ?? Future.value(),
        monthLabel: (m) => m,
        advanceMonths: months,
        captureInvoice: (_) async => null,
        onConfirm: onConfirm,
      ),
    ),
    size: size,
    scale: scale,
  );

  final confirm = find.text('Constater le paiement').last;

  for (final MapEntry(key: name, value: size) in kExpenseFormats.entries) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('tient sur $name, texte ×$scale', (tester) async {
        await open(
          tester,
          balance: Future.value(3000),
          months: ['2026-09', '2026-10'],
          size: size,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        if (name == 'telephone') await shootExpense(tester, 'payer-tel-$scale');
      });
    }
  }

  testWidgets('solde inconnu : rien n’est dit insuffisant', (tester) async {
    final result = await open(tester);
    expect(find.text('Fonds insuffisants'), findsNothing);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(result()!.choice.source, ExpenseFundingSource.cash);
    expect(result()!.choice.insufficientFundsReason, isNull);
  });

  testWidgets('il manque de l’argent : case et motif exigés', (tester) async {
    final result = await open(tester, balance: Future.value(3000));
    expect(find.text('Fonds insuffisants'), findsOneWidget);
    await shootExpense(tester, 'payer-insuffisant');
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(result(), isNull);
    await tester.tap(find.text('Payer quand même'));
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(result(), isNull, reason: 'sans motif');
    await tester.enterText(find.byType(TextField), 'Apport en cours');
    await tester.pump();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(result()!.choice.insufficientFundsReason, 'Apport en cours');
  });

  testWidgets('une autre source ne manque de rien et part sans motif', (
    tester,
  ) async {
    final result = await open(tester, balance: Future.value(3000));
    await tester.tap(find.text('Banque'));
    await tester.pumpAndSettle();
    expect(find.text('Fonds insuffisants'), findsNothing);
    await shootExpense(tester, 'payer-banque');
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(result()!.choice.source, ExpenseFundingSource.bank);
    expect(result()!.choice.insufficientFundsReason, isNull);
  });

  testWidgets('le solde arrivé après coup se lit sans fermer la fenêtre', (
    tester,
  ) async {
    final late_ = Completer<int?>();
    await open(tester, balance: late_.future);
    expect(find.text('Fonds insuffisants'), findsNothing);
    late_.complete(100);
    await tester.pumpAndSettle();
    expect(find.text('Fonds insuffisants'), findsOneWidget);
  });

  testWidgets('avance en espèces : signature exigée', (tester) async {
    final result = await open(tester, months: ['2026-10']);
    await tester.tap(confirm, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(result(), isNull);
    await tester.tap(find.text("L'agent a signé la reconnaissance de dette"));
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(result()!.advance!.firstMonth, '2026-10');
    expect(result()!.advance!.debtAcknowledged, isTrue);
  });

  testWidgets('payée : le tampon, puis la popin rend sa demande', (
    tester,
  ) async {
    var written = 0;
    final result = await open(
      tester,
      onConfirm: (_) async {
        written++;
        return true;
      },
    );
    await tester.tap(confirm);
    await tester.pump();
    await tester.pump();
    expect(find.byType(EtConfirmOverlay), findsOneWidget);
    expect(result(), isNull);
    await tester.pump(AppMotion.confirm);
    await tester.pumpAndSettle();
    expect(find.byType(ExpensePayDialog), findsNothing);
    expect(result(), isNotNull);
    expect(written, 1);
  });

  testWidgets('écriture refusée : pas de tampon, la popin se ferme', (
    tester,
  ) async {
    final result = await open(tester, onConfirm: (_) async => false);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.byType(EtConfirmOverlay), findsNothing);
    expect(result(), isNotNull);
  });
}

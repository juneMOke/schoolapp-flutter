import 'dart:async';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_staff_advance.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_money.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_declaration_support.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_detail_outcome.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_sheet_support.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet.dart';

import 'expense_v2_harness.dart';

const _type = ExpenseType(
  id: 'four',
  code: 'SUPPLIES',
  label: 'Fournitures scolaires',
  shortLabel: 'Fournitures',
  icon: 'book-marked',
  colorHex: '#1B4D6B',
  softColorHex: '#E3E9ED',
  defaultCurrency: 'CDF',
  sortOrder: 0,
  active: true,
);

Expense _expense(
  ExpenseStatus status, {
  ExpenseMode mode = ExpenseMode.authorization,
  ExpenseVisaStatus? visa,
  String? slip = 'BS-2026-0283',
}) {
  final day = DateTime(2026, 9, 25);
  return Expense(
    id: 'e1',
    number: 'DEP-9103',
    slipNumber: slip,
    typeId: 'four',
    title: 'Cahiers et craies — 2e trimestre',
    description: 'Pour les six classes du primaire.',
    amountInCents: 8000,
    currency: 'USD',
    status: status,
    expenseDate: day,
    submittedAt: day,
    paidOn: status == ExpenseStatus.paid ? day : null,
    decidedAt: status == ExpenseStatus.pending ? null : day,
    decidedByName: 'Moke Junior',
    decisionReason: status == ExpenseStatus.refused
        ? 'Devis manquant : joindre au moins deux offres.'
        : null,
    supplier: 'Librairie Saint-Paul',
    recordedByName: 'Ilunga Céline',
    recordedById: 'u1',
    clientUpdatedAt: day,
    mode: mode,
    visaStatus: visa,
  );
}

ExpenseSheet _sheet(
  Expense expense, {
  List<ExpenseAttachment> files = const [],
  bool online = true,
  bool refusing = false,
  ExpenseDeclarationSupport? declaration,
  Future<bool> Function(ExpenseGesture gesture, String note)? onDecide,
}) => ExpenseSheet(
  expense: expense,
  type: _type,
  reader: const ExpenseUsdReader(null),
  thread: const [],
  accountId: 'u2',
  onComment: (_) async => (sent: true, thread: null),
  startRefusing: refusing,
  onDecide: onDecide,
  declaration: declaration,
  support: ExpenseSheetSupport(
    online: online,
    attachments: (_) async => files,
    openAttachment: (_, _) async => const Right(null),
    attach: (_, _, _) async => true,
    slip: (_) async => throw UnimplementedError(),
  ),
);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadExpenseFonts();
  });

  Future<ExpenseDetailOutcome? Function()> open(
    WidgetTester tester,
    ExpenseSheet sheet, {
    Size size = const Size(1148, 1500),
    double scale = 1,
  }) => pumpExpenseDialog<ExpenseDetailOutcome>(
    tester,
    (context) => ExpenseSheet.show(context, sheet),
    size: size,
    scale: scale,
  );

  for (final MapEntry(key: name, value: size) in kExpenseFormats.entries) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('tient sur $name, texte ×$scale', (tester) async {
        await open(
          tester,
          _sheet(_expense(ExpenseStatus.pending), refusing: true),
          size: size,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        if (name == 'telephone') await shootExpense(tester, 'fiche-tel-$scale');
      });
    }
  }

  final cases = {
    'attente': _expense(ExpenseStatus.pending),
    'approuvee': _expense(ExpenseStatus.approved),
    'payee': _expense(ExpenseStatus.paid),
    'refusee': _expense(ExpenseStatus.refused),
    'sans-numero': _expense(ExpenseStatus.pending, slip: null),
    'declaration': _expense(
      ExpenseStatus.paid,
      mode: ExpenseMode.declaration,
      visa: ExpenseVisaStatus.pending,
    ),
  };
  for (final MapEntry(key: name, value: expense) in cases.entries) {
    testWidgets('état $name', (tester) async {
      await open(tester, _sheet(expense));
      expect(tester.takeException(), isNull);
      await shootExpense(tester, 'fiche-$name');
    });
  }

  testWidgets('refuser exige son motif, puis le rend', (tester) async {
    final result = await open(
      tester,
      _sheet(_expense(ExpenseStatus.pending), refusing: true),
    );
    await shootExpense(tester, 'fiche-refus');
    await tester.tap(find.text('Confirmer le refus'));
    await tester.pumpAndSettle();
    expect(find.text('Le motif est obligatoire.'), findsOneWidget);
    expect(result(), isNull);
    await tester.enterText(find.byType(TextField).first, 'Montant à revoir');
    await tester.pump();
    await tester.tap(find.text('Confirmer le refus'));
    await tester.pumpAndSettle();
    final outcome = result()! as ExpenseDetailGesture;
    expect(outcome.gesture, ExpenseGesture.refuse);
    expect(outcome.note, 'Montant à revoir');
  });

  testWidgets('hors ligne : décider est désactivé, payer reste possible', (
    tester,
  ) async {
    final result = await open(
      tester,
      _sheet(_expense(ExpenseStatus.pending), online: false),
    );
    await tester.tap(find.text('Approuver'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(result(), isNull);
    expect(find.byType(ExpenseSheet), findsOneWidget);

    final paid = await open(
      tester,
      _sheet(_expense(ExpenseStatus.approved), online: false),
    );
    await tester.tap(find.text('Constater le paiement'));
    await tester.pumpAndSettle();
    expect((paid()! as ExpenseDetailGesture).gesture, ExpenseGesture.pay);
  });

  testWidgets('viser attend la photo du bon', (tester) async {
    final result = await open(
      tester,
      _sheet(
        _expense(
          ExpenseStatus.paid,
          mode: ExpenseMode.declaration,
          visa: ExpenseVisaStatus.pending,
        ),
        declaration: ExpenseDeclarationSupport(
          loadVoucher: (_) async => const Right(null),
          canCancel: (_) async => true,
          canRedeclare: false,
        ),
      ),
    );
    await tester.tap(find.text('Viser'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(result(), isNull);
  });

  testWidgets('sans numéro, pas d’impression ; payée, pas de suppression', (
    tester,
  ) async {
    await open(tester, _sheet(cases['sans-numero']!));
    expect(find.text('Imprimer'), findsNothing);
    await open(tester, _sheet(cases['payee']!));
    expect(find.text('Imprimer'), findsOneWidget);
    expect(find.text('Supprimer'), findsNothing);
  });

  testWidgets('approuver attend le serveur, puis tamponne et ferme', (
    tester,
  ) async {
    final answer = Completer<bool>();
    ExpenseGesture? asked;
    await open(
      tester,
      _sheet(
        _expense(ExpenseStatus.pending),
        onDecide: (gesture, _) {
          asked = gesture;
          return answer.future;
        },
      ),
    );
    await tester.tap(find.text('Approuver'));
    await tester.pump();
    expect(asked, ExpenseGesture.approve);
    expect(find.byType(EtConfirmOverlay), findsNothing);
    answer.complete(true);
    await tester.pump();
    await tester.pump();
    expect(find.byType(EtConfirmOverlay), findsOneWidget);
    await tester.pump(AppMotion.confirm);
    await tester.pumpAndSettle();
    expect(find.byType(ExpenseSheet), findsNothing);
  });

  testWidgets('décision refusée par le serveur : fermée sans tampon', (
    tester,
  ) async {
    await open(
      tester,
      _sheet(_expense(ExpenseStatus.pending), onDecide: (_, _) async => false),
    );
    await tester.tap(find.text('Approuver'));
    await tester.pumpAndSettle();
    expect(find.byType(EtConfirmOverlay), findsNothing);
    expect(find.byType(ExpenseSheet), findsNothing);
  });

  testWidgets('une avance montre sa nature, son motif et sa retenue', (
    tester,
  ) async {
    await open(
      tester,
      _sheet(
        Expense(
          id: 'a1',
          typeId: 't1',
          title: 'Avance',
          amountInCents: 5000,
          currency: 'USD',
          status: ExpenseStatus.pending,
          expenseDate: DateTime(2026, 9, 3),
          clientUpdatedAt: DateTime.utc(2026, 9, 3),
          staffAdvance: const ExpenseStaffAdvance(
            staffMemberId: 's1',
            kind: ExpenseStaffAdvanceKind.loan,
            installments: 3,
            reason: 'MEDICAL',
            firstMonth: '2026-10',
          ),
        ),
      ),
    );
    expect(find.text('Prêt, retenu en 3 fois'), findsOneWidget);
    expect(find.textContaining('octobre 2026'), findsOneWidget);
  });
}

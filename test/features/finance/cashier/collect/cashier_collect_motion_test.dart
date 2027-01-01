import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/motion/et_shine.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/collect_receipt_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_done_view.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'cashier_collect_harness.dart';

const numbered = PaymentReceiptReference(
  number: 'FA-2026-0949',
  status: PaymentReceiptStatus.book,
);

void main() {
  const wide = Size(1280, 1600);
  final submit = find.byIcon(Icons.check_circle_outline);

  testWidgets('le bouton brille quand il peut partir, pas avant', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(
      t,
      window: wide,
      preset: const CollectNothing(),
      animations: true,
    );
    expect(t.widget<EtShine>(find.byType(EtShine)).enabled, isFalse);
    await t.tap(find.text('Tout cocher').first);
    await t.pumpAndSettle();
    expect(t.widget<EtShine>(find.byType(EtShine)).enabled, isTrue);
  });

  testWidgets('M9 : le curseur glisse vers les francs', (t) async {
    final h = CollectHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: wide, animations: true);
    final cursor = find.byType(AnimatedAlign).first;
    double x() => t
        .getTopLeft(
          find
              .descendant(
                of: cursor,
                matching: find.byType(FractionallySizedBox),
              )
              .first,
        )
        .dx;
    final from = x();
    await t.tap(find.textContaining('FC · Francs').first);
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    final mid = x();
    await t.pumpAndSettle();
    expect(mid, greaterThan(from));
    expect(mid, lessThan(x()));
  });

  testWidgets('M10 : tampon avec le reçu, puis la page de fin', (t) async {
    final h = CollectHarness()..receipts.answer = numbered;
    addTearDown(h.dispose);
    await h.pump(t, window: wide, animations: true);
    await t.tap(submit);
    await t.pumpAndSettle();
    await t.tap(
      find.widgetWithIcon(FilledButton, Icons.check_circle_outline).last,
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byType(EtConfirmOverlay), findsOneWidget);
    expect(find.textContaining('reçu FA-2026-0949'), findsOneWidget);
    expect(h.recorder.records, hasLength(1));
    // Échap ne referme rien pendant le tampon.
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(EtConfirmOverlay), findsOneWidget);
  });

  group('page de fin', () {
    Future<List<String>> pump(
      WidgetTester t, {
      required Size window,
      double scale = 1,
      PaymentReceiptReference receipt = numbered,
      FakeReceipts? receipts,
    }) async {
      final opened = <String>[];
      final fake = receipts ?? (FakeReceipts()..answer = receipt);
      final cubit = CollectReceiptCubit(fake);
      await cubit.read('pay-1');
      addTearDown(cubit.close);
      await t.binding.setSurfaceSize(window);
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: MediaQuery(
            data: MediaQueryData(
              size: window,
              textScaler: TextScaler.linear(scale),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: BlocProvider.value(
                  value: cubit,
                  child: CollectDoneView(
                    payment: (
                      paymentId: 'pay-1',
                      studentId: 's1',
                      academicYearId: 'ay',
                      amounts: MoneyBag.of(const [
                        Money(4000, 'USD'),
                        Money(22800000, 'CDF'),
                      ]),
                      at: DateTime.utc(2026, 9, 5, 9),
                    ),
                    onBack: () {},
                    openTicket: (id) async => opened.add(id),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return opened;
    }

    testWidgets('l’aperçu du ticket s’ouvre seul à 520 ms, une fois', (
      t,
    ) async {
      final opened = await pump(t, window: wide);
      await t.pump(const Duration(milliseconds: 500));
      expect(opened, isEmpty);
      await t.pump(const Duration(milliseconds: 40));
      expect(opened, ['pay-1']);
      await t.pump(const Duration(seconds: 15));
      expect(opened, hasLength(1));
      expect(find.textContaining('FA-2026-0949'), findsOneWidget);
    });

    testWidgets('sans numéro il attend, et s’ouvre quand il descend', (
      t,
    ) async {
      final receipts = FakeReceipts();
      final opened = await pump(t, window: wide, receipts: receipts);
      await t.pump(const Duration(seconds: 2));
      expect(opened, isEmpty);
      expect(find.textContaining('en attente de numéro'), findsOneWidget);
      receipts.answer = numbered;
      await t.pump(const Duration(seconds: 2));
      await t.pump();
      expect(opened, ['pay-1']);
      expect(find.textContaining('FA-2026-0949'), findsOneWidget);
      await t.pump(const Duration(seconds: 15));
    });

    for (final (size, scale) in [
      (const Size(360, 740), 1.3),
      (const Size(600, 900), 1.3),
      (const Size(1280, 800), 1.0),
    ]) {
      testWidgets('format ${size.width.toInt()} : sans débordement', (t) async {
        await pump(t, window: size, scale: scale);
        await t.pump(const Duration(seconds: 15));
        expect(t.takeException(), isNull);
        for (final b in find.byType(FilledButton).evaluate()) {
          expect(b.size!.height, greaterThanOrEqualTo(48));
        }
      });
    }
  });

  for (final (size, scale) in [
    (const Size(360, 740), 1.3),
    (const Size(740, 360), 1.0),
    (const Size(800, 1280), 1.3),
  ]) {
    testWidgets('popins ${size.width.toInt()}×${size.height.toInt()}', (
      t,
    ) async {
      final h = CollectHarness();
      addTearDown(h.dispose);
      await h.pump(t, window: size, textScale: scale);
      await t.tap(find.byTooltip('Fermer l’encaissement'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.tap(find.text('Continuer l’encaissement'));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        submit,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      await t.tap(submit);
      await t.pumpAndSettle();
      expect(find.text('Confirmer l’encaissement'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}

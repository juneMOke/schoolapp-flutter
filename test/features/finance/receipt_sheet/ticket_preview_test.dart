import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_layout.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/provisional_ticket_labels.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/show_ticket_preview.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_paper.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_window.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_modal_host.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

TicketReceiptModel _ticket({
  TicketPrintMention? mention = TicketPrintMention.original,
  bool balance = true,
}) => TicketReceiptModel(
  schoolName: 'Complexe scolaire Eteelo',
  studentFullName: 'BANZA TSHIALA Patrick',
  reference: 'FA-2026-0049',
  isProvisional: false,
  paidAt: DateTime(2026, 9, 5, 10, 19),
  tenders: const [
    TicketTenderLine(
      amountInCents: 2400000,
      currency: 'CDF',
      pivotCurrency: 'CDF',
    ),
  ],
  allocations: const [
    TicketAllocationLine(
      label: 'Inscription',
      amountInCents: 2400000,
      currency: 'CDF',
    ),
  ],
  remainingBalance: balance ? MoneyBag.of(const [Money(4600000, 'CDF')]) : null,
  remainingByCharge: balance
      ? const [
          TicketAllocationLine(
            label: 'Inscription',
            amountInCents: 4600000,
            currency: 'CDF',
          ),
        ]
      : const [],
  printMention: mention,
  labels: provisionalTicketLabels(AppLocalizationsFr()),
);

typedef _Printed = ({
  TicketReceiptModel model,
  int copies,
  TicketPaperFormat format,
});

void main() {
  late List<_Printed> printed;
  Completer<void>? gate;

  setUp(() {
    printed = [];
    gate = null;
  });

  Future<void> open(
    WidgetTester tester, {
    TicketReceiptModel? model,
    Size size = const Size(1280, 800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showTicketPreview(
                context,
                TicketPreviewRequest(
                  model: model ?? _ticket(),
                  logoBand: null,
                  cutNotice: 'À découper',
                  initialCopies: 1,
                  print:
                      ({
                        required model,
                        required copies,
                        required format,
                      }) async {
                        printed.add((
                          model: model,
                          copies: copies,
                          format: format,
                        ));
                        await gate?.future;
                      },
                ),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
  }

  testWidgets('le papier montré porte exactement les lignes imprimées', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Reçu de paiement'), findsOneWidget);
    expect(find.text('Original'), findsOneWidget);
    expect(find.text('N° FA-2026-0049 · BANZA TSHIALA Patrick'), findsOne);
    expect(
      tester.widget<TicketPaper>(find.byType(TicketPaper)).lines,
      TicketTextLayout.renderRich(
        _ticket().withContent(balance: true, history: true),
      ),
    );
  });

  testWidgets(
    'sans réglage, le ticket part avec le reste et les derniers paiements',
    (tester) async {
      await open(tester);
      await tester.tap(find.text('Imprimer'));
      await tester.pumpAndSettle();
      expect(
        printed.single.model,
        _ticket().withContent(balance: true, history: true),
      );
      expect(printed.single.copies, 1);
      expect(printed.single.format, TicketPaperFormat.roll);
      // Le papier est parti : la fenêtre s'efface.
      expect(find.byType(TicketPreviewWindow), findsNothing);
    },
  );

  testWidgets('format, exemplaires et contenu partent à l impression', (
    tester,
  ) async {
    await open(tester);
    final balance = _ticket().labels.balanceLabel;
    final history = _ticket().labels.historyLabel;
    expect(find.text(balance), findsOneWidget);
    // Les deux options sont allumées au départ ; éteintes, elles s'effacent.
    expect(find.text(history), findsOneWidget);
    await tester.tap(find.text('Derniers paiements'));
    await tester.pumpAndSettle();
    expect(find.text(history), findsNothing);
    await tester.tap(find.text('Derniers paiements'));
    await tester.pumpAndSettle();
    expect(find.text(history), findsOneWidget);

    await tester.tap(find.text('Reste à payer'));
    await tester.tap(find.text('Page A4'));
    await tester.tap(find.byTooltip('Un exemplaire de plus'));
    await tester.pumpAndSettle();
    expect(find.text(balance), findsNothing);
    expect(find.text(history), findsOneWidget);
    expect(find.byType(TicketSheetPaper), findsOneWidget);
    expect(find.text('identiques'), findsOneWidget);

    await tester.tap(find.text('Imprimer'));
    await tester.pumpAndSettle();
    expect(printed.single.copies, 2);
    expect(printed.single.format, TicketPaperFormat.sheet);
    expect(
      printed.single.model,
      _ticket().withContent(balance: false, history: true),
    );
  });

  testWidgets('un bloc absent du ticket n a pas d interrupteur', (
    tester,
  ) async {
    await open(tester, model: _ticket(balance: false));
    expect(find.text('Reste à payer'), findsNothing);
    expect(find.text('Derniers paiements'), findsOneWidget);
  });

  testWidgets('un nouveau tirage est annoncé DUPLICATA', (tester) async {
    await open(tester, model: _ticket(mention: TicketPrintMention.duplicate));
    expect(find.text('Duplicata'), findsOneWidget);
    expect(find.textContaining('portera DUPLICATA'), findsOneWidget);
  });

  testWidgets('zoom : le papier grandit, « Ajuster » le ramène', (
    tester,
  ) async {
    await open(tester);
    double width() => tester.getSize(find.byType(TicketPaper)).width;
    final base = width();
    await tester.tap(find.byTooltip('Agrandir'));
    await tester.pumpAndSettle();
    expect(width(), closeTo(base * 1.25, 0.1));
    await tester.tap(find.text('Ajuster'));
    await tester.pumpAndSettle();
    expect(width(), base);
  });

  testWidgets('un seul papier pour deux appuis, et rien ne casse si la '
      'fenêtre se ferme pendant l envoi', (tester) async {
    gate = Completer<void>();
    await open(tester);
    await tester.tap(find.text('Imprimer'));
    await tester.pump();
    expect(find.text('Impression…'), findsOneWidget);
    await tester.tap(find.text('Impression…'), warnIfMissed: false);
    await tester.pump();
    expect(printed, hasLength(1));
    // Toucher à côté ferme toujours la fenêtre.
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TicketPreviewWindow), findsNothing);
    gate!.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('go'), findsOneWidget);
  });

  testWidgets('un message posé après la fermeture passe à la page', (
    tester,
  ) async {
    late ScaffoldMessengerState inner;
    Widget app({required bool open}) => MaterialApp(
      home: Scaffold(
        body: open
            ? ReceiptModalHost(
                child: Builder(
                  builder: (context) {
                    inner = ScaffoldMessenger.of(context);
                    return const SizedBox();
                  },
                ),
              )
            : const SizedBox(),
      ),
    );
    await tester.pumpWidget(app(open: true));
    await tester.pumpWidget(app(open: false));
    inner.showSnackBar(const SnackBar(content: Text('Bluetooth éteint')));
    await tester.pump();
    expect(find.text('Bluetooth éteint'), findsOneWidget);
  });

  for (final size in const [
    Size(360, 740),
    Size(740, 360),
    Size(600, 960),
    Size(800, 1280),
    Size(1280, 800),
    Size(1920, 1080),
  ]) {
    testWidgets('${size.width} × ${size.height}, texte ×1,3', (tester) async {
      final handle = tester.ensureSemantics();
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, size: size);
      if (size.width < 760) {
        await tester.tap(find.text('Options'));
        await tester.pumpAndSettle();
        expect(find.text('Page A4'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  }
}

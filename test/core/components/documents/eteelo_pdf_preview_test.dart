import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:printing/printing.dart';
import 'package:printing/src/interface.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_pdf_preview.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un PNG transparent de 1×1.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6'
  'kgAAAABJRU5ErkJggg==',
);

void main() {
  late PrintingPlatform original;
  late _FakePrinting printing;

  setUp(() {
    original = PrintingPlatform.instance;
    PrintingPlatform.instance = printing = _FakePrinting();
  });
  tearDown(() => PrintingPlatform.instance = original);

  Future<void> pump(WidgetTester tester, {required bool open}) =>
      tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: open
                ? EteeloPdfPreview(bytes: Uint8List(1))
                : const SizedBox.shrink(),
          ),
        ),
      );

  /// Au-delà du délai (300 ms) avant un rendu.
  Future<void> settleRaster(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
  }

  testWidgets('les pages s\'affichent', (tester) async {
    await pump(tester, open: true);
    await settleRaster(tester);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('fermé pendant un second rendu : aucune erreur', (tester) async {
    await pump(tester, open: true);
    await settleRaster(tester);
    expect(find.byType(Image), findsOneWidget);

    // Un second rendu (fenêtre redimensionnée) reste en vol.
    final gate = printing.gate = Completer<void>();
    await pump(tester, open: true);
    await settleRaster(tester);
    expect(printing.pending, 1);

    await pump(tester, open: false);
    gate.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

class _FakePrinting extends PrintingPlatform {
  Completer<void>? gate;
  int pending = 0;

  @override
  Future<PrintingInfo> info() async => const PrintingInfo(canRaster: true);

  @override
  Stream<PdfRaster> raster(
    Uint8List document,
    List<int>? pages,
    double dpi,
  ) async* {
    yield _Page(this);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Page extends PdfRaster {
  _Page(this.printing) : super(1, 1, Uint8List(4));

  final _FakePrinting printing;

  @override
  Future<Uint8List> toPng() async {
    final gate = printing.gate;
    if (gate != null) {
      printing.pending++;
      await gate.future;
    }
    return _png;
  }
}

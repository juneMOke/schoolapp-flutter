import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/documents/reader/document_reader.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

final _document = PrintableDocument(
  bytes: Uint8List(4),
  fileName: 'BC-2026-0004.pdf',
  reference: 'BC-2026-0004',
);

void main() {
  Future<void> open(
    WidgetTester t, {
    Size size = const Size(1280, 800),
    double scale = 1,
    Widget? options,
    Future<void> Function()? onPrint,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDocumentReader(
                context,
                title: 'Barème de la classe',
                document: _document,
                printOptions: options,
                onPrint: onPrint,
                previewBuilder: (_, _) => const Text('pages'),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
  }

  for (final (size, scale) in [
    (const Size(360, 740), 1.0),
    (const Size(360, 740), 1.3),
    (const Size(740, 360), 1.0),
    (const Size(600, 960), 1.0),
    (const Size(800, 1280), 1.3),
    (const Size(1280, 800), 1.0),
    (const Size(1920, 1080), 1.0),
  ]) {
    testWidgets('formats : $size ×$scale', (t) async {
      await open(t, size: size, scale: scale, options: const Text('réglage'));
      expect(find.text('pages'), findsOneWidget);
      expect(find.text('BC-2026-0004'), findsOneWidget);
      expect(find.text('réglage'), findsOneWidget);
      expect(find.text('Imprimer'), findsOneWidget);
      expect(find.text('Télécharger le PDF'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('le zoom monte, descend et se rajuste', (t) async {
    await open(t);
    await t.tap(find.byTooltip('Agrandir'));
    await t.pump();
    expect(find.textContaining('125'), findsOneWidget);
    await t.tap(find.text('Ajuster'));
    await t.pump();
    expect(find.textContaining('100'), findsOneWidget);
  });

  testWidgets('pendant l impression, le zoom choisi reste', (t) async {
    final gate = Completer<void>();
    await open(t, onPrint: () => gate.future);
    await t.tap(find.byTooltip('Agrandir'));
    await t.pump();
    await t.tap(find.text('Imprimer'));
    await t.pump();
    expect(find.text('Impression…'), findsOneWidget);
    expect(find.textContaining('125'), findsOneWidget);
    gate.complete();
    await t.pumpAndSettle();
    expect(find.text('pages'), findsNothing);
  });

  testWidgets('une impression propre à l appelant referme le lecteur', (
    t,
  ) async {
    var printed = 0;
    await open(t, onPrint: () async => printed++);
    await t.tap(find.text('Imprimer'));
    await t.pumpAndSettle();
    expect(printed, 1);
    expect(find.text('pages'), findsNothing);
  });
}

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Dossier où déposer les captures ; vide : aucune.
const _shots = String.fromEnvironment('CAPTURES');

/// Les formats de référence d'un écran neuf.
const kExpenseFormats = {
  'telephone': Size(360, 740),
  'telephone-paysage': Size(740, 360),
  'tablette7': Size(600, 960),
  'tablette7-paysage': Size(960, 600),
  'tablette10': Size(800, 1280),
  'tablette10-paysage': Size(1148, 800),
  'poste': Size(1440, 900),
  'grand-poste': Size(1920, 1080),
};

final _boundary = GlobalKey();

/// Sans les polices du dépôt, une capture n'est que des blocs.
Future<void> loadExpenseFonts() async {
  Future<void> font(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      loader.addFont(
        File(path).readAsBytes().then((b) => ByteData.sublistView(b)),
      );
    }
    await loader.load();
  }

  await font('Inter', [
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/inter/Inter_18pt-$weight.ttf',
  ]);
  await font('Lora', ['assets/fonts/lora/Lora-SemiBold.ttf']);
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    await font('MaterialIcons', [
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  }
}

/// Ouvre une modale par [open] et rend ce qu'elle rendra.
Future<T? Function()> pumpExpenseDialog<T>(
  WidgetTester tester,
  Future<T?> Function(BuildContext context) open, {
  Size size = const Size(1148, 1500),
  double scale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  T? result;
  await tester.pumpWidget(
    RepaintBoundary(
      key: _boundary,
      child: MaterialApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(scale),
          ),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => result = await open(context),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('ouvrir'));
  await tester.pumpAndSettle();
  return () => result;
}

Future<void> shootExpense(WidgetTester tester, String name) async {
  if (_shots.isEmpty) return;
  final render =
      _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await render.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('$_shots/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
  });
}

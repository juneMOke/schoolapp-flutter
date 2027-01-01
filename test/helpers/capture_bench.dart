import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le dossier des captures, donné par `--dart-define=CAPTURES=<dossier>`. Sans
/// lui, [CaptureBench.shoot] n'écrit rien : le test reste un test ordinaire.
const captureFolder = String.fromEnvironment('CAPTURES');

/// Rend une page aux formats de référence et la photographie avec les vraies
/// polices, pour la comparer à sa maquette.
abstract final class CaptureBench {
  static bool _fontsLoaded = false;

  /// Les vraies polices même sans capture : un débordement mesuré avec la
  /// police de test, bien plus large, ne dit rien de l'écran.
  static bool realFonts = false;

  static Future<void> loadFonts() async {
    if (_fontsLoaded || (captureFolder.isEmpty && !realFonts)) return;
    _fontsLoaded = true;
    await _family('Inter', 'assets/fonts/inter');
    await _family('Lora', 'assets/fonts/lora');
    final sdk = File(Platform.resolvedExecutable).parent.parent.parent.parent;
    final roots = [
      ?Platform.environment['FLUTTER_ROOT'],
      sdk.path,
      '${sdk.path}/..',
    ];
    for (final root in roots) {
      final icons = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      );
      if (!icons.existsSync()) continue;
      final loader = FontLoader('MaterialIcons')
        ..addFont(icons.readAsBytes().then(ByteData.sublistView));
      return loader.load();
    }
  }

  static Future<void> _family(String name, String folder) async {
    final loader = FontLoader(name);
    // Les graisses droites seulement : l'italique brouille le choix du moteur.
    final weights = RegExp(
      r'(_18pt)?-(Regular|Medium|SemiBold|Bold|ExtraBold)\.ttf$',
    );
    final files = Directory(folder).listSync().whereType<File>().where(
      (f) => weights.hasMatch(f.path) && !RegExp('_(24|28)pt').hasMatch(f.path),
    );
    for (final file in files) {
      loader.addFont(file.readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }

  /// Monte [child] à [size], texte agrandi de [textScale], animations coupées
  /// sauf si [still] est faux. [above] enveloppe l'application : ce que les
  /// fenêtres du navigateur racine doivent lire (droits, réseau).
  static Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1440, 900),
    double textScale = 1,
    bool still = true,
    Widget Function(Widget app)? above,
  }) async {
    await tester.runAsync(loadFonts);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('capture'),
        child: (above ?? (app) => app)(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: const Locale('fr'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, page) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScale),
                disableAnimations: still,
              ),
              child: page!,
            ),
            home: child,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }

  /// Écrit `<CAPTURES>/<name>.png` ; ne fait rien sans dossier.
  static Future<void> shoot(WidgetTester tester, String name) async {
    if (captureFolder.isEmpty) return;
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('capture')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('$captureFolder/$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(data!.buffer.asUint8List());
      image.dispose();
    });
  }
}

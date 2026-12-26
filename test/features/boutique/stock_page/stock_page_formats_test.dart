import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/article_editor_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/article_sheet_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/inventory_popin.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/reception_popin.dart';

import 'stock_page_harness.dart';

/// Règle 13 : la page tient aux formats de référence, texte ×1,3 compris —
/// cartes, liste, grille lue puis saisie, mouvements et fenêtres.
void main() {
  late StockPageHarness h;
  setUp(() => h = StockPageHarness());
  tearDown(() => h.dispose());

  const formats = <String, Size>{
    '360 téléphone': Size(360, 740),
    '740 téléphone couché': Size(740, 360),
    '600 7″ portrait': Size(600, 960),
    '960 7″ paysage': Size(960, 600),
    '1280 10″ paysage': Size(1280, 800),
    '1440 poste': Size(1440, 900),
    '1920 poste': Size(1920, 1080),
  };

  Future<void> check(WidgetTester tester, Size window, double scale) async {
    final short = window.width < 760;
    await h.pump(tester, window: window, textScale: scale);
    expect(tester.takeException(), isNull, reason: 'cartes');
    await tapText(tester, 'Liste');
    expect(tester.takeException(), isNull, reason: 'liste');
    await openTab(tester, short ? 'Prix' : 'Grille des prix');
    expect(tester.takeException(), isNull, reason: 'grille');
    await tapText(tester, 'Modifier les prix');
    await tester.enterText(find.byType(EditableText).first, '11');
    await tester.pumpAndSettle();
    expect(find.text('1 prix modifié'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'saisie');
    await tapText(tester, 'Vérifier et enregistrer');
    expect(tester.takeException(), isNull, reason: 'vérification');
    await tapText(tester, 'Revenir à la grille');
    await tapText(tester, 'Quitter');
    await tapText(tester, 'Annuler les modifications');
    await openTab(tester, 'Mouvements');
    expect(tester.takeException(), isNull, reason: 'mouvements');
  }

  Future<void> popins(
    WidgetTester tester,
    Size window, {
    double scale = 1,
    double keyboard = 0,
  }) async {
    await h.pump(tester, window: window, textScale: scale, keyboard: keyboard);
    Future<void> open(String label, Type popin) async {
      await tapText(tester, label);
      expect(find.byType(popin), findsOneWidget);
      expect(tester.takeException(), isNull, reason: label);
      Navigator.of(tester.element(find.byType(popin))).pop();
      await tester.pumpAndSettle();
    }

    await open('Réception', ReceptionPopin);
    await open('Compter', InventoryPopin);
    await open('Nouvel article', ArticleEditorPopin);
    await open('Polo Lacoste', ArticleSheetPopin);
  }

  for (final e in formats.entries) {
    // Au doigt puis à la souris : les cibles n'ont pas la même taille.
    testWidgets(
      '${e.key} : rien ne déborde',
      (tester) async {
        await check(tester, e.value, 1);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.linux,
      }),
    );
    testWidgets('${e.key} : les fenêtres tiennent', (tester) async {
      await popins(tester, e.value);
    });
  }

  for (final window in const [Size(360, 740), Size(1280, 800)]) {
    testWidgets('${window.width} à ×1,3 : rien ne déborde', (tester) async {
      await check(tester, window, 1.3);
      await popins(tester, window, scale: 1.3);
    });
  }

  testWidgets('fenêtres ouvertes, clavier sorti à 360', (tester) async {
    await popins(tester, const Size(360, 740), keyboard: 296);
  });
}

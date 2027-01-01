import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_dialog.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_content.dart';

import '../fin_fees_harness.dart';

/// Règle 13 : l'écran tient aux formats de référence, texte ×1,3 compris,
/// par classe, en grille, et fenêtre d'un frais ouverte clavier sorti.
void main() {
  late FinFeesHarness h;
  setUp(() => h = FinFeesHarness());
  tearDown(() => h.dispose());

  const formats = <String, Size>{
    '360 téléphone': Size(360, 740),
    '600 7″ portrait': Size(600, 960),
    '800 10″ portrait': Size(800, 1280),
    '960 7″ paysage': Size(960, 600),
    '1280 10″ paysage': Size(1280, 800),
    '1440 poste': Size(1440, 900),
    '1920 poste': Size(1920, 1080),
  };

  FinFeesCubit cubitOf(WidgetTester tester) => BlocProvider.of<FinFeesCubit>(
    tester.element(find.byType(FinFeesContent)),
  );

  Future<void> check(WidgetTester tester, Size window, double scale) async {
    await h.pump(tester, window: window, textScale: scale);
    cubitOf(tester).selectLevel('p4');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'par classe');
    cubitOf(tester).setView(FinFeesView.grid);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'grille');
    cubitOf(tester).setView(FinFeesView.byClass);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Modifier Frais de scolarité'));
    await tester.tap(find.byTooltip('Modifier Frais de scolarité'));
    await tester.pumpAndSettle();
    expect(find.byType(FeeEditorDialog), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'fenêtre');
  }

  for (final e in formats.entries) {
    testWidgets('${e.key} : rien ne déborde', (tester) async {
      await check(tester, e.value, 1);
    });
  }

  testWidgets('360 à ×1,3 : rien ne déborde', (tester) async {
    await check(tester, const Size(360, 740), 1.3);
  });

  testWidgets('fenêtre ouverte, clavier sorti à 360 et à 1280', (tester) async {
    for (final window in const [Size(360, 740), Size(1280, 800)]) {
      await h.pump(tester, window: window, keyboard: window.height * 0.4);
      cubitOf(tester).selectLevel('p4');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('Modifier Frais de scolarité'));
      await tester.tap(find.byTooltip('Modifier Frais de scolarité'));
      await tester.pumpAndSettle();
      expect(find.byType(FeeEditorDialog), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$window');
      Navigator.of(tester.element(find.byType(FeeEditorDialog))).pop();
      await tester.pumpAndSettle();
    }
  });
}

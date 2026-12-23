import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fee_card.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fee_installment_line.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fin_fees_find_target.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/schedule_entry_card.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_dialog.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_content.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_filet_box.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/grid/grid_cell.dart';

import '../fin_fees_harness.dart';

/// Les moments de la spec « Frais et échéances » (M1 à M8).
void main() {
  late FinFeesHarness h;
  setUp(() => h = FinFeesHarness());
  tearDown(() => h.dispose());

  FinFeesCubit cubitOf(WidgetTester t) =>
      BlocProvider.of<FinFeesCubit>(t.element(find.byType(FinFeesContent)));

  Future<void> open(WidgetTester t, {bool motion = true}) async {
    await h.pump(t, window: const Size(1280, 800), motion: motion);
    cubitOf(t).selectLevel('p4');
    await t.pumpAndSettle();
  }

  Future<TestGesture> mouse(WidgetTester t) async {
    final g = await t.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(g.removePointer);
    await g.addPointer(location: Offset.zero);
    return g;
  }

  Finder card(String id) => find.byKey(ValueKey(id));
  Finder entries() => find.byType(ScheduleEntryCard);
  FinFeesFiletBox boxOf(WidgetTester t, String id) => t.widget(
    find.descendant(of: card(id), matching: find.byType(FinFeesFiletBox)),
  );

  /// Le halo des cibles visées : la carte d'un frais, ou une échéance.
  Finder haloed(Type child) => find.byWidgetPredicate(
    (w) =>
        w is FinFeesFindTarget &&
        w.haloId != null &&
        (child == ScheduleEntryCard
            ? w.child is ScheduleEntryCard
            : w.child is FinFeesFiletBox),
  );

  testWidgets('M1 : changer de classe refait monter le contenu', (t) async {
    await open(t);
    cubitOf(t).selectLevel('p5');
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    final early = t.getTopLeft(find.byType(FeeCard).first).dy;
    await t.pumpAndSettle();
    final settled = t.getTopLeft(find.byType(FeeCard).first).dy;
    expect(early, greaterThan(settled));
    expect(early - settled, lessThanOrEqualTo(10));
  });

  testWidgets('M2 : survoler un frais le soulève et pâlit les autres', (
    t,
  ) async {
    await open(t);
    final height = t.getSize(find.byType(FinFeesContent)).height;
    final g = await mouse(t);
    await t.ensureVisible(card('fi-sco'));
    await t.pumpAndSettle();
    final rest = t.getTopLeft(
      find.descendant(
        of: card('fi-sco'),
        matching: find.byType(FinFeesFiletBox),
      ),
    );
    await g.moveTo(t.getCenter(card('fi-sco')));
    await t.pumpAndSettle();
    final up = t.getTopLeft(
      find.descendant(
        of: card('fi-sco'),
        matching: find.byType(FinFeesFiletBox),
      ),
    );
    expect(rest.dy - up.dy, AppDimensions.finFeesCardLift);
    expect(boxOf(t, 'fi-sco').border, AppColors.bleuArdoise);
    expect(boxOf(t, 'fi-ins').border, AppColors.finBillCardBorder);
    expect(find.text('Survol : « Frais de scolarité »'), findsOneWidget);
    for (final e in t.widgetList<ScheduleEntryCard>(entries())) {
      final mine = e.entry.fee.item.id == 'fi-sco';
      expect(e.faded, !mine);
      expect(e.linked, mine);
    }
    // Rien ne bouge sous la souris : la page garde sa hauteur.
    expect(t.getSize(find.byType(FinFeesContent)).height, height);
    await g.moveTo(Offset.zero);
    await t.pumpAndSettle();
    expect(find.textContaining('Survol'), findsNothing);
  });

  testWidgets('M2 : survoler une échéance met son frais en avant', (t) async {
    await open(t);
    final g = await mouse(t);
    await t.ensureVisible(entries().first);
    await t.pumpAndSettle();
    await g.moveTo(t.getCenter(entries().first));
    await t.pumpAndSettle();
    expect(boxOf(t, 'fi-ins').border, AppColors.vertSavane);
  });

  testWidgets('M3 : une échéance retrouve la carte de son frais', (t) async {
    await open(t);
    await t.ensureVisible(entries().first);
    await t.pumpAndSettle();
    await t.tap(entries().first);
    await t.pump();
    expect(haloed(FinFeesFiletBox), findsOneWidget);
    expect(haloed(ScheduleEntryCard), findsNothing);
    await t.pumpAndSettle();
  });

  testWidgets("M3 : une ligne et la tuile mènent à l'échéancier, "
      'même filtré', (t) async {
    await open(t);
    cubitOf(t).setFilter(ScheduleFilter.due);
    await t.pumpAndSettle();
    expect(entries(), findsNWidgets(3));
    final line = find.descendant(
      of: card('fi-sco'),
      matching: find.byType(FeeInstallmentLine),
    );
    await t.ensureVisible(line.at(2));
    await t.pumpAndSettle();
    await t.tap(line.at(2));
    await t.pump();
    expect(cubitOf(t).state.filter, ScheduleFilter.all);
    final target = t.widget<FinFeesFindTarget>(haloed(ScheduleEntryCard));
    final e = (target.child as ScheduleEntryCard).entry;
    expect((e.fee.item.id, e.installment.rank), ('fi-sco', 3));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Prochaine échéance'));
    await t.pumpAndSettle();
    await t.tap(find.text('Prochaine échéance'));
    await t.pumpAndSettle();
    expect(cubitOf(t).state.highlight!.feeItemId, 'fi-act');
  });

  testWidgets('M3 : revenir à la vue ne rejoue pas le défilement', (t) async {
    await open(t);
    cubitOf(t).highlight('fi-act');
    await t.pumpAndSettle();
    cubitOf(t).setView(FinFeesView.grid);
    await t.pumpAndSettle();
    cubitOf(t).setView(FinFeesView.byClass);
    await t.pumpAndSettle();
    expect(haloed(FinFeesFiletBox), findsNothing);
  });

  Future<void> openEditor(WidgetTester t) async {
    await t.ensureVisible(find.byTooltip('Modifier Frais de scolarité'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Modifier Frais de scolarité'));
    await t.pumpAndSettle();
  }

  testWidgets('M4 : la fenêtre monte, floute la page ; Échap ferme, sauf '
      'saisie en cours', (t) async {
    await open(t);
    await openEditor(t);
    final route = ModalRoute.of(t.element(find.byType(FeeEditorDialog)))!;
    expect(route, isA<EtPopinRoute<FeeEditorResult>>());
    expect((route as EtPopinRoute<FeeEditorResult>).blurred, isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.byType(FeeEditorDialog), findsNothing);

    await openEditor(t);
    // Le toucher à côté ne ferme pas.
    await t.tapAt(const Offset(4, 4));
    await t.pumpAndSettle();
    expect(find.byType(FeeEditorDialog), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, '240'), '260');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.byType(FeeEditorDialog), findsOneWidget);
  });

  testWidgets('M7 : la case survolée se soulève, sa ligne et sa colonne se '
      'teintent', (t) async {
    await open(t);
    cubitOf(t).setView(FinFeesView.grid);
    await t.pumpAndSettle();
    final g = await mouse(t);
    await t.ensureVisible(find.byType(GridCell).at(5));
    await t.pumpAndSettle();
    await g.moveTo(t.getCenter(find.byType(GridCell).at(5)));
    await t.pumpAndSettle();
    final cells = t.widgetList<GridCell>(find.byType(GridCell)).toList();
    expect(
      [
        for (final (i, c) in cells.indexed)
          if (c.hovered) i,
      ],
      [5],
    );
    // 6 classes × 4 frais : la ligne (4) et la colonne (6), moins la case.
    expect(cells.where((c) => c.washed).length, 9);
  });

  testWidgets('mouvement réduit : ni soulèvement ni halo, tout de suite', (
    t,
  ) async {
    await open(t, motion: false);
    final g = await mouse(t);
    await t.ensureVisible(card('fi-sco'));
    await t.pumpAndSettle();
    final before = t.getTopLeft(find.text('3 échéances').first);
    await g.moveTo(t.getCenter(card('fi-sco')));
    await t.pump();
    expect(t.getTopLeft(find.text('3 échéances').first), before);
    expect(boxOf(t, 'fi-sco').border, AppColors.bleuArdoise);
  });

  testWidgets('cibles : lignes, échéances, onglets, filtre ≥ 48', (t) async {
    await open(t);
    for (final f in [
      find.byType(FeeInstallmentLine),
      entries(),
      find.ancestor(of: find.text('Échues'), matching: find.byType(InkWell)),
      find.ancestor(
        of: find.text('Par classe'),
        matching: find.byType(InkWell),
      ),
      find.ancestor(
        of: find.byTooltip('Modifier Frais de scolarité'),
        matching: find.byType(IconButton),
      ),
    ]) {
      expect(t.getSize(f.first).height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('comparer : les six classes tiennent dans la fenêtre du poste', (
    t,
  ) async {
    await h.pump(t, window: const Size(998, 760));
    cubitOf(t).selectLevel('p4');
    await t.pumpAndSettle();
    final last = t.getRect(find.text('6ème primaire'));
    final total = t.getRect(find.text("Total de l'année").last);
    expect(last.right, lessThan(998 - 24));
    expect(last.right, greaterThan(total.right));
  });
}

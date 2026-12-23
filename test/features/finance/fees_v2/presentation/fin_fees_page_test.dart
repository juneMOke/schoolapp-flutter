import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fee_card.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_dialog.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_content.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/grid/grid_cycle_panel.dart';

import '../fin_fees_harness.dart';

void main() {
  late FinFeesHarness h;
  setUp(() => h = FinFeesHarness());
  tearDown(() => h.dispose());

  FinFeesCubit cubitOf(WidgetTester tester) => BlocProvider.of<FinFeesCubit>(
    tester.element(find.byType(FinFeesContent)),
  );

  Future<void> openP4(WidgetTester tester) async {
    cubitOf(tester).selectLevel('p4');
    await tester.pumpAndSettle();
  }

  testWidgets("la page demande elle-même l'année, puis lit le barème", (
    tester,
  ) async {
    await h.pump(tester, window: const Size(1280, 800));
    expect(h.years.requests, 1);
    expect(find.text('Frais et échéances'), findsWidgets);
    // 1ère maternelle n'a aucun frais : l'état vide partagé.
    expect(find.byType(EteeloEmptyResult), findsOneWidget);
  });

  testWidgets('par classe : cartes, total par devise et repères', (
    tester,
  ) async {
    await h.pump(tester, window: const Size(1280, 800));
    await openP4(tester);
    expect(find.byType(FeeCard), findsNWidgets(4));
    expect(find.text('Frais · 4ème primaire'), findsOneWidget);
    expect(find.textContaining('300'), findsWidgets);
    expect(find.text('Déjà échu au 05/09'), findsOneWidget);
    expect(find.text('01/10/2026'), findsOneWidget);
  });

  testWidgets('la grille montre un panneau par cycle', (tester) async {
    await h.pump(tester, window: const Size(1280, 800));
    await tester.tap(find.text("Grille de l'école"));
    await tester.pumpAndSettle();
    expect(find.byType(GridCyclePanel), findsNWidgets(2));
    expect(find.text('Imprimer la grille tarifaire'), findsOneWidget);
  });

  testWidgets('modifier : la somme ≠ total est refusée sans rien envoyer', (
    tester,
  ) async {
    await h.pump(tester, window: const Size(1280, 800));
    await openP4(tester);
    await tester.ensureVisible(find.byTooltip('Modifier Frais de scolarité'));
    await tester.tap(find.byTooltip('Modifier Frais de scolarité'));
    await tester.pumpAndSettle();
    expect(find.byType(FeeEditorDialog), findsOneWidget);
    expect(find.text('Appliquer la modification à'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, '240'), '260');
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('La somme des échéances'), findsOneWidget);
    expect(h.repo.updated, isEmpty);
  });

  testWidgets('enregistrer ferme la fenêtre et annonce le résultat (M6)', (
    tester,
  ) async {
    await h.pump(tester, window: const Size(1280, 800));
    await openP4(tester);
    await tester.ensureVisible(find.byTooltip('Modifier Frais de scolarité'));
    await tester.tap(find.byTooltip('Modifier Frais de scolarité'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.byType(FeeEditorDialog), findsNothing);
    expect(h.repo.updated.single.levelIds, ['p4']);
    expect(find.textContaining('est enregistré'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.textContaining('est enregistré'), findsNothing);
  });

  testWidgets('un barème illisible : Réessayer', (tester) async {
    h.repo.loadFailure = const StorageFailure('db');
    await h.pump(tester, window: const Size(1280, 800));
    expect(find.text('Barème illisible'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  testWidgets('403 : jamais « Réessayer »', (tester) async {
    h.repo.loadFailure = const UnauthorizedFailure();
    await h.pump(tester, window: const Size(1280, 800));
    expect(find.text('Accès refusé'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
  });
}

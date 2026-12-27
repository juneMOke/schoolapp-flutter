import 'package:dartz/dartz.dart' hide State;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/motion/et_bloom.dart';
import 'package:school_app_flutter/core/components/motion/et_focus_ring.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_share_bar.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_fiche_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/trend_chart.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_list_skeleton.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_tiles.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_row.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_total.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../hr_presence_builders.dart';
import 'hr_presence_dashboard_harness.dart';
import 'hr_presence_file_harness.dart';
import 'hr_presence_recap_harness.dart';

Future<TestGesture> hover(WidgetTester tester, Finder target) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(target));
  await tester.pumpAndSettle();
  return mouse;
}

void main() {
  group('les cases qui éclosent', () {
    Future<void> pump(WidgetTester tester, {bool still = false}) =>
        tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: still),
              child: const EtBloomScope(
                count: 2,
                duration: Duration(milliseconds: 100),
                step: Duration(milliseconds: 100),
                child: Row(
                  children: [
                    EtBloom(index: 0, child: SizedBox(key: ValueKey(0))),
                    EtBloom(index: 1, child: SizedBox(key: ValueKey(1))),
                  ],
                ),
              ),
            ),
          ),
        );
    double opacity(WidgetTester tester, int index) => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.byKey(ValueKey(index)),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    testWidgets('une à une, puis plus rien', (tester) async {
      await pump(tester);
      await tester.pump(const Duration(milliseconds: 100));
      expect(opacity(tester, 0), 1);
      expect(opacity(tester, 1), 0);
      await tester.pumpAndSettle();
      expect(opacity(tester, 1), 1);
      // Une relecture ne rejoue rien.
      await pump(tester);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('mouvement réduit : posées', (tester) async {
      await pump(tester, still: true);
      expect(opacity(tester, 1), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('le tableau de bord', () {
    testWidgets('aucun jour de classe : « Ce mois » ramène au mois', (
      tester,
    ) async {
      final server = FakeHrAttendanceStats(
        dashboardOf(classDays: 0, series: const []),
      );
      await pumpHrPresenceDashboard(tester, server: server);
      await tester.pumpAndSettle();
      // Le mois lui-même : rien où ramener.
      expect(find.text('Ce mois'), findsOneWidget);

      await tester.tap(find.text('Cette semaine'));
      await tester.pumpAndSettle();
      expect(find.text('Ce mois'), findsNWidgets(2));
      await tester.tap(find.text('Ce mois').last);
      await tester.pumpAndSettle();
      expect(server.asked.last.from, DateTime(2026, 10, 1));
    });

    testWidgets('les points éclosent une fois la courbe tracée', (
      tester,
    ) async {
      const weeks = [
        HrAttendanceWeek(
          weekStart: '2026-10-12',
          scored: 30,
          presenceRatePct: 90,
          punctualityPct: 80,
        ),
        HrAttendanceWeek(
          weekStart: '2026-10-19',
          scored: 10,
          presenceRatePct: 98,
          punctualityPct: 60,
        ),
      ];
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: TrendChart(weeks: weeks)),
        ),
      );
      double radius(int x) {
        final bar = tester
            .widget<LineChart>(find.byType(LineChart))
            .data
            .lineBarsData
            .first;
        final spot = bar.spots[x];
        return (bar.dotData.getDotPainter(spot, 0, bar, x)
                as FlDotCirclePainter)
            .radius;
      }

      await tester.pump(const Duration(milliseconds: 300));
      expect(radius(0), 0);
      for (var i = 0; i < 200 && radius(0) == 0; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(radius(0), greaterThan(radius(1)));
      await tester.pumpAndSettle();
      expect(radius(0), radius(1));
      expect(radius(1), greaterThan(0));
    });
  });

  group('le survol et le focus', () {
    testWidgets('une ligne à survol porte son liseré sous la souris', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EteeloColumnTableRow(
              widths: [null],
              hoverBackground: AppColors.finFeesDateSoft,
              hoverAccent: AppColors.bleuProfond,
              cells: [Text('Agent')],
            ),
          ),
        ),
      );
      bool edged() => tester
          .widgetList<Container>(find.byType(Container))
          .map((box) => box.foregroundDecoration)
          .whereType<BoxDecoration>()
          .any(
            (box) =>
                box.border is Border &&
                (box.border! as Border).left.color == AppColors.bleuProfond,
          );
      expect(edged(), isFalse);
      await hover(tester, find.text('Agent'));
      expect(edged(), isTrue);
    });

    testWidgets('le contour or doux ne vient qu’au clavier', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EtFocusRing(
              borderRadius: BorderRadius.zero,
              child: InkWell(onTap: () {}, child: const Text('Jour')),
            ),
          ),
        ),
      );
      Finder ring() => find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).border?.top.color ==
                AppColors.orDoux,
      );
      expect(ring(), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(ring(), findsOneWidget);
    });
  });

  group('la fiche', () {
    late HrPresenceFileHarness h;
    setUpAll(HrPresenceFileHarness.registerFallbacks);
    setUp(() => h = HrPresenceFileHarness()..register());
    tearDown(() async => getIt.reset());

    Future<void> pump(
      WidgetTester tester, {
      Size size = const Size(1280, 1600),
      bool still = false,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await pumpFileApp(tester, const HrPresenceFichePage(), still: still);
      await tester.pumpAndSettle();
    }

    HrPresenceProfilesCubit cubit(WidgetTester tester) =>
        tester.element(find.byType(FicheTiles)).read<HrPresenceProfilesCubit>();

    for (final (name, size) in const [
      ('au tableau', Size(1280, 1600)),
      ('au téléphone', Size(360, 1600)),
    ]) {
      testWidgets('la liste se rejoue au tri et au profil, $name', (
        tester,
      ) async {
        await pump(tester, size: size);
        final rows = find.byType(EtRiseIn);
        final before = tester.stateList(rows).toSet();
        cubit(tester).setText('a');
        await tester.pumpAndSettle();
        expect(tester.stateList(rows).toSet().difference(before), isEmpty);

        cubit(tester).sortBy(HrProfileSort.late);
        await tester.pump();
        await tester.pump();
        final sorted = tester.stateList(rows).toSet();
        expect(sorted.intersection(before), isEmpty);
        await tester.pumpAndSettle();
      });
    }

    testWidgets('la tuile monte de 2 px sous la souris', (tester) async {
      await pump(tester);
      final tile = find.descendant(
        of: find.byType(FicheTiles),
        matching: find.text('Exemplaire'),
      );
      final at = tester.getTopLeft(tile).dy;
      await hover(tester, tile);
      expect(tester.getTopLeft(tile).dy, at - 2);
    });

    testWidgets('les barres se remplissent', (tester) async {
      await pump(tester);
      expect(
        tester
            .widgetList<PresenceShareBar>(find.byType(PresenceShareBar))
            .every((bar) => bar.fill),
        isTrue,
      );
    });

    testWidgets('pendant la lecture : des fantômes et leur libellé', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 1600);
      addTearDown(tester.view.reset);
      when(() => h.profiles(any())).thenAnswer(
        (_) async => Future.delayed(
          const Duration(milliseconds: 50),
          () => Right(profilesOf()),
        ),
      );
      await pumpFileApp(tester, const HrPresenceFichePage());
      expect(find.byType(FicheListSkeleton), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Chargement des profils')),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
      expect(find.byType(FicheListSkeleton), findsNothing);
    });
  });

  group('le récapitulatif', () {
    testWidgets('l’œil nomme l’agent et ouvre sa fiche', (tester) async {
      await pumpRecap(tester);
      final eyes = find.descendant(
        of: find.byType(RecapRow),
        matching: find.byType(EteeloRowEyeButton),
      );
      expect(eyes, findsWidgets);
      expect(
        tester.widget<EteeloRowEyeButton>(eyes.first).tooltip,
        startsWith('Ouvrir la fiche de'),
      );
    });

    testWidgets('le total tombe sous les montants des lignes', (tester) async {
      await pumpRecap(tester);
      double right(Finder within, String text) => tester
          .getTopRight(
            find.descendant(of: within, matching: find.text(text)).first,
          )
          .dx;
      final header = tester.getTopRight(find.text('À PAYER').last).dx;
      final total = find.byType(RecapTotal);
      final last = tester
          .widgetList<Text>(
            find.descendant(of: total, matching: find.byType(Text)),
          )
          .last
          .data!;
      expect(right(total, last), closeTo(header, 0.5));
      final row = find.byType(RecapRow).first;
      final figure = find.descendant(
        of: row,
        matching: find.textContaining(r'$'),
      );
      expect(tester.getTopRight(figure.last).dx, closeTo(header, 0.5));
    });

    testWidgets('une étape franchie s’annonce', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpRecap(
        tester,
        answer: recapOf(unscored: 0, unjustifiedDays: recapAbsences),
      );
      final node = tester.getSemantics(
        find.bySemanticsLabel(RegExp(r'Étape 2 sur 4, .*en cours')).first,
      );
      expect(node.flagsCollection.isLiveRegion, isTrue);
      semantics.dispose();
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_segmented.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/year/school_calendar_year_grid.dart';

import '../../../helpers/capture_bench.dart';
import 'calendar_2026_fixture.dart';
import 'calendar_year_host.dart';
import 'fake_calendar_repository.dart';

/// Le mouvement d'Agenda (specs §6.2) : ce qui bouge, combien de temps, et
/// rien quand l'appareil réduit les animations.
void main() {
  Widget toggle(ValueNotifier<int> value) => Scaffold(
    body: ValueListenableBuilder<int>(
      valueListenable: value,
      builder: (context, v, _) => AgendaSegmented<int>(
        value: v,
        semanticLabel: 'Vue',
        onChanged: (next) => value.value = next,
        segments: const [
          AgendaSegment(0, 'Année', icon: Icons.grid_view_outlined),
          AgendaSegment(1, 'Mois', count: 12),
          AgendaSegment(2, 'Liste'),
        ],
      ),
    ),
  );

  final pill = find.descendant(
    of: find.byType(AnimatedPositionedDirectional),
    matching: find.byType(Container),
  );

  testWidgets('la pastille glisse jusqu’au choix (M2)', (tester) async {
    final value = ValueNotifier(0);
    addTearDown(value.dispose);
    await CaptureBench.pump(tester, toggle(value), still: false);
    final from = tester.getRect(pill.first);
    await tester.tap(find.text('Liste'));
    await tester.pump();
    await tester.pump(AppMotion.modeSwitch ~/ 6);
    final middle = tester.getRect(pill.first);
    await tester.pump(AppMotion.modeSwitch);
    final to = tester.getRect(pill.first);
    expect(middle.left, inExclusiveRange(from.left, to.left));
    expect(to.center.dx, closeTo(tester.getCenter(find.text('Liste')).dx, 1));
  });

  testWidgets('animations réduites : la pastille est posée', (tester) async {
    final value = ValueNotifier(0);
    addTearDown(value.dispose);
    await CaptureBench.pump(tester, toggle(value));
    await tester.tap(find.text('Liste'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(
      tester.getCenter(pill.first).dx,
      closeTo(tester.getCenter(find.text('Liste')).dx, 1),
    );
  });

  testWidgets('chaque choix tient dans sa place, texte ×1,3 compris', (
    tester,
  ) async {
    for (final scale in [1.0, 1.3, 2.0]) {
      final value = ValueNotifier(1);
      await CaptureBench.pump(
        tester,
        toggle(value),
        size: const Size(360, 740),
        textScale: scale,
      );
      expect(tester.takeException(), isNull);
      value.dispose();
    }
  });

  for (final still in [false, true]) {
    testWidgets('la vue Année entre ${still ? 'd’un coup' : 'en fondu'} (M2)', (
      tester,
    ) async {
      final cubit = await openYear(Calendar2026Repository());
      addTearDown(cubit.close);
      await CaptureBench.pump(
        tester,
        YearHost(cubit: cubit),
        size: const Size(1280, 1200),
        still: still,
      );
      await tester.pumpAndSettle();
      cubit.setView(CalendarView.year);
      await tester.pump(); // l'état arrive
      await tester.pump(); // la vue change
      await tester.pump(AppMotion.layout ~/ 2);
      final fade = tester
          .widgetList<FadeTransition>(
            find.ancestor(
              of: find.byType(SchoolCalendarYearGrid),
              matching: find.byType(FadeTransition),
            ),
          )
          .map((f) => f.opacity.value)
          .reduce((a, b) => a < b ? a : b);
      expect(fade, still ? 1 : inExclusiveRange(0, 1));
      await CaptureBench.shoot(tester, 'mvt/annee_$still');
      await tester.pumpAndSettle();
    });
  }
}

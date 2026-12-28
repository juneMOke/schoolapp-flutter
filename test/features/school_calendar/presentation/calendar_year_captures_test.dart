import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';

import '../../../helpers/capture_bench.dart';
import 'calendar_2026_fixture.dart';
import 'calendar_year_host.dart';
import 'fake_calendar_repository.dart';

/// Les captures de l'écran « Calendrier d'une année » (`--dart-define=
/// CAPTURES=[dossier]`) ; sans dossier, elles vérifient que rien ne déborde.
void main() {
  Future<SchoolCalendarCubit> show(
    WidgetTester tester,
    Size size, {
    double textScale = 1,
    Calendar2026Repository? repository,
    void Function(SchoolCalendarCubit cubit)? setUp,
    bool online = true,
  }) async {
    final cubit = await openYear(repository ?? Calendar2026Repository());
    setUp?.call(cubit);
    await tester.pumpWidget(const SizedBox());
    await CaptureBench.pump(
      tester,
      YearHost(cubit: cubit, online: online),
      size: size,
      textScale: textScale,
      still: true,
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  const desk = Size(1440, 1500);
  const phone = Size(360, 1500);

  testWidgets('mois', (tester) async {
    for (final (name, size, scale) in const [
      ('mois_1440', desk, 1.0),
      ('mois_1280', Size(1280, 1500), 1.0),
      ('mois_960', Size(960, 1500), 1.0),
      ('mois_600', Size(600, 1900), 1.0),
      ('agenda_360', phone, 1.0),
      ('agenda_360_x13', Size(360, 1900), 1.3),
    ]) {
      final cubit = await show(tester, size, textScale: scale);
      await CaptureBench.shoot(tester, name);
      await cubit.close();
    }
  });

  testWidgets('année et liste', (tester) async {
    for (final view in [CalendarView.year, CalendarView.list]) {
      for (final (name, size) in const [
        ('1440', Size(1440, 1900)),
        ('360', Size(360, 1900)),
      ]) {
        final cubit = await show(tester, size, setUp: (c) => c.setView(view));
        await CaptureBench.shoot(tester, '${view.name}_$name');
        await cubit.close();
      }
    }
  });

  testWidgets('brouillon à vérifier, hors ligne, deux rythmes, filtré', (
    tester,
  ) async {
    Calendar2026Repository draft() => Calendar2026Repository(
      published: false,
      events: schoolEvents(verify: true),
    );
    for (final (name, size) in const [('1440', desk), ('360', phone)]) {
      var cubit = await show(tester, size, repository: draft());
      await CaptureBench.shoot(tester, 'brouillon_$name');
      cubit = await show(tester, size, repository: draft(), online: false);
      await CaptureBench.shoot(tester, 'hors_ligne_$name');
      cubit = await show(
        tester,
        size,
        repository: Calendar2026Repository(twoRhythms: true),
        setUp: (c) => c.setRhythm(PeriodRhythm.trimester),
      );
      await CaptureBench.shoot(tester, 'rythmes_$name');
      cubit = await show(
        tester,
        size,
        setUp: (c) => CalendarNature.values.forEach(c.toggleNature),
      );
      await CaptureBench.shoot(tester, 'filtre_vide_$name');
      await cubit.close();
    }
  });

  testWidgets('la barre d’outils reste collée', (tester) async {
    final cubit = await show(tester, const Size(1440, 700));
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await CaptureBench.shoot(tester, 'collee_1440');
    await cubit.close();
  });

  testWidgets('les fenêtres', (tester) async {
    for (final (name, size) in const [
      ('1280', Size(1280, 900)),
      ('360', Size(360, 740)),
    ]) {
      Future<void> window(
        String title,
        CalendarView view,
        Finder Function() target, {
        Calendar2026Repository? repository,
        Finder Function()? then,
      }) async {
        final cubit = await show(
          tester,
          size,
          repository: repository,
          setUp: (c) => c.setView(view),
        );
        for (final finder in [target, ?then]) {
          await Scrollable.ensureVisible(
            tester.element(finder().last),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
          await tester.tap(finder().last);
          await tester.pumpAndSettle();
        }
        await CaptureBench.shoot(tester, '${title}_$name');
        await tester.pumpWidget(const SizedBox());
        await cubit.close();
      }

      await window(
        'detail_national',
        CalendarView.list,
        () => find.text('Examens du 1er semestre'),
      );
      await window(
        'detail_interne',
        CalendarView.list,
        () => find.text('Interrogations P3'),
        repository: Calendar2026Repository(events: schoolEvents(verify: true)),
      );
      await window(
        'supprimer',
        CalendarView.list,
        () => find.text('Interrogations P3'),
        then: () => find.text('Supprimer'),
      );
      await window('ajouter', CalendarView.month, () => find.text('Ajouter'));
      await window(
        'publier',
        CalendarView.month,
        () => find.text('Publier'),
        repository: Calendar2026Repository(
          published: false,
          events: [
            ...schoolEvents(verify: true),
            event('Kermesse', CalendarNature.schoolLife, d(2027, 7, 12)),
          ],
        ),
      );
    }
  });
}

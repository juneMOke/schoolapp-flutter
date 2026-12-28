import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_rights.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendars_list.dart';

import '../../../helpers/capture_bench.dart';
import 'calendars_demo.dart';

/// Les captures de la liste et de ses fenêtres, à comparer à la maquette.
/// Sans dossier de captures, un simple contrôle qu'aucune ne déborde.
void main() {
  Future<void> show(
    WidgetTester tester,
    DemoCalendars repo, {
    Size size = const Size(1440, 1100),
    double scale = 1,
    bool online = true,
    bool direction = true,
    bool pull = false,
  }) async {
    final cubit = await repo.cubit(pull: pull);
    addTearDown(cubit.close);
    await CaptureBench.pump(
      tester,
      Scaffold(
        body: AppPageBackground(
          width: PageContentWidth.wide,
          child: BlocBuilder<SchoolCalendarCubit, SchoolCalendarState>(
            bloc: cubit,
            builder: (context, state) => SchoolCalendarsList(
              state: state,
              cubit: cubit,
              rights: direction
                  ? const CalendarRights(
                      writableNatures: {CalendarNature.schoolLife},
                      canPublish: true,
                    )
                  : const CalendarRights(),
              online: online,
            ),
          ),
        ),
      ),
      size: size,
      textScale: scale,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  for (final (name, size, scale) in const [
    ('1920', Size(1920, 1080), 1.0),
    ('1440', Size(1440, 1100), 1.0),
    ('1280', Size(1280, 1060), 1.0),
    ('960', Size(960, 1100), 1.0),
    ('800', Size(800, 1280), 1.0),
    ('600', Size(600, 1300), 1.0),
    ('740x360', Size(740, 360), 1.0),
    ('360', Size(360, 1500), 1.0),
    ('360-texte-130', Size(360, 1800), 1.3),
  ]) {
    testWidgets('liste $name', (tester) async {
      await show(tester, DemoCalendars(), size: size, scale: scale);
      await CaptureBench.shoot(tester, 'liste-$name');
      await tap(tester, 'Afficher');
      await CaptureBench.shoot(tester, 'archives-$name');
    });
  }

  for (final (name, size, scale) in const [
    ('1280', Size(1280, 800), 1.0),
    ('360', Size(360, 740), 1.0),
    ('360-texte-130', Size(360, 740), 1.3),
  ]) {
    testWidgets('fenêtres $name', (tester) async {
      final free = DemoCalendars();
      free.calendars = [free.calendars.first];
      await show(tester, free, size: size, scale: scale);
      await tap(tester, 'Dupliquer pour 2027-2028');
      await CaptureBench.shoot(tester, 'dupliquer-$name');
      await tap(tester, 'Annuler');
      await tap(tester, 'Nouveau calendrier');
      await CaptureBench.shoot(tester, 'nouveau-1-$name');
      await tap(tester, 'Continuer');
      await CaptureBench.shoot(tester, 'nouveau-2-$name');
    });

    testWidgets('détail et suppression $name', (tester) async {
      await show(tester, DemoCalendars(), size: size, scale: scale);
      await tester.ensureVisible(find.byIcon(Icons.more_vert_rounded));
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();
      await CaptureBench.shoot(tester, 'menu-$name');
      await tap(tester, 'Supprimer le brouillon');
      await CaptureBench.shoot(tester, 'supprimer-$name');
      await tap(tester, 'Garder le brouillon');
      await tap(tester, 'Nouvel An');
      await CaptureBench.shoot(tester, 'detail-$name');
    });
  }

  testWidgets('rôles et états', (tester) async {
    await show(tester, DemoCalendars(), direction: false);
    await CaptureBench.shoot(tester, 'enseignant');
    final orphans = DemoCalendars();
    orphans.orphans = orphans.stored.take(2).toList();
    await show(tester, orphans, online: false);
    await CaptureBench.shoot(tester, 'hors-ligne');
    final draft = DemoCalendars();
    draft.calendars = [
      DemoCalendars.draftOfThisYear(),
      ...draft.calendars.skip(2),
    ];
    await show(tester, draft);
    await CaptureBench.shoot(tester, 'brouillon-en-cours');
    await show(tester, DemoCalendars()..calendars = []);
    await CaptureBench.shoot(tester, 'vide');
    for (final (name, failure) in const [
      ('reseau', NetworkFailure()),
      ('401', AuthFailure()),
      ('403', UnauthorizedFailure()),
      ('500', ServerFailure()),
    ]) {
      final repo = DemoCalendars()
        ..calendars = []
        ..refreshFailure = failure;
      await show(tester, repo, pull: true);
      await CaptureBench.shoot(tester, 'erreur-$name');
    }
  });
}

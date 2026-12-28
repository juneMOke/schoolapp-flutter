import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/copy_source.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';

import '../../../../helpers/capture_bench.dart';
import 'support/timetable_bench.dart';
import 'support/timetable_samples.dart';

/// L'écran complet sur le jeu de données des maquettes : sans dossier de
/// captures, un test de rendu sans débordement ; avec, les images à comparer.
void main() {
  setUpAll(loadMonospace);

  final sources = [
    CopySource(
      classroom: sampleClasses[1],
      isDraft: false,
      cells: cells7b(),
      branchByCours: {
        for (final c in sampleProgramme('7b')) c.coursId: c.branchId,
      },
    ),
    CopySource(
      classroom: sampleClasses[4],
      isDraft: true,
      cells: draft8b().draft,
      branchByCours: {
        for (final c in sampleProgramme('8b')) c.coursId: c.branchId,
      },
    ),
  ];

  Future<void> screen(
    WidgetTester tester,
    String name,
    ClassTimetableState state,
    Size size, {
    double textScale = 1,
    bool online = true,
    DateTime? now,
    Future<void> Function()? then,
  }) async {
    // Un écran neuf : la fenêtre du précédent ne reste pas ouverte.
    await tester.pumpWidget(const SizedBox());
    await CaptureBench.pump(
      tester,
      timetableScreen(
        timetableCubit(state, sources: sources),
        online: online,
        now: now,
      ),
      size: size,
      textScale: textScale,
    );
    await tester.pumpAndSettle();
    await then?.call();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await CaptureBench.shoot(tester, name);
  }

  final consultation = sampleState(published7a(bookings: bookingsOf(const [])));
  final draft = sampleState(draft8b());

  testWidgets('consultation, poste', (tester) async {
    await screen(tester, '1440-semaine', consultation, const Size(1440, 1700));
  });
  testWidgets('consultation, téléphone', (tester) async {
    await screen(tester, '360-jour', consultation, const Size(360, 2750));
  });
  testWidgets('brouillon, poste', (tester) async {
    await screen(tester, '1440-brouillon', draft, const Size(1440, 1400));
  });
  testWidgets('brouillon, téléphone', (tester) async {
    await screen(tester, '360-brouillon', draft, const Size(360, 1700));
  });
  testWidgets('semaine d’examens', (tester) async {
    await screen(
      tester,
      '1280-examens',
      sampleState(published7a(), week: sampleThisWeek),
      const Size(1280, 1700),
    );
  });
  testWidgets('la fiche d’une séance', (tester) async {
    await screen(
      tester,
      '1280-seance',
      sampleState(published7a(bookings: bookingsOf(cells7b()))),
      const Size(1280, 1100),
      then: () => tester.tap(find.text('Français').first),
    );
  });
  testWidgets('un créneau', (tester) async {
    await screen(
      tester,
      '1280-creneau',
      draft,
      const Size(1280, 1100),
      then: () => tester.tap(find.byIcon(Icons.add).first),
    );
  });
  testWidgets('copier', (tester) async {
    await screen(
      tester,
      '1280-copier',
      sampleState(published7a(bookings: bookingsOf(cells7b()))),
      const Size(1280, 1000),
      then: () => tester.tap(find.text('Copier…').last),
    );
  });
  testWidgets('publier', (tester) async {
    await screen(
      tester,
      '1280-publier',
      draft,
      const Size(1280, 1000),
      then: () => tester.tap(find.text('Publier').last),
    );
  });

  // Les fenêtres, au téléphone et en texte agrandi.
  final crowded = sampleState(published7a(bookings: bookingsOf(cells7b())));
  for (final (scale, suffix) in [(1.0, '360'), (1.3, '360x1.3')]) {
    testWidgets('fenêtres, $suffix', (tester) async {
      const size = Size(360, 740);
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
      }

      await screen(
        tester,
        '$suffix-seance',
        crowded,
        size,
        textScale: scale,
        then: () => tap(find.byIcon(Icons.visibility_outlined).first),
      );
      await screen(
        tester,
        '$suffix-creneau',
        draft,
        size,
        textScale: scale,
        then: () async {
          // Sans défiler la grille de côté : le premier « + » du mardi.
          await tester.ensureVisible(find.text('Abandonner'));
          await tester.pumpAndSettle();
          await tester.tap(find.byIcon(Icons.add).first);
        },
      );
      await screen(
        tester,
        '$suffix-copier',
        crowded,
        size,
        textScale: scale,
        then: () => tap(find.text('Copier…').last),
      );
      await screen(
        tester,
        '$suffix-publier',
        draft,
        size,
        textScale: scale,
        then: () => tap(find.text('Publier').last),
      );
    });
  }

  testWidgets('texte ×1,3, téléphone', (tester) async {
    await screen(
      tester,
      '360x1.3-jour',
      consultation,
      const Size(360, 3300),
      textScale: 1.3,
    );
  });
  testWidgets('1280, hors ligne', (tester) async {
    await screen(
      tester,
      '1280-hors-ligne',
      consultation,
      const Size(1280, 1750),
      online: false,
    );
  });
  testWidgets('créneau occupé', (tester) async {
    await screen(
      tester,
      '1280-creneau-occupe',
      draft,
      const Size(1280, 1100),
      then: () => tester.tap(find.text('Histoire').last),
    );
  });
  testWidgets('rechercher une classe', (tester) async {
    await screen(
      tester,
      '1280-recherche',
      consultation,
      const Size(1280, 800),
      then: () => tester.enterText(find.byType(TextField).first, '8e'),
    );
  });
}

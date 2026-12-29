import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_state.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/class_timetable_consultation.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/timetable_draft_section.dart';

import '../../../../helpers/capture_bench.dart';
import 'support/live_timetable.dart';
import 'support/timetable_bench.dart';
import 'support/timetable_samples.dart';

/// Le mouvement de l'emploi du temps (spec §6.2, M3).
void main() {
  setUpAll(loadMonospace);

  Future<void> show(
    WidgetTester tester,
    ClassTimetableState state, {
    required bool still,
  }) => CaptureBench.pump(
    tester,
    timetableScreen(timetableCubit(state)),
    size: const Size(1440, 1400),
    still: still,
  );

  /// L'opacité de [section], posée par ses parents.
  double opacity(WidgetTester tester, Finder section) => tester
      .widgetList<Opacity>(
        find.ancestor(of: section, matching: find.byType(Opacity)),
      )
      .fold(1, (value, o) => value * o.opacity);

  final published = published7a();
  final consultation = sampleState(published);
  final editing = sampleState(
    redraft(published, draftId: 'neuf', draft: published.published),
  );

  for (final still in [false, true]) {
    final how = still ? 'd’un coup, animations réduites' : 'en fondu';

    testWidgets('« Modifier » fait entrer la réserve et la grille $how (M3)', (
      tester,
    ) async {
      await show(tester, consultation, still: still);
      await tester.pumpAndSettle();
      final before = find.byType(ClassTimetableConsultation);
      expect(opacity(tester, before), 1);

      await show(tester, editing, still: still);
      final draft = find.byType(TimetableDraftSection);
      expect(opacity(tester, draft), still ? 1 : inExclusiveRange(0, 1));
      await tester.pump(AppMotion.layout);
      expect(opacity(tester, draft), 1);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('la même classe relue ne rejoue pas son entrée', (tester) async {
    await show(tester, consultation, still: false);
    await tester.pumpAndSettle();
    await show(tester, sampleState(published7a()), still: false);
    expect(opacity(tester, find.byType(ClassTimetableConsultation)), 1);
    await tester.pumpAndSettle();
  });
}

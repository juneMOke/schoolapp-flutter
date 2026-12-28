import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_cubit.dart';

import '../../../../helpers/capture_bench.dart';
import '../../../../test_helpers/reference_formats.dart';
import 'support/timetable_bench.dart';
import 'support/timetable_samples.dart';

/// L'écran entier tient à tous les formats de référence, sans débordement.
void main() {
  setUpAll(loadMonospace);

  final states = <String, ClassTimetableState Function()>{
    'semaine': () => sampleState(published7a(), mode: ClassTimetableMode.week),
    'jour': () => sampleState(published7a(), mode: ClassTimetableMode.day),
    'examens': () => sampleState(published7a(), week: sampleThisWeek),
    'brouillon': () => sampleState(draft8b(), undoDepth: 2),
    'sans-emploi-du-temps': () => sampleState(empty7c()),
    'sans-creneau': () => sampleState(empty7c(slots: false)),
    'choisir': () => sampleState(null),
  };
  for (final MapEntry(key: name, value: state) in states.entries) {
    testAtReferenceFormats(name, (tester, format) async {
      await CaptureBench.pump(
        tester,
        timetableScreen(timetableCubit(state())),
        size: format.size,
        textScale: format.textScale,
      );
      await tester.pumpAndSettle();
      await CaptureBench.shoot(
        tester,
        'formats/$name-${format.size.width.toInt()}x'
        '${format.size.height.toInt()}-${format.textScale}',
      );
    });
  }
}

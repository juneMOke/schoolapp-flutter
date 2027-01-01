import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/services/class_progress.dart';

/// Les cas partagés avec le serveur : le fichier est sa copie conforme
/// (`src/test/resources/academics/programme-progress-vectors.json`).
void main() {
  final file = File(
    'test/fixtures/academics/programme-progress-vectors.json',
  ).readAsStringSync();
  final cases = (jsonDecode(file) as Map<String, dynamic>)['cas'] as List;

  DateTime? day(Object? raw) => raw == null ? null : DateTime.parse('$raw');

  test('le fichier porte ses cas', () => expect(cases.length, 31));

  for (final raw in cases.cast<Map<String, dynamic>>()) {
    test(raw['nom'] as String, () {
      final input = raw['entree'] as Map<String, dynamic>;
      final expected = raw['attendu'] as Map<String, dynamic>;
      List<Map<String, dynamic>> list(String key) =>
          (input[key] as List).cast<Map<String, dynamic>>();

      final progress = ClassProgress.compute(
        today: day(input['aujourdhui'])!,
        studentCount: input['effectif'] as int,
        yearEnd: day(input['finAnnee']),
        periods: [
          for (final p in list('periodes'))
            (id: p['id'] as String, start: day(p['debut']), end: day(p['fin'])),
        ],
        chapters: [
          for (final c in list('chapitres'))
            (
              id: c['id'] as String,
              periodId: c['sousPeriodeId'] as String?,
              lessonIds: (c['lecons'] as List).cast<String>(),
            ),
        ],
        marks: [
          for (final m in list('marques'))
            (
              lessonId: m['leconId'] as String,
              doneBeforeV2: m['faiteAvantV2'] as bool,
              skipped: m['nonTraitee'] as bool,
            ),
        ],
        sessions: [
          for (final s in list('seances'))
            (
              date: day(s['date'])!,
              slotRank: s['rangCreneau'] as int,
              chapterId: s['chapitreId'] as String?,
              lessonId: s['leconId'] as String?,
              finished: s['terminee'] as bool,
            ),
        ],
      );

      expect({
        for (final MapEntry(:key, :value) in progress.lessons.entries)
          key: {
            'etat': value.state.wireValue,
            'faiteLe': value.doneOn?.toIso8601String().substring(0, 10),
          },
      }, expected['lecons']);
      expect({
        for (final MapEntry(:key, :value) in progress.chapters.entries)
          key: value.wireValue,
      }, expected['chapitres']);
      expect(progress.doneCount, expected['faites']);
      expect(progress.countedCount, expected['comptees']);
      expect(progress.seenPercent, expected['vu']);
      expect(progress.expectedPercent, expected['attendu']);
      expect(progress.isLate, expected['enRetard']);
      expect(progress.isStarted, expected['commence']);
      final position = progress.position;
      expect(
        position == null
            ? null
            : {'chapitreId': position.chapterId, 'leconId': position.lessonId},
        expected['position'],
      );
    });
  }
}

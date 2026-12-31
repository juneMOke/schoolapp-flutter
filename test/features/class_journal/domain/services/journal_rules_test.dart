import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_status.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_breaks.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_fill_rule.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_seance_numbers.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_status_rule.dart';

import '../../journal_fixtures.dart';

void main() {
  // Mercredi 14 octobre 2026, 8 h : la 1re heure se tient.
  final now = DateTime(2026, 10, 14, 8);
  final today = DateTime(2026, 10, 14);
  const written = JournalFields(objectif: 'O', contenu: 'C');

  group('statut', () {
    JournalStatus statusOn(
      DateTime date, {
      JournalFields? fields,
      bool rejected = false,
      int slot = 0,
      JournalFillRule rule = const JournalFillRule(),
    }) => JournalStatusRule.of(
      fields == null
          ? null
          : entryOf(
              coursId: 'c',
              date: date,
              slot: kSchoolSlots[slot].id,
              fields: fields,
              syncState: rejected
                  ? RecordSyncState.failed
                  : RecordSyncState.pending,
            ),
      date: date,
      now: now,
      slot: kSchoolSlots[slot],
      rule: rule,
    );

    test('vierge : en cours pendant l\'heure, à préparer avant, manquante '
        'après', () {
      expect(statusOn(today), JournalStatus.inProgress);
      expect(statusOn(today, slot: 1), JournalStatus.toPrepare);
      expect(statusOn(DateTime(2026, 10, 15)), JournalStatus.toPrepare);
      expect(statusOn(DateTime(2026, 10, 13)), JournalStatus.missing);
    });

    test('passée le jour même : manquante dès la fin de l\'heure', () {
      expect(
        JournalStatusRule.of(
          null,
          date: today,
          now: DateTime(2026, 10, 14, 8, 20),
          slot: kSchoolSlots.first,
        ),
        JournalStatus.missing,
      );
    });

    test('écrite d\'avance : préparée ; sinon renseignée', () {
      expect(
        statusOn(DateTime(2026, 10, 15), fields: written),
        JournalStatus.prepared,
      );
      expect(
        statusOn(DateTime(2026, 10, 1), fields: written),
        JournalStatus.filled,
      );
      expect(statusOn(today, fields: written), JournalStatus.filled);
    });

    test('commencée sans être finie : en cours, même passée', () {
      expect(
        statusOn(
          DateTime(2026, 10, 1),
          fields: const JournalFields(objectif: 'O'),
        ),
        JournalStatus.inProgress,
      );
    });

    test('la date de l\'école décide si l\'évaluation est exigée', () {
      final rule = JournalFillRule(
        evaluationRequiredFrom: DateTime(2026, 10, 14),
      );
      expect(
        statusOn(today, fields: written, rule: rule),
        JournalStatus.inProgress,
      );
      expect(
        statusOn(DateTime(2026, 10, 13), fields: written, rule: rule),
        JournalStatus.filled,
      );
    });

    test('un refus du serveur prime sur une saisie complète', () {
      expect(
        statusOn(today, fields: written, rejected: true),
        JournalStatus.rejected,
      );
    });
  });

  test('« renseignée » : les vecteurs partagés avec le serveur', () {
    final cases =
        (jsonDecode(
                  File(
                    'test/fixtures/journal/journal-state-vectors.json',
                  ).readAsStringSync(),
                )
                as Map<String, dynamic>)['cases']
            as List<dynamic>;
    expect(cases, hasLength(14));
    for (final c in cases.cast<Map<String, dynamic>>()) {
      String text(String key) => c[key] as String? ?? '';
      final from = c['evaluationRequiredFrom'] as String?;
      final fill =
          JournalFillRule(
            evaluationRequiredFrom: from == null ? null : DateTime.parse(from),
          ).of(
            JournalFields(
              cb: text('cb'),
              objectif: text('objectif'),
              contenu: text('contenu'),
              strategie: text('strategie'),
              ressources: text('ressources'),
              evaluation: text('evaluation'),
              observation: text('observation'),
            ),
            chapitreId: c['chapitreId'] as String?,
            date: DateTime.parse(c['date'] as String),
          );
      expect(fill, switch (c['expected']) {
        'EMPTY' => JournalFill.empty,
        'IN_PROGRESS' => JournalFill.inProgress,
        _ => JournalFill.filled,
      }, reason: c['name'] as String);
    }
  });

  group('séance n', () {
    test('rang par date puis créneau, seulement les renseignées', () {
      final d1 = DateTime(2026, 10, 12);
      final d2 = DateTime(2026, 10, 13);
      final numbers = JournalSeanceNumbers.of(
        [
          entryOf(
            id: 'late',
            coursId: 'c',
            date: d2,
            slot: 's1',
            chapitreId: 'ch',
          ),
          entryOf(
            id: 'second',
            coursId: 'c',
            date: d1,
            slot: 's3',
            chapitreId: 'ch',
          ),
          entryOf(
            id: 'first',
            coursId: 'c',
            date: d1,
            slot: 's1',
            chapitreId: 'ch',
          ),
          entryOf(
            id: 'blank',
            coursId: 'c',
            date: d1,
            slot: 's2',
            chapitreId: 'ch',
            fields: const JournalFields(objectif: 'O'),
          ),
          entryOf(id: 'free', coursId: 'c', date: d1, slot: 's4'),
        ],
        slotOrder: {for (final s in kSchoolSlots) s.id: s.order},
      );

      expect(numbers, {'first': 1, 'second': 2, 'late': 3});
    });
  });

  test('séance n : un créneau disparu se range en fin de journée', () {
    final d = DateTime(2026, 10, 12);
    final numbers = JournalSeanceNumbers.of(
      [
        entryOf(
          id: 'retired',
          coursId: 'c',
          date: d,
          slot: 'gone',
          chapitreId: 'ch',
        ),
        entryOf(
          id: 'second',
          coursId: 'c',
          date: d,
          slot: 's2',
          chapitreId: 'ch',
        ),
      ],
      slotOrder: {for (final s in kSchoolSlots) s.id: s.order},
    );

    expect(numbers, {'second': 1, 'retired': 2});
  });

  group('récréation', () {
    test('un trou de la grille de l\'école entre les deux séances', () {
      final pause = JournalBreaks.between(
        kSchoolSlots,
        before: kSchoolSlots[2],
        after: kSchoolSlots[3],
      );

      expect(pause?.start, '10:00:00');
      expect(pause?.end, '10:20:00');
    });

    test('une heure libre du professeur n\'est pas une récréation', () {
      expect(
        JournalBreaks.between(
          kSchoolSlots,
          before: kSchoolSlots[0],
          after: kSchoolSlots[2],
        ),
        isNull,
      );
    });

    test('la pause compte même si une heure libre l\'entoure', () {
      expect(
        JournalBreaks.between(
          kSchoolSlots,
          before: kSchoolSlots[1],
          after: kSchoolSlots[3],
        ),
        isNotNull,
      );
    });
  });
}

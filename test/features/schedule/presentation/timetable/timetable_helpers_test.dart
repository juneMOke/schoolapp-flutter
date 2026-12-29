import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/conflict_messages.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/draft_conflicts.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/draft_inverse.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/publish_check.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/published_announcement.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/teacher_short_name.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

import 'support/timetable_samples.dart';

void main() {
  final l10n = AppLocalizationsFr();

  test('nom court : après la civilité, sinon le dernier mot', () {
    expect(teacherShortName('Mme Kashala Ngalula'), 'Kashala');
    expect(teacherShortName('Abbé Ngoy Kasongo'), 'Ngoy');
    expect(teacherShortName('Jean Mukendi Ilunga'), 'Ilunga');
    expect(teacherShortName('Kashala'), 'Kashala');
    expect(teacherShortName(''), '');
  });

  group('conflits', () {
    TeacherBooking kashala({bool draft = false}) => TeacherBooking(
      teacherId: 'kashala',
      day: Weekday.mon,
      range: const MinuteRange(460, 480),
      classroomId: '8a',
      classroomLabel: '8e CTEB A',
      isDraft: draft,
    );

    test('en consultation, un brouillon d’ailleurs n’en est pas un (B3)', () {
      expect(
        DraftConflicts.published(published7a(bookings: [kashala()])),
        hasLength(1),
      );
      expect(
        DraftConflicts.published(published7a(bookings: [kashala(draft: true)])),
        isEmpty,
      );
    });

    test('le message nomme la classe, et son brouillon (B4)', () {
      expect(
        l10n.teacherBusy('Kashala', kashala()),
        'Kashala a déjà cours en 8e CTEB A',
      );
      expect(
        l10n.teacherBusy('Kashala', kashala(draft: true)),
        'Kashala a déjà cours dans le brouillon de 8e CTEB A',
      );
      expect(l10n.conflictWith(kashala()), 'Conflit avec 8e CTEB A');
      expect(
        l10n.conflictWith(kashala(draft: true)),
        'Conflit avec le brouillon de 8e CTEB A',
      );
    });
  });

  group('le retour d’un geste', () {
    final view = draft8b();
    final french = view.programme[1];

    test('poser se défait en libérant, libérer en reposant', () {
      final placed = inverseOf(view, [
        CellChange(Weekday.tue, sampleSlots[0], french),
      ]);
      expect(placed.single.course, isNull);
      final freed = inverseOf(view, [
        CellChange(Weekday.mon, sampleSlots[0], null),
      ]);
      expect(freed.single.course?.coursId, '8b-ma');
    });

    test('un échange se défait d’un coup', () {
      final back = inverseOf(view, [
        CellChange(Weekday.mon, sampleSlots[0], view.programme[6]),
        CellChange(Weekday.mon, sampleSlots[1], view.programme[0]),
      ]);
      expect([for (final c in back) c.course?.coursId], ['8b-ma', '8b-hi']);
    });

    test('reposer le même cours n’est pas un pas', () {
      expect(
        inverseOf(view, [
          CellChange(Weekday.mon, sampleSlots[0], view.programme[0]),
        ]),
        isEmpty,
      );
    });
  });

  group('publier', () {
    test('8e CTEB B : 18 séances, 7 enseignants, 10 cours non conformes, '
        'publication possible (ET17)', () {
      final check = PublishCheck.of(draft8b(), online: true);
      expect((check.sessions, check.teachers), (18, 7));
      expect(check.nonConforming, hasLength(10));
      expect(check.conflicts, 0);
      expect(check.blocked, isFalse);
    });

    test('hors ligne, envoi en attente, conflit : retenue', () {
      expect(PublishCheck.of(draft8b(), online: false).blocked, isTrue);
      expect(
        PublishCheck.of(draft8b(pending: true), online: true).blocked,
        isTrue,
      );
      final busy = draft8b(
        bookings: const [
          TeacherBooking(
            teacherId: 'kabeya',
            day: Weekday.mon,
            range: MinuteRange(450, 500),
            classroomId: '8a',
            classroomLabel: '8e CTEB A',
          ),
        ],
      );
      expect(PublishCheck.of(busy, online: true).blocked, isTrue);
    });
  });

  test('le communiqué proposé vise la seule classe publiée', () {
    final content = timetableAnnouncement(l10n, sampleClasses[4]);
    expect(content.title, 'Emploi du temps de 8e CTEB B');
    expect(content.body, contains('8e CTEB B'));
    expect((content.audience as ClassroomsAudience).classroomIds, ['8b']);
  });
}

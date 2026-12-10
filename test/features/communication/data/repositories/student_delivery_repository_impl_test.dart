import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/communication/data/repositories/student_delivery_repository_impl.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_category.dart';
import 'package:school_app_flutter/features/communication/domain/entities/student_delivery.dart';

/// L'historique d'un élève sur le fil (Recouvrement v3, § 3.2).
void main() {
  test('une relance, ses tuteurs et leur remise WhatsApp', () {
    final page = StudentDeliveryRepositoryImpl.pageFromJson({
      'content': [
        {
          'announcementId': 'a1',
          'title': 'Rappel pour MUKENDI Paul',
          'category': 'ADMINISTRATIVE',
          'audienceMode': 'RECOVERY',
          'reminder': true,
          'sentAt': '2026-12-09T08:00:00Z',
          'guardians': [
            {
              'guardianName': 'Mme KABILA',
              'channels': ['WHATSAPP', 'PORTAL'],
              'whatsappStatus': 'ACCEPTED',
            },
            {
              'guardianName': null,
              'channels': ['PORTAL'],
              'whatsappStatus': null,
            },
          ],
        },
        // Illisible : écartée.
        {'title': 'sans id'},
      ],
      'nextCursor': 'c2',
    });

    expect(page.nextCursor, 'c2');
    expect(page.content, hasLength(1));
    final d = page.content.single;
    expect(d.reminder, isTrue);
    expect(d.audienceMode, AudienceMode.recovery);
    expect(d.category, AnnouncementCategory.administrative);
    expect(d.sentAt, DateTime.utc(2026, 12, 9, 8).toLocal());
    expect(d.guardians.first.whatsappStatus, DeliveryWhatsappStatus.accepted);
    expect(d.guardians.first.channels, ['WHATSAPP', 'PORTAL']);
    expect(d.guardians.last.guardianName, isNull);
    expect(d.guardians.last.whatsappStatus, isNull);
  });

  test('un vieux communiqué sans audience, une dernière page', () {
    final page = StudentDeliveryRepositoryImpl.pageFromJson({
      'content': [
        {
          'announcementId': 'a0',
          'title': 'Rentrée',
          'category': 'INFO',
          'audienceMode': null,
          'reminder': false,
          'sentAt': '2025-09-01T07:00:00Z',
          'guardians': <Object?>[],
        },
      ],
      'nextCursor': null,
    });
    expect(page.nextCursor, isNull);
    expect(page.content.single.audienceMode, isNull);
    expect(page.content.single.reminder, isFalse);
  });
}

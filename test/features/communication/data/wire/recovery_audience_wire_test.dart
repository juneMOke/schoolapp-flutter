import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/communication/data/wire/audience_wire.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_content.dart';
import 'package:school_app_flutter/features/communication/domain/services/announcement_validation.dart';
import 'package:school_app_flutter/features/communication/presentation/bloc/editor/audience_selections.dart';

/// L'audience « liste du recouvrement » (Recouvrement v3, § 3.1).
void main() {
  const audience = RecoveryAudience(
    feeCodes: ['TUITION'],
    scope: 'CLASSROOM',
    scopeId: 'c1',
    rule: 'EXIGIBLE_SETTLED',
    tab: 'PROMISED',
    marked: true,
  );

  test('part sous « recovery », et se relit à l\'identique', () {
    final json = AudienceWire.toJson(audience);
    expect(json['mode'], 'RECOVERY');
    expect(json['recovery'], {
      'feeCodes': ['TUITION'],
      'scope': 'CLASSROOM',
      'scopeId': 'c1',
      'rule': 'EXIGIBLE_SETTLED',
      'thresholdInCents': null,
      'tab': 'PROMISED',
      'classroomId': null,
      'situation': null,
      'marked': true,
    });
    expect(AudienceWire.fromJson(json), audience);
  });

  test('les défauts du serveur ; sans frais, illisible', () {
    expect(
      AudienceWire.fromJson({
        'mode': 'RECOVERY',
        'recovery': {
          'feeCodes': ['TUITION'],
        },
      }),
      const RecoveryAudience(feeCodes: ['TUITION']),
    );
    expect(
      AudienceWire.fromJson({
        'mode': 'RECOVERY',
        'recovery': {'feeCodes': <String>[]},
      }),
      isNull,
    );
  });

  test(
    '{montant} est permis dans le message d\'une relance du recouvrement',
    () {
      const content = AnnouncementContent(
        title: 'Rappel',
        body: 'Reste dû : {montant}',
        audience: audience,
      );
      expect(AnnouncementValidation.amountMisplaced(content), isFalse);
      expect(
        AnnouncementValidation.amountMisplaced(
          content.copyWith(audience: const SchoolAudience()),
        ),
        isTrue,
      );
    },
  );

  test('les sélections gardent la liste en passant d\'un mode à l\'autre', () {
    final selections = AudienceSelections.of(audience);
    expect(selections.mode, AudienceMode.recovery);
    expect(selections.audience, audience);
    final back = selections
        .withMode(AudienceMode.school)
        .withMode(AudienceMode.recovery);
    expect(back.audience, audience);
    // Sans liste reçue, le mode ne vise personne.
    expect(
      const AudienceSelections()
          .withMode(AudienceMode.recovery)
          .audience
          .isEmpty,
      isTrue,
    );
  });
}

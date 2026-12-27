import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_profile_rule.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_tally.dart';

PresenceTally _tally({
  int present = 0,
  int late = 0,
  int justified = 0,
  int unjustified = 0,
}) => PresenceTally(
  present: present,
  late: late,
  justifiedAbsences: justified,
  unjustifiedAbsences: unjustified,
);

void main() {
  group('Taux (U1 : sur les jours pointés)', () {
    test('les chiffres de la maquette : 43 pointés, 5 retards, 88 %', () {
      final tally = _tally(present: 38, late: 5);
      expect(tally.scored, 43);
      expect(tally.presenceRatePct, 100);
      expect(tally.punctualityPct, 88);
    });

    test('demi vers le haut', () {
      expect(PresenceTally.percent(1, 8), 13);
      expect(PresenceTally.percent(1, 200), 1);
      expect(PresenceTally.percent(1, 201), 0);
    });

    test('rien à compter : pas de taux, jamais 0 %', () {
      expect(PresenceTally.empty.presenceRatePct, isNull);
      expect(_tally(unjustified: 2).punctualityPct, isNull);
    });

    test('présence et absence font toujours 100 %', () {
      final tally = _tally(present: 5, justified: 3);
      expect(tally.presenceRatePct! + tally.absenceRatePct!, 100);
    });
  });

  group('Profil (U8 : à partir de 10 jours pointés)', () {
    PresenceProfile of(PresenceTally t) => PresenceProfileRule.of(t);

    test('9 jours : non évalué, même avec 3 absences non justifiées', () {
      expect(of(_tally(present: 9)), PresenceProfile.notEvaluated);
      expect(
        of(_tally(present: 6, unjustified: 3)),
        PresenceProfile.notEvaluated,
      );
    });

    test('10 % d’absences juste, ou 3 non justifiées : absentéiste', () {
      expect(of(_tally(present: 9, justified: 1)), PresenceProfile.absentee);
      expect(of(_tally(present: 97, unjustified: 3)), PresenceProfile.absentee);
      expect(of(_tally(present: 10, justified: 1)), PresenceProfile.regular);
    });

    test('plus de 15 % de retards, strictement', () {
      expect(of(_tally(present: 17, late: 3)), PresenceProfile.regular);
      expect(of(_tally(present: 16, late: 3)), PresenceProfile.late);
    });

    test('97 % de présence et 5 % de retards au plus : exemplaire', () {
      expect(of(_tally(present: 19, late: 1)), PresenceProfile.exemplary);
      expect(of(_tally(present: 18, late: 1)), PresenceProfile.regular);
      expect(of(_tally(present: 97, justified: 3)), PresenceProfile.exemplary);
    });
  });
}

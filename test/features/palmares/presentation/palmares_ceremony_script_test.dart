import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_v1_wire.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_ceremony_script.dart';

import '../palmares_v1_fixtures.dart';

void main() {
  final block = PalmaresV1Wire.proclamation(proclamationJson()).blocs.single;

  test('par défaut, toute la classe classée est citée', () {
    final slides = PalmaresCeremonyScript.of(
      block,
      const PalmaresCeremonySettings(),
    );
    final names = slides
        .whereType<PalmaresStudentSlide>()
        .map((s) => s.line.eleve.nom)
        .toList();
    expect(names, ['TSHALA', 'MBAYA', 'BUKASA']);
  });

  test('du premier au dernier, élève par élève, sans le seuil', () {
    final slides = PalmaresCeremonyScript.of(
      block,
      const PalmaresCeremonySettings(includeBelow: false),
    );
    expect(slides.first, isA<PalmaresTitleSlide>());
    expect(slides.last, isA<PalmaresEndSlide>());
    final mentions = slides.whereType<PalmaresMentionSlide>().toList();
    expect(mentions.map((m) => m.mention), [
      ResultsMention.distinction,
      ResultsMention.satisfaction,
    ]);
    final students = slides.whereType<PalmaresStudentSlide>().toList();
    expect(students.map((s) => s.line.eleve.nom), ['TSHALA', 'MBAYA']);
    expect(students.last.index, 2);
    expect(students.last.total, 2);
  });

  test('sous le seuil cité si coché ; le non classé jamais', () {
    final slides = PalmaresCeremonyScript.of(
      block,
      const PalmaresCeremonySettings(includeBelow: true),
    );
    final names = slides
        .whereType<PalmaresStudentSlide>()
        .map((s) => s.line.eleve.nom)
        .toList();
    expect(names, ['TSHALA', 'MBAYA', 'BUKASA']);
    expect(names, isNot(contains('KABEYA')));
  });

  test('du dernier au premier, mention par mention', () {
    final slides = PalmaresCeremonyScript.of(
      block,
      const PalmaresCeremonySettings(
        firstToLast: false,
        perStudent: false,
        includeBelow: true,
      ),
    );
    final groups = slides.whereType<PalmaresGroupSlide>().toList();
    expect(groups.map((g) => g.mention), [
      null,
      ResultsMention.satisfaction,
      ResultsMention.distinction,
    ]);
    expect(slides.whereType<PalmaresStudentSlide>(), isEmpty);
  });
}

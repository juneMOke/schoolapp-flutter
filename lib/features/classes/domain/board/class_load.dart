import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';

/// Ce qu'une classe porte : filles, garçons, autres.
class ClassLoad extends Equatable {
  final int girls;
  final int boys;
  final int others;

  const ClassLoad({this.girls = 0, this.boys = 0, this.others = 0});

  factory ClassLoad.of(Iterable<ClassGender> genders) =>
      genders.fold(const ClassLoad(), (load, gender) => load.plus(gender));

  int get total => girls + boys + others;

  int get girlsPercent => _percent(girls);

  /// Le reste à cent quand il n'y a que des filles et des garçons : deux
  /// arrondis séparés feraient 101 %.
  int get boysPercent =>
      total == 0 || others > 0 ? _percent(boys) : 100 - girlsPercent;

  int _percent(int part) => total == 0 ? 0 : (part * 100 / total).round();

  int of(ClassGender gender) => switch (gender) {
    ClassGender.female => girls,
    ClassGender.male => boys,
    ClassGender.other => others,
  };

  ClassLoad plus(ClassGender gender) => _shift(gender, 1);

  ClassLoad minus(ClassGender gender) => _shift(gender, -1);

  ClassLoad _shift(ClassGender gender, int by) => ClassLoad(
    girls: girls + (gender == ClassGender.female ? by : 0),
    boys: boys + (gender == ClassGender.male ? by : 0),
    others: others + (gender == ClassGender.other ? by : 0),
  );

  ClassLoad operator +(ClassLoad other) => ClassLoad(
    girls: girls + other.girls,
    boys: boys + other.boys,
    others: others + other.others,
  );

  /// Écart d'un niveau : le plus grand des écarts entre classes, sur les
  /// filles, les garçons ou l'effectif.
  static int gapOf(Iterable<ClassLoad> loads) {
    if (loads.length < 2) return 0;
    int spread(int Function(ClassLoad) of) {
      final values = loads.map(of);
      return values.reduce(math.max) - values.reduce(math.min);
    }

    return [
      spread((l) => l.girls),
      spread((l) => l.boys),
      spread((l) => l.total),
    ].reduce(math.max);
  }

  @override
  List<Object?> get props => [girls, boys, others];
}

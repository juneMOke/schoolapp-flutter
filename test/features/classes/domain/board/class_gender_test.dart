import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';

void main() {
  test('lit les deux écritures du serveur : élève et titulaire', () {
    expect(ClassGender.fromWire('FEMALE'), ClassGender.female);
    expect(ClassGender.fromWire('F'), ClassGender.female);
    expect(ClassGender.fromWire('MALE'), ClassGender.male);
    expect(ClassGender.fromWire('M'), ClassGender.male);
    expect(ClassGender.fromWire('OTHER'), ClassGender.other);
    expect(ClassGender.fromWire(null), ClassGender.other);
  });
}

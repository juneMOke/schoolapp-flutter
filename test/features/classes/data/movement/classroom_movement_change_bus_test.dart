import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';

MovementVerdict _verdict(String id, {String? school}) => MovementVerdict(
  movementId: id,
  schoolLevelId: 'l',
  skipped: 1,
  schoolId: school,
);

void main() {
  test('un verdict rendu sans personne à l’écoute attend, une fois', () async {
    final bus = ClassroomMovementChangeBus(schoolId: () => 'e1')
      ..announce(_verdict('m1', school: 'e1'));
    final first = <String>[], second = <String>[];
    final a = bus.verdicts.listen((v) => first.add(v.movementId));
    await pumpEventQueue();
    bus.announce(_verdict('m2', school: 'e1'));
    await pumpEventQueue();
    await a.cancel();
    final b = bus.verdicts.listen((v) => second.add(v.movementId));
    await pumpEventQueue();
    expect(first, ['m1', 'm2']);
    expect(second, isEmpty);
    await b.cancel();
  });

  test('celui d’une autre école attend le retour dans cette école', () async {
    var here = 'e2';
    final bus = ClassroomMovementChangeBus(schoolId: () => here)
      ..announce(_verdict('m1', school: 'e1'));
    final heard = <String>[];
    final a = bus.verdicts.listen((v) => heard.add(v.movementId));
    await pumpEventQueue();
    expect(heard, isEmpty);
    await a.cancel();
    here = 'e1';
    final b = bus.verdicts.listen((v) => heard.add(v.movementId));
    await pumpEventQueue();
    expect(heard, ['m1']);
    await b.cancel();
  });
}

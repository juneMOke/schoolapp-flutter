import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/auth/data/services/session_transition_queue.dart';

void main() {
  test('une transition à la fois, dans l ordre demandé', () async {
    final queue = SessionTransitionQueue();
    final first = Completer<void>();
    final log = <String>[];
    final a = queue.run(() async {
      log.add('a débute');
      await first.future;
      log.add('a finit');
    });
    final b = queue.run(() async => log.add('b'));
    final c = queue.run(() async => log.add('c'));
    await pumpEventQueue();
    expect(log, ['a débute']);
    first.complete();
    await Future.wait([a, b, c]);
    expect(log, ['a débute', 'a finit', 'b', 'c']);
  });

  test('un échec se rend à son appelant et libère la file', () async {
    final queue = SessionTransitionQueue();
    final failed = queue.run<void>(() async => throw StateError('x'));
    final next = queue.run(() async => 2);
    await expectLater(failed, throwsStateError);
    expect(await next, 2);
    expect(await queue.run(() async => 3), 3);
  });

  test('une transition demandée par la fin d une autre passe après', () async {
    final queue = SessionTransitionQueue();
    final log = <int>[];
    final gate = Completer<void>();
    final a = queue.run(() async => log.add(1));
    unawaited(
      a.then(
        (_) => queue.run(() async {
          await gate.future;
          log.add(2);
        }),
      ),
    );
    await pumpEventQueue();
    final last = queue.run(() async => log.add(3));
    await pumpEventQueue();
    expect(log, [1]);
    gate.complete();
    await last;
    expect(log, [1, 2, 3]);
  });

  // Née hors de l'horloge de test, comme dans l'application montée en entier.
  final idle = SessionTransitionQueue();
  testWidgets('une file vide part tout de suite, où qu elle soit née', (
    tester,
  ) async {
    var done = 0;
    for (var i = 1; i <= 2; i++) {
      unawaited(idle.run(() async => done++));
      await tester.pump();
      expect(done, i);
    }
  });
}

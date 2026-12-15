import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_order.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_projector.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_text.dart';

FirstEnrollmentRow _row(
  String id, {
  String lastName = 'MBALA',
  String firstName = 'Eric',
  String? level,
  String? levelName,
  int levelOrder = 0,
  String? classroom,
}) => FirstEnrollmentRow(
  enrollmentId: id,
  studentId: 's$id',
  enrollmentType: 'NEW_ENROLLMENT',
  lastName: lastName,
  surname: '',
  firstName: firstName,
  isFemale: false,
  enrollmentDate: '2026-09-05',
  levelId: level,
  levelName: levelName ?? level,
  levelOrder: levelOrder,
  classroomName: classroom,
);

/// L'écran et l'export disent la même chose : pliage, mots et ordre comme
/// le serveur (`Texts.fold`, `WordPrefix`, rang du niveau).
void main() {
  group('recherche par mots', () {
    test('chaque mot saisi commence un mot du champ, dans tout ordre', () {
      expect(
        FirstEnrollmentText.startsWords('Jean-Claude', 'jean claude'),
        isTrue,
      );
      expect(
        FirstEnrollmentText.startsWords('Kasongo Ilunga', 'ilunga kas'),
        isTrue,
      );
      expect(
        FirstEnrollmentText.startsWords('Kasongo Ilunga', 'ilunga x'),
        isFalse,
      );
    });

    test('apostrophe typographique, point, tiret séparent des mots', () {
      expect(FirstEnrollmentText.startsWords('N’Sele', 'sele'), isTrue);
      expect(FirstEnrollmentText.startsWords('Mbuyi.Kalala', 'kal'), isTrue);
      expect(FirstEnrollmentText.startsWords('Ilunga', 'lunga'), isFalse);
    });

    test('accents (même décomposés), casse et espaces ignorés', () {
      expect(FirstEnrollmentText.startsWords('Élodie', 'elo'), isTrue);
      expect(FirstEnrollmentText.startsWords('Eléonore', 'eleo'), isTrue);
      expect(FirstEnrollmentText.fold('  Béatrice '), 'beatrice');
    });
  });

  group('tri par classe', () {
    final classroom = FirstEnrollmentOrder.of(FirstEnrollmentSort.classroom);

    test('les noms de classe sont pliés', () {
      final rows = [
        _row('1', level: 'p1', classroom: 'B-Section'),
        _row('2', level: 'p1', classroom: 'a-Section'),
        _row('3', level: 'p1', classroom: 'Élite'),
        _row('4', level: 'p1', classroom: 'Fleurs'),
      ]..sort(classroom);
      expect(
        [for (final r in rows) r.classroomName],
        ['a-Section', 'B-Section', 'Élite', 'Fleurs'],
      );
    });

    test('deux niveaux de même rang ne se mêlent pas', () {
      final rows = [
        _row('1', level: 'y', levelName: 'Option Y', classroom: 'A'),
        _row('2', level: 'x', levelName: 'Option X', classroom: 'B'),
        _row('3', level: 'y', levelName: 'Option Y', classroom: 'C'),
        _row('4', level: 'x', levelName: 'Option X'),
      ]..sort(classroom);
      expect([for (final r in rows) r.enrollmentId], ['2', '4', '1', '3']);
    });

    test('les groupes par niveau suivent le même rang', () {
      final groups = FirstEnrollmentProjector.levelGroupsOf([
        _row('1', level: 'y', levelName: 'Option Y'),
        _row('2'),
        _row('3', level: 'x', levelName: 'Option X'),
      ]);
      expect([for (final g in groups) g.levelId], ['x', 'y', null]);
    });
  });

  test('un prénom avec une espace en tête se trie à sa lettre', () {
    final rows = [_row('1', firstName: 'Zoé'), _row('2', firstName: ' Anne')]
      ..sort(FirstEnrollmentOrder.of(FirstEnrollmentSort.name));
    expect(rows.first.enrollmentId, '2');
    final spaced = [_row('1', firstName: 'Bea'), _row('2', firstName: ' Caro')]
      ..sort(FirstEnrollmentOrder.of(FirstEnrollmentSort.name));
    expect(spaced.first.enrollmentId, '1');
  });
}

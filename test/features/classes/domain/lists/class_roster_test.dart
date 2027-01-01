import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_roster.dart';

import '../../lists_builders.dart';

void main() {
  final board = schoolBoard();
  final a = board.classes.firstWhere((c) => c.id == 'p1-A');
  final c = board.classes.firstWhere((c) => c.id == 'p1-C');

  ClassRoster of(RosterQuery query, {bool inC = false}) =>
      ClassRoster.of(inC ? c : a, query, withPhone: true);

  test('25 par page, numéros alphabétiques, page rebornée', () {
    final first = of(const RosterQuery());
    expect(first.rows, hasLength(25));
    expect((first.firstShown, first.lastShown, first.total), (1, 25, 26));
    expect(first.pageCount, 2);
    expect(of(const RosterQuery(page: 1)).rows.single.number, 26);
    expect(of(const RosterQuery(page: 9)).page, 1);
  });

  test('sexe et recherche filtrent, le numéro reste celui de la liste', () {
    final girls = of(const RosterQuery(gender: RosterGender.girls));
    expect(girls.matching, hasLength(13));
    expect(
      girls.matching.every((r) => r.student.gender == ClassGender.female),
      isTrue,
    );
    expect(girls.total, 26);
    final zola = of(const RosterQuery(text: 'zola'), inC: true);
    expect(zola.rows.single.number, 2);
    expect(of(const RosterQuery(text: 'zz')).matching, isEmpty);
  });

  test('les désactivés seulement sur demande, à leur rang', () {
    expect(of(const RosterQuery(), inC: true).total, 2);
    final all = of(const RosterQuery(includeSuspended: true), inC: true);
    expect(all.rows.map((r) => r.student.id), ['c1', 'c3', 'c2']);
  });

  test('trois tris, dans les deux sens ; date inconnue en dernier', () {
    final births = of(const RosterQuery(sort: RosterSort.birth)).matching;
    for (var i = 1; i < births.length; i++) {
      expect(
        births[i].student.birthDate!.isBefore(births[i - 1].student.birthDate!),
        isFalse,
      );
    }
    final gender = of(
      const RosterQuery(sort: RosterSort.gender, descending: true),
    ).matching;
    expect(gender.first.student.gender, ClassGender.male);
    expect(gender.last.student.gender, ClassGender.female);
    final names = of(const RosterQuery(descending: true)).matching;
    expect(names.first.number, 26);

    final dated = classroom('x', 'X A', [
      student('1', last: 'A'),
      student('2', last: 'B', birth: DateTime(2020)),
    ]);
    for (final descending in [false, true]) {
      expect(
        ClassRoster.of(
          dated,
          RosterQuery(sort: RosterSort.birth, descending: descending),
          withPhone: true,
        ).rows.last.student.id,
        '1',
      );
    }
  });

  test('la page d’un élève', () {
    final last = of(const RosterQuery(page: 1)).rows.single.student;
    expect(ClassRoster.pageOf(a, last.id, const RosterQuery()), 1);
    expect(ClassRoster.pageOf(c, 'c3', const RosterQuery()), isNull);
  });

  test('précédente et suivante sautent les classes vides', () {
    final sequence = ClassSequence(board);
    expect(sequence.length, 3);
    expect(sequence.rankOf('p1-A'), 2);
    expect(sequence.rankOf('p1-B'), isNull);
    expect(sequence.nextOf('p1-A')?.id, 'p1-C');
    expect(sequence.previousOf('p1-C')?.id, 'p1-A');
    expect(sequence.nextOf('p1-B')?.id, 'p1-C');
    expect(sequence.previousOf('m1-A'), isNull);
    expect(sequence.nextOf('p1-C'), isNull);
  });

  group('document', () {
    final options = ClassListOptions.initial(personal: true);

    test('corps envoyé : ordre des classes gardé, colonnes ordonnées', () {
      final request = ClassListRequest(
        academicYearId: 'y',
        classroomIds: const ['b', 'a'],
        options: options
            .toggle(ClassListColumn.phone)
            .toggle(ClassListColumn.matricule)
            .copyWith(
              model: ClassListModel.rollCall,
              order: ClassListOrder.girlsFirst,
              includeSuspended: true,
            ),
      );
      expect(request.toJson(), {
        'academicYearId': 'y',
        'classroomIds': ['b', 'a'],
        'model': 'ROLL_CALL',
        'columns': ['GENDER', 'BIRTH_DATE', 'PHONE'],
        'order': 'GIRLS_FIRST',
        'includeSuspended': true,
      });
    });

    test('sans droit : ni naissance, ni parent, ni téléphone', () {
      expect(ClassListColumn.allowed(personal: false), [
        ClassListColumn.matricule,
        ClassListColumn.gender,
      ]);
      expect(ClassListOptions.initial(personal: false).columns, {
        ClassListColumn.matricule,
        ClassListColumn.gender,
      });
    });

    test('filles puis garçons, chacun par nom ; désactivés sur demande', () {
      final rows = options
          .copyWith(order: ClassListOrder.girlsFirst, includeSuspended: true)
          .rowsOf(c);
      expect(rows.map((r) => r.student.id), ['c1', 'c3', 'c2']);
      expect(rows.map((r) => r.number), [1, 2, 3]);
      expect(options.rowsOf(c), hasLength(2));
    });

    test('une classe sans élève n’a pas de page', () {
      expect(options.printable(board.classes).map((c) => c.id), [
        'm1-A',
        'p1-A',
        'p1-C',
      ]);
    });
  });

  test('même ordre que le PDF et l’Excel : vecteurs partagés', () {
    final cases =
        (jsonDecode(
                  File(
                    'test/fixtures/classes/roster-order-vectors.json',
                  ).readAsStringSync(),
                )
                as Map)['cases']
            as List;
    for (final raw in cases.cast<Map<String, dynamic>>()) {
      final room = classroom('v', 'V A', [
        for (final s in (raw['students'] as List).cast<Map<String, dynamic>>())
          student(
            s['studentId'] as String,
            last: s['lastName'] as String? ?? '',
            surname: s['middleName'] as String? ?? '',
            first: s['firstName'] as String? ?? '',
          ),
      ]);
      final onScreen = ClassRoster.of(
        room,
        const RosterQuery(),
        withPhone: true,
      ).matching.map((r) => r.student.id);
      final printed = ClassListOptions.initial(
        personal: true,
      ).rowsOf(room).map((r) => r.student.id);
      expect(onScreen, raw['expected'], reason: raw['name'] as String);
      expect(printed, raw['expected'], reason: raw['name'] as String);
    }
  });
}

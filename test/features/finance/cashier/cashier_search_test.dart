import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_query.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/cashier_search.dart';

CashierStudent s(
  String id,
  String last,
  String first, {
  String surname = '',
  String level = 'l1',
  String cycle = 'primaire',
  int levelOrder = 1,
  String? matricule,
}) => CashierStudent(
  studentId: id,
  enrollmentId: 'e-$id',
  lastName: last,
  surname: surname,
  firstName: first,
  matricule: matricule,
  levelId: level,
  levelName: level == 'l1' ? '1ère primaire' : '2ème primaire',
  levelOrder: levelOrder,
  cycleId: cycle,
  cycleName: cycle == 'primaire' ? 'Primaire' : 'Maternelle',
  cycleOrder: cycle == 'primaire' ? 2 : 1,
  suspended: false,
  paid: MoneyBag.empty,
  remaining: MoneyBag.empty,
);

void main() {
  final students = [
    s('1', 'KABONGO', 'Serge', surname: 'Kalala', level: 'l2', levelOrder: 2),
    s('2', 'BANZA', 'Josué', surname: 'Kasongo', matricule: 'GO-26-0114'),
    s('3', 'ÉLONGA', 'Ruth', cycle: 'maternelle', level: 'm1'),
    s('4', 'banza', 'Jonathan', surname: 'Lwanga'),
  ];

  test('cycles dans l’ordre de l’école, classes comptées', () {
    final cycles = CashierSearch.cyclesOf(students);
    expect(cycles.map((c) => c.name), ['Maternelle', 'Primaire']);
    final primaire = cycles.last;
    expect(primaire.levels.map((l) => (l.name, l.studentCount)), [
      ('1ère primaire', 2),
      ('2ème primaire', 1),
    ]);
    expect(primaire.studentCount, 3);
  });

  test('une classe : ses élèves, par ordre alphabétique, casse ignorée', () {
    final rows = CashierSearch.matching(
      students,
      const CashierQuery(cycleId: 'primaire', levelId: 'l1'),
    );
    expect(rows.map((r) => r.firstName), ['Josué', 'Jonathan']);
  });

  test('un nom dans toute l’école : début de mot, accents ignorés', () {
    expect(
      CashierSearch.matching(
        students,
        const CashierQuery(text: 'elon'),
      ).map((r) => r.studentId),
      ['3'],
    );
    expect(
      CashierSearch.matching(
        students,
        const CashierQuery(text: 'kas jos'),
      ).map((r) => r.studentId),
      ['2'],
    );
  });

  test('un nom dans un cycle : rien en dehors', () {
    expect(
      CashierSearch.matching(
        students,
        const CashierQuery(cycleId: 'primaire', text: 'ruth'),
      ),
      isEmpty,
    );
  });

  test('le matricule se cherche en « contient »', () {
    expect(
      CashierSearch.matching(
        students,
        const CashierQuery(text: '0114'),
      ).map((r) => r.studentId),
      ['2'],
    );
  });

  test('la liste n’apparaît qu’avec une classe ou un nom', () {
    expect(const CashierQuery(cycleId: 'primaire').showsList, isFalse);
    expect(const CashierQuery(levelId: 'l1').showsList, isTrue);
    expect(const CashierQuery(text: 'ba').showsList, isTrue);
  });

  test('changer de cycle oublie la classe et la page', () {
    const q = CashierQuery(cycleId: 'a', levelId: 'l', text: 'x', page: 2);
    expect(q.withCycle('b'), const CashierQuery(cycleId: 'b', text: 'x'));
  });

  test('pages de 15, une page au-delà retombe sur la dernière', () {
    final many = [for (var i = 0; i < 40; i++) s('$i', 'N$i', 'P')];
    expect(CashierSearch.pageOf(many, const CashierQuery()).length, 15);
    expect(CashierSearch.pageOf(many, const CashierQuery(page: 9)).length, 10);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_table.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_years.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/cubit/classes_dash_cubit.dart';

class FakeYears implements ClassDashYears {
  List<ClassDashYear> years;
  int? students;
  final asked = <String>[];

  FakeYears({
    this.years = const [ClassDashYear(id: 'ay-0', name: '2025-2026')],
    this.students = 297,
  });

  @override
  Future<List<ClassDashYear>> pastYears(String currentYearId) async => years;

  @override
  Future<int?> studentsOf(String yearId) async {
    asked.add(yearId);
    return students;
  }
}

void main() {
  test('compare à la dernière année passée seulement (TB3)', () async {
    final years = FakeYears(
      years: const [
        ClassDashYear(id: 'ay-0', name: '2025-2026'),
        ClassDashYear(id: 'ay-00', name: '2024-2025'),
      ],
    );
    final cubit = ClassesDashCubit(years);
    addTearDown(cubit.close);
    await cubit.loadYears('ay-1');
    await cubit.loadYears('ay-1');
    expect(cubit.state.lastYearStudents, 297);
    expect(years.asked, ['ay-0']);
  });

  test('sans année passée, rien à comparer', () async {
    final years = FakeYears(years: const []);
    final cubit = ClassesDashCubit(years);
    addTearDown(cubit.close);
    await cubit.loadYears('ay-1');
    expect(cubit.state.lastYearStudents, isNull);
    expect(years.asked, isEmpty);
  });

  test('un seul cycle déplié à la fois (TB4)', () {
    final cubit = ClassesDashCubit(FakeYears())..toggleCycle('primaire');
    addTearDown(cubit.close);
    cubit.toggleCycle('cteb');
    expect(cubit.state.openCycle, 'cteb');
    cubit.toggleCycle('cteb');
    expect(cubit.state.openCycle, isNull);
  });

  test('l\'adresse fait l\'aller-retour (TB14)', () async {
    final from = ClassesDashCubit(FakeYears());
    addTearDown(from.close);
    await from.loadYears('ay-1');
    from
      ..selectYear('ay-0')
      ..toggleCycle('cteb')
      ..showChart('humanites')
      ..filterCycle('primaire')
      ..search('ngalula ')
      ..sortBy(ClassDashSort.name)
      ..setSize(20)
      ..goTo(2);
    final to = ClassesDashCubit(FakeYears());
    addTearDown(to.close);
    to.applyLocation(ClassesDashCubit.locationOf(from.state));
    await to.loadYears('ay-1');
    expect(to.state, from.state);
  });

  test('l\'état d\'arrivée ne met rien dans l\'adresse', () {
    expect(
      ClassesDashCubit.locationOf(const ClassesDashState()).values,
      everyElement(isNull),
    );
  });

  test('une adresse fausse retombe sur les valeurs par défaut', () async {
    final cubit = ClassesDashCubit(FakeYears());
    addTearDown(cubit.close);
    cubit.applyLocation({
      ClassesDashCubit.yearParam: 'autre-ecole',
      ClassesDashCubit.sortParam: 'x-asc',
      ClassesDashCubit.pageParam: '-4',
      ClassesDashCubit.sizeParam: '7',
    });
    await cubit.loadYears('ay-1');
    expect(cubit.state.yearId, isNull);
    expect(cubit.state.question, const ClassDashQuestion());
  });

  test('changer d\'année referme le cycle et revient page 1', () async {
    final cubit = ClassesDashCubit(FakeYears())
      ..toggleCycle('cteb')
      ..goTo(3)
      ..selectYear('ay-0');
    addTearDown(cubit.close);
    expect(cubit.state.openCycle, isNull);
    expect(cubit.state.question.page, 1);
    expect(cubit.state.isCurrentYear, isFalse);
  });

  test('« vs l’an dernier » se redemande tant qu’il manque (TB3)', () async {
    final years = FakeYears(students: null);
    final cubit = ClassesDashCubit(years);
    addTearDown(cubit.close);
    await cubit.loadYears('ay-1');
    years.students = 297;
    await cubit.retryLastYear();
    await cubit.retryLastYear();
    expect(cubit.state.lastYearStudents, 297);
    expect(years.asked, ['ay-0', 'ay-0']);
  });

  test('sans année passée, une année inconnue est écartée', () async {
    final cubit = ClassesDashCubit(FakeYears(years: const []));
    addTearDown(cubit.close);
    await cubit.loadYears('ay-1');
    cubit.applyLocation({ClassesDashCubit.yearParam: 'autre'});
    expect(cubit.state.yearId, isNull);
  });
}

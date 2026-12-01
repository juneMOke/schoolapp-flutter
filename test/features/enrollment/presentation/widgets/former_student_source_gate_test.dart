import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/former_student_source_reader.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/referential_pull_models.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/academic_info/former_student_source_gate.dart';

class _Reader implements FormerStudentSourceReader {
  final String? value;
  _Reader(this.value);
  @override
  Future<String?> formerStudentSource() async => value;
}

void main() {
  tearDown(() => GetIt.I.reset());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    const MaterialApp(home: FormerStudentSourceGate(child: Text('case'))),
  );

  testWidgets('module Réinscription : la case disparaît', (tester) async {
    GetIt.I.registerSingleton<FormerStudentSourceReader>(
      _Reader('REENROLLMENT_MODULE'),
    );
    await pump(tester);
    await tester.pump();
    expect(find.text('case'), findsNothing);
  });

  testWidgets('réglage « case » ou inconnu : la case reste', (tester) async {
    GetIt.I.registerSingleton<FormerStudentSourceReader>(_Reader('CHECKBOX'));
    await pump(tester);
    await tester.pump();
    expect(find.text('case'), findsOneWidget);
  });

  testWidgets('aucun lecteur enregistré : la case reste', (tester) async {
    await pump(tester);
    await tester.pump();
    expect(find.text('case'), findsOneWidget);
  });

  test('le référentiel lit la source sur l\'école ou sur le lot', () {
    expect(
      RefSchoolDto.fromJson({
        'id': 's',
        'name': 'École',
        'formerStudentSource': 'REENROLLMENT_MODULE',
      }).formerStudentSource,
      'REENROLLMENT_MODULE',
    );
  });
}

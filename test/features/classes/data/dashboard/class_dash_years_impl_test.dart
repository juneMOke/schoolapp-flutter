import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_past_year_source.dart';
import 'package:school_app_flutter/features/classes/data/dashboard/class_dash_years_impl.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board_repository.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_past_years_reader.dart';

import '../../presentation/dashboard/class_dash_samples.dart';

class _Reader extends Mock implements RecoveryPastYearsReader {}

class _Kept extends Mock implements ClassesPastYearSource {}

class _Boards extends Mock implements ClassesBoardRepository {}

void main() {
  late _Reader reader;
  late _Kept kept;
  late _Boards boards;
  late ClassDashYearsImpl years;
  final at = DateTime(2026, 12, 20);

  setUp(() {
    reader = _Reader();
    kept = _Kept();
    boards = _Boards();
    years = ClassDashYearsImpl(years: reader, kept: kept, boards: boards);
  });

  test('la copie gardée évite le tirage', () async {
    when(
      () => kept.read('ay-0'),
    ).thenAnswer((_) async => (sampleBoard(), at.millisecondsSinceEpoch));
    expect(await years.studentsOf('ay-0'), 324);
    verifyNever(() => boards.readPast(any()));
  });

  test('sans copie, l\'année est tirée du serveur', () async {
    when(() => kept.read('ay-0')).thenAnswer((_) async => null);
    when(() => boards.readPast('ay-0')).thenAnswer(
      (_) async => Right(
        PastYearBoard(board: sampleBoard(), fetchedAt: at, isFresh: true),
      ),
    );
    expect(await years.studentsOf('ay-0'), 324);
  });

  test('inconnue ou sans classe : rien, jamais zéro', () async {
    when(() => kept.read(any())).thenAnswer((_) async => null);
    when(
      () => boards.readPast(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    expect(await years.studentsOf('ay-0'), isNull);
    when(() => kept.read(any())).thenAnswer(
      (_) async => (
        const ClassesBoard(academicYearId: 'ay-0', cycles: []),
        at.millisecondsSinceEpoch,
      ),
    );
    expect(await years.studentsOf('ay-0'), isNull);
  });

  test('la liste des années en panne ne coûte que le choix', () async {
    when(() => reader.pastAcademicYears(any())).thenThrow(StateError('x'));
    expect(await years.pastYears('ay-1'), isEmpty);
  });
}

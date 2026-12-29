import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_column_widths.dart';

void main() {
  List<double?> widths(double max, {bool compact = false, bool split = true}) =>
      FirstEnrollmentColumnWidths.of(
        maxWidth: max,
        withCheck: true,
        compact: compact,
        split: split,
      );

  test('poste large : Classe, Tuteur et Dossier prennent la place libre', () {
    final w = widths(1400);
    expect(w[3]!, greaterThan(AppDimensions.feColClassroom));
    expect(
      w[4]! - AppDimensions.feColGuardian,
      w[3]! - AppDimensions.feColClassroom,
    );
    expect(
      w[5]! - AppDimensions.feColDossier,
      w[3]! - AppDimensions.feColClassroom,
    );
    expect(w[2], isNull);
  });

  test('très large : chaque colonne grandit au plus de feColGrowMax', () {
    final w = widths(2400);
    expect(w[3], AppDimensions.feColClassroom + AppDimensions.feColGrowMax);
  });

  test('étroit ou compact : les largeurs de base', () {
    expect(widths(900)[4], AppDimensions.feColGuardian);
    final compact = widths(2000, compact: true, split: false);
    expect(compact, [
      AppDimensions.feColCheck,
      null,
      AppDimensions.feColDossier,
      AppDimensions.feColActionsCompact,
    ]);
  });

  test('compact : un brouillon garde la place de « Reprendre »', () {
    final w = FirstEnrollmentColumnWidths.of(
      maxWidth: 640,
      withCheck: true,
      compact: true,
      split: false,
      withDraft: true,
    );
    expect(w.last, AppDimensions.feColActions);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/lists/first_enrollment_lists.dart';

import 'first_enrollment_harness.dart';

/// §6 : la carte « Listes » reste collée en haut quand la page défile.
void main() {
  late FirstEnrollmentHarness h;
  setUp(() => h = FirstEnrollmentHarness());
  tearDown(() => h.dispose());

  testWidgets('la carte « Listes » suit le défilement', (tester) async {
    await h.pump(tester, window: const Size(1440, 900));
    final nav = find.byType(FirstEnrollmentListsNav).hitTestable();
    final before = tester.getTopLeft(nav).dy;
    expect(before, greaterThan(AppSpacing.md));

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(nav).dy, moreOrLessEquals(AppSpacing.md));
  });
}

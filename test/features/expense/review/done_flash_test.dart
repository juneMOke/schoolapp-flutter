import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_done_veil.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

void main() {
  testWidgets('la décision acceptée se dit sur la ligne, puis s’efface', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            height: 80,
            child: ExpenseDoneFlash(gesture: ExpenseGesture.approve),
          ),
        ),
      ),
    );
    double opacity() => tester
        .widget<Opacity>(
          find.ancestor(
            of: find.textContaining('Approuvée'),
            matching: find.byType(Opacity),
          ),
        )
        .opacity;
    await tester.pump(const Duration(milliseconds: 400));
    expect(opacity(), 1);
    await tester.pumpAndSettle();
    expect(opacity(), 0);
  });
}

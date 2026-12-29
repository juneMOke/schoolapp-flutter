import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/widgets/eteelo_date_input.dart';

void main() {
  group('EteeloDateInput', () {
    BoxDecoration fieldDecoration(WidgetTester tester) {
      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      return container.decoration! as BoxDecoration;
    }

    testWidgets('en lecture (readOnly) : fond editable + date affichee', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          home: Scaffold(
            body: EteeloDateInput(
              label: 'Date de naissance',
              value: DateTime(2012, 5, 20),
              readOnly: true,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      // Pas de couleur particulière en lecture : fond = surface.
      expect(fieldDecoration(tester).color, equals(AppColors.surface));
      // La date reste affichée.
      expect(find.text('20/05/2012'), findsOneWidget);
    });

    testWidgets('une valeur hors des bornes ouvre le calendrier à la borne', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EteeloDateInput(
              label: 'Du',
              value: DateTime(2028, 7, 5),
              firstDate: DateTime.utc(2027, 9, 6),
              lastDate: DateTime.utc(2028, 6, 30),
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.tap(find.text('05/07/2028'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final dialog = tester.widget<DatePickerDialog>(
        find.byType(DatePickerDialog),
      );
      expect(dialog.initialDate, DateTime(2028, 6, 30));
    });

    testWidgets('desactive sans readOnly : garde le fond grise (surfaceAlt)', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          home: Scaffold(
            body: EteeloDateInput(
              label: 'Date de naissance',
              value: DateTime(2012, 5, 20),
              enabled: false,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(fieldDecoration(tester).color, equals(AppColors.surfaceAlt));
    });

    testWidgets(
      'au clavier : Tab allume le champ, Entrée ouvre le calendrier',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: EteeloDateInput(label: 'Date', onChanged: (_) {}),
            ),
          ),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(
          fieldDecoration(tester).border!.top.color,
          AppColors.bleuArdoise,
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.byType(DatePickerDialog), findsOneWidget);
      },
    );

    testWidgets('lecture seule : hors de la tabulation', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EteeloDateInput(
              label: 'Date',
              readOnly: true,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsNothing);
    });

    testWidgets('par défaut une date ne se retire pas ; avec un libellé, oui', (
      tester,
    ) async {
      DateTime? value = DateTime(2012, 5, 20);
      Future<void> pump({String? clearLabel}) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => EteeloDateInput(
                label: 'Date',
                value: value,
                clearLabel: clearLabel,
                onChanged: (date) => setState(() => value = date),
              ),
            ),
          ),
        ),
      );
      await pump();
      expect(find.byType(IconButton), findsNothing);

      await pump(clearLabel: 'Effacer');
      final clear = find.byTooltip('Effacer');
      expect(tester.getSize(clear), const Size(48, 48));
      await tester.tap(clear);
      await tester.pumpAndSettle();

      expect(value, isNull);
      expect(find.text('20/05/2012'), findsNothing);
      expect(clear, findsNothing);
    });
  });
}

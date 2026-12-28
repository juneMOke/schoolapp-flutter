import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/period_banners.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/days_between.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

Widget _host(Widget child) => MaterialApp(
  locale: const Locale('fr'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: Scaffold(body: child),
);

void main() {
  final calendar = SchoolCalendar(
    id: 'c',
    yearLabel: '2025-2026',
    status: CalendarStatus.published,
    startDate: DateTime.utc(2025, 9, 1),
    endDate: DateTime.utc(2026, 7, 3),
    framework: FrameworkState.integrated,
    revision: 1,
  );

  testWidgets('A23 : un férié dans la semaine porte son bandeau', (
    tester,
  ) async {
    final days = DaysBetween.compute(
      from: DateTime.utc(2026, 6, 29),
      to: DateTime.utc(2026, 7, 5),
      elements: [
        CalendarElement(
          id: 'f',
          source: CalendarSource.national,
          nature: CalendarNature.publicHoliday,
          title: 'Indépendance',
          startDate: DateTime.utc(2026, 6, 30),
          endDate: DateTime.utc(2026, 6, 30),
        ),
      ],
    );
    await tester.pumpWidget(
      _host(
        PeriodBanners(
          week: ClassCalendarWeek(days: days, calendar: calendar),
        ),
      ),
    );
    expect(find.textContaining('Jour férié · Indépendance'), findsOneWidget);
    expect(find.textContaining('1 jour cette semaine'), findsOneWidget);
    expect(days[1].isClosed, isTrue);
  });

  testWidgets('R20 : hors année, la rentrée est annoncée', (tester) async {
    await tester.pumpWidget(
      _host(
        PeriodBanners(
          week: ClassCalendarWeek(
            days: const [],
            nextStart: DateTime.utc(2026, 9, 7),
          ),
        ),
      ),
    );
    expect(find.text('Hors année scolaire'), findsOneWidget);
    expect(find.textContaining('rentrée le'), findsOneWidget);
  });

  test('sans aucun calendrier publié, on ne dit pas « hors année »', () {
    expect(PeriodBanners.speaks(const ClassCalendarWeek(days: [])), isFalse);
    expect(
      PeriodBanners.speaks(
        const ClassCalendarWeek(days: [], schoolHasCalendar: true),
      ),
      isTrue,
    );
  });

  testWidgets('un examen suspend les cours et porte son bandeau, avec les '
      'jours qu’il touche', (tester) async {
    final days = DaysBetween.compute(
      from: DateTime.utc(2026, 12, 21),
      to: DateTime.utc(2026, 12, 27),
      elements: [
        CalendarElement(
          id: 'x',
          source: CalendarSource.school,
          nature: CalendarNature.exam,
          title: 'Premier semestre',
          startDate: DateTime.utc(2026, 12, 21),
          endDate: DateTime.utc(2026, 12, 30),
        ),
        CalendarElement(
          id: 'n',
          source: CalendarSource.national,
          nature: CalendarNature.publicHoliday,
          title: 'Noël',
          startDate: DateTime.utc(2026, 12, 25),
          endDate: DateTime.utc(2026, 12, 25),
        ),
      ],
    );
    await tester.pumpWidget(
      _host(
        PeriodBanners(
          week: ClassCalendarWeek(days: days, calendar: calendar),
        ),
      ),
    );
    expect(find.text('Examens · Premier semestre'), findsOneWidget);
    // Noël ne compte pas parmi les jours d'examen.
    expect(
      find.text(
        '5 jours cette semaine · du 21 décembre au 30 décembre · '
        'pas de cours',
      ),
      findsOneWidget,
    );
    expect(find.text('Jour férié · Noël'), findsOneWidget);
  });
}

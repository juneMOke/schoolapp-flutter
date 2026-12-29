import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_refusal.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_rights.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendars_list.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/calendar_online_dialogs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../test_helpers/reference_formats.dart';
import 'calendars_demo.dart';

const _direction = CalendarRights(
  writableNatures: {CalendarNature.schoolLife},
  canPublish: true,
);

/// La création attend [gate] : le temps d'un double appui.
class _Slow extends DemoCalendars {
  final gate = Completer<void>();

  @override
  Future<Either<Failure, SchoolCalendar>> create(
    String yearLabel, {
    String? id,
  }) async {
    final result = await super.create(yearLabel);
    await gate.future;
    return result;
  }
}

/// Le serveur a créé le calendrier, la réponse s'est perdue.
class _Lost extends DemoCalendars {
  @override
  Future<Either<Failure, SchoolCalendar>> create(
    String yearLabel, {
    String? id,
  }) async {
    await super.create(yearLabel);
    return const Left(NetworkFailure());
  }
}

Future<SchoolCalendarCubit> _pump(
  WidgetTester tester,
  DemoCalendars repo, {
  Size? window = const Size(1280, 1400),
  bool still = true,
}) async {
  if (window != null) setTestWindow(tester, window);
  final cubit = await repo.cubit();
  addTearDown(cubit.close);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: page!,
      ),
      home: Scaffold(
        body: BlocBuilder<SchoolCalendarCubit, SchoolCalendarState>(
          bloc: cubit,
          builder: (context, state) => SingleChildScrollView(
            child: SchoolCalendarsList(
              state: state,
              cubit: cubit,
              rights: _direction,
              online: true,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// La réussite tient un instant, puis la fenêtre se ferme.
Future<void> _confirmed(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

void main() {
  group('CA7 : créer en deux étapes', () {
    testWidgets('l’année, la vérification, puis le brouillon ouvert', (
      tester,
    ) async {
      final repo = DemoCalendars();
      final cubit = await _pump(tester, repo);
      await _tap(tester, 'Nouveau calendrier');
      expect(find.text('NOUVEAU CALENDRIER · ÉTAPE 1 SUR 2'), findsOneWidget);
      expect(find.text('Cadre national pas encore publié'), findsOneWidget);
      await _tap(tester, 'Continuer');
      expect(find.text("0 pour l'instant"), findsOneWidget);
      expect(find.textContaining('démarre vide'), findsOneWidget);
      await _tap(tester, 'Étape précédente');
      await _tap(tester, 'Continuer');
      await tester.tap(find.text('Créer le brouillon'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Brouillon 2028-2029 créé'), findsOneWidget);
      await _confirmed(tester);
      expect(find.byType(NewCalendarDialog), findsNothing);
      expect(repo.calls, ['create 2028-2029']);
      expect(cubit.state.openYear, '2028-2029');
    });

    testWidgets('CA10 : un double appui n’envoie qu’une fois', (tester) async {
      final repo = _Slow();
      await _pump(tester, repo);
      await _tap(tester, 'Nouveau calendrier');
      await _tap(tester, 'Continuer');
      final create = find.widgetWithText(EteeloButton, 'Créer le brouillon');
      await tester.tap(create);
      await tester.tap(create, warnIfMissed: false);
      await tester.pump();
      // La fenêtre ne se ferme pas pendant l'envoi.
      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      expect(find.byType(NewCalendarDialog), findsOneWidget);
      repo.gate.complete();
      await _confirmed(tester);
      expect(repo.calls, hasLength(1));
    });

    testWidgets('CA10 : réponse perdue, le calendrier est là : réussi', (
      tester,
    ) async {
      final cubit = await _pump(tester, _Lost());
      await _tap(tester, 'Nouveau calendrier');
      await _tap(tester, 'Continuer');
      await tester.tap(find.text('Créer le brouillon'));
      await _confirmed(tester);
      expect(cubit.state.openYear, '2028-2029');
    });

    testWidgets('un échec se lit dans la fenêtre, qui reste', (tester) async {
      final repo = DemoCalendars()..createFailure = const NetworkFailure();
      await _pump(tester, repo);
      await _tap(tester, 'Nouveau calendrier');
      await _tap(tester, 'Continuer');
      await _tap(tester, 'Créer le brouillon');
      expect(find.textContaining('Pas de réponse du serveur'), findsOneWidget);
      expect(find.byType(NewCalendarDialog), findsOneWidget);
    });

    testWidgets('aucune année libre : « Continuer » éteint', (tester) async {
      await _pump(tester, DemoCalendars()..years = const []);
      await _tap(tester, 'Nouveau calendrier');
      expect(find.textContaining('Aucune année ne peut'), findsOneWidget);
      final next = tester.widget<EteeloButton>(
        find.widgetWithText(EteeloButton, 'Continuer'),
      );
      expect(next.onPressed, isNull);
    });
  });

  group('CA8, CA9 : dupliquer', () {
    DemoCalendars free() {
      final repo = DemoCalendars();
      return repo..calendars = [repo.calendars.first];
    }

    testWidgets('les deux cases, puis le brouillon ouvert', (tester) async {
      final repo = free();
      final cubit = await _pump(tester, repo);
      await _tap(tester, 'Dupliquer pour 2027-2028');
      expect(find.text('DEPUIS 2026-2027'), findsOneWidget);
      expect(find.textContaining('6 éléments'), findsOneWidget);
      expect(find.textContaining('4 fenêtres'), findsOneWidget);
      expect(
        find.textContaining('décalées de 52 semaines', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('2026-2027 reste en vigueur', findRichText: true),
        findsOneWidget,
      );
      await tester.tap(find.text('Dupliquer'));
      await tester.pump();
      await tester.pump();
      expect(find.text('7 éléments à vérifier'), findsOneWidget);
      await _confirmed(tester);
      expect(repo.calls, ['duplicate 2026-2027 4']);
      expect(cubit.state.openYear, '2027-2028');
    });

    testWidgets('une seule case ; aucune : bouton éteint', (tester) async {
      final repo = free();
      await _pump(tester, repo);
      await _tap(tester, 'Dupliquer pour 2027-2028');
      EteeloButton button() => tester.widget<EteeloButton>(
        find.widgetWithText(EteeloButton, 'Dupliquer'),
      );
      await _tap(tester, "Événements de l'école");
      expect(button().onPressed, isNotNull);
      await _tap(tester, "Fenêtres d'interrogations");
      expect(button().onPressed, isNull);
      await _tap(tester, "Fenêtres d'interrogations");
      await tester.tap(find.text('Dupliquer'));
      await _confirmed(tester);
      expect(repo.calls, ['duplicate 2026-2027 1']);
    });
  });

  group('CA11 : supprimer un brouillon', () {
    Future<void> ask(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();
      await _tap(tester, 'Supprimer le brouillon');
    }

    testWidgets('confirmé : la carte sort et la liste se relit', (
      tester,
    ) async {
      final repo = DemoCalendars();
      await _pump(tester, repo);
      await ask(tester);
      expect(find.text('Supprimer le brouillon 2027-2028 ?'), findsOneWidget);
      expect(find.textContaining('10 éléments internes'), findsWidgets);
      await _tap(tester, 'Supprimer le brouillon');
      expect(repo.deletedDrafts.single.yearLabel, '2027-2028');
      expect(find.text('2027-2028'), findsNothing);
      expect(find.text('Brouillon 2027-2028 supprimé'), findsOneWidget);
    });

    testWidgets('gardé : rien ne part', (tester) async {
      final repo = DemoCalendars();
      await _pump(tester, repo);
      await ask(tester);
      await _tap(tester, 'Garder le brouillon');
      expect(repo.deletedDrafts, isEmpty);
      expect(find.text('2027-2028'), findsOneWidget);
    });

    testWidgets('refusé : la raison se lit, le brouillon reste', (
      tester,
    ) async {
      final repo = DemoCalendars()
        ..deleteDraftResult = Left(
          CalendarRefusalFailure(CalendarRefusal.values.first),
        );
      await _pump(tester, repo);
      await ask(tester);
      await _tap(tester, 'Supprimer le brouillon');
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
      expect(repo.calendars, hasLength(5));
    });
  });

  group('MQ12 : le mouvement', () {
    testWidgets('la carte supprimée glisse avant de quitter la liste', (
      tester,
    ) async {
      await _pump(tester, DemoCalendars(), still: false);
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();
      await _tap(tester, 'Supprimer le brouillon');
      final card = find.text('2027-2028');
      final start = tester.getTopLeft(card).dx;
      await tester.tap(find.text('Supprimer le brouillon'));
      // La fenêtre redescend, la carte part.
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.getTopLeft(card).dx, greaterThan(start));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(card, findsNothing);
    });

    for (final (still, ms) in const [(false, 300), (true, 0)]) {
      testWidgets('le chevron des archives, mouvement réduit : $still', (
        tester,
      ) async {
        await _pump(tester, DemoCalendars(), still: still);
        final turn = tester.widget<AnimatedRotation>(
          find.byType(AnimatedRotation),
        );
        expect(turn.duration, Duration(milliseconds: ms));
      });
    }
  });

  testWidgets('CA4 : « Voir dans le calendrier » ouvre au jour de l’élément', (
    tester,
  ) async {
    final cubit = await _pump(tester, DemoCalendars());
    await _tap(tester, 'Nouvel An');
    // En lecture seule : ni modifier, ni supprimer, ni remplacer.
    expect(find.text('Modifier'), findsNothing);
    await _tap(tester, 'Voir dans le calendrier');
    expect(cubit.state.openYear, '2026-2027');
    expect(cubit.state.month, DateTime.utc(2027));
    expect(cubit.state.selectedDay, DateTime.utc(2027));
  });

  testWidgets('CA15 : écarter vide la liste des refus', (tester) async {
    final repo = DemoCalendars();
    repo.orphans = [repo.stored.first];
    final cubit = await _pump(tester, repo);
    await _tap(tester, 'Écarter');
    expect(repo.orphans, isEmpty);
    expect(cubit.state.orphans, isEmpty);
  });

  testAtReferenceFormats('les fenêtres', (tester, format) async {
    await _pump(tester, DemoCalendars(), window: null);
    await _tap(tester, 'Nouveau calendrier');
    await _tap(tester, 'Continuer');
    await _tap(tester, 'Étape précédente');
    await _tap(tester, 'Annuler');
    expect(find.byType(NewCalendarDialog), findsNothing);
  });
}

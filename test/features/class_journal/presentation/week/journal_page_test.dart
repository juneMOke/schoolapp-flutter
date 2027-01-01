import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_lesson.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_week_cubit.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_review.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_review_cubit.dart';
import 'package:school_app_flutter/features/class_journal/presentation/pages/journal_page.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/sheet/journal_sheet.dart';

import '../../../../helpers/capture_bench.dart';
import '../../../teacher_journals/teacher_journals_fixture.dart' show tjFormats;
import 'journal_week_bench.dart';

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Year extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

void main() {
  setUpAll(() => CaptureBench.realFonts = true);

  late JournalWeekBench bench;
  late JournalWeekCubit cubit;
  late MemoryReview review;

  setUp(() {
    bench = JournalWeekBench();
    cubit = bench.cubit();
    review = MemoryReview();
  });

  Widget page({bool editable = true}) {
    final auth = _Auth();
    when(
      () => auth.state,
    ).thenReturn(const AuthState(status: AuthStatus.authenticated));
    final year = _Year();
    when(() => year.state).thenReturn(
      AcademicYearContextState(
        status: AcademicYearContextLoadStatus.success,
        context: AcademicYearContext(
          academicYear: JournalWeekBench.year,
          schoolLevelGroups: const [],
        ),
      ),
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<AcademicYearContextBloc>.value(value: year),
        BlocProvider<JournalWeekCubit>.value(value: cubit),
        BlocProvider<JournalReviewCubit>.value(value: review),
      ],
      child: Scaffold(body: JournalPage(editable: editable)),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(1440, 900),
    double scale = 1,
    bool editable = true,
  }) async {
    await CaptureBench.pump(
      tester,
      page(editable: editable),
      size: size,
      textScale: scale,
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await settle(tester);
  }

  /// La page se démonte avec ses minuteurs.
  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    unawaited(cubit.close());
    await tester.pump(AppMotion.crsJnUndo);
  }

  String idOf(String cours, String slot) =>
      JournalWeekBench.id(cours, JournalWeekBench.wednesday, slot);

  /// Mercredi visé, une remarque de journée, une sur la séance de 7A, une
  /// autre lundi, et deux séances rappelées.
  JournalReview reviewed() {
    final at = DateTime(2026, 10, 14, 10);
    final monday = DateTime(2026, 10, 12);
    ReviewRemark remark(
      String id,
      DateTime day,
      String text, {
      String? cours,
      String? slotId,
      List<ReviewReply> replies = const [],
    }) => ReviewRemark(
      id: id,
      day: day,
      coursId: cours,
      timeSlotId: slotId,
      text: text,
      by: 'A. Kabila',
      at: at,
      replies: replies,
    );
    return JournalReview(
      visas: {JournalWeekBench.wednesday: (by: 'A. Kabila', at: at)},
      remarks: [
        remark('jour', JournalWeekBench.wednesday, 'Complétez la 4e heure.'),
        remark(
          'seance',
          JournalWeekBench.wednesday,
          'Précisez le devoir donné.',
          cours: k7A,
          slotId: slot(3),
          replies: [
            ReviewReply(
              id: 'rep',
              text: 'C\'est noté.',
              at: at,
              syncState: RecordSyncState.pending,
            ),
          ],
        ),
        remark('lundi', monday, 'Très bien.'),
      ],
      reminders: [
        ReviewReminder(
          id: 'rl',
          text: 'Merci de compléter avant samedi.',
          by: 'A. Kabila',
          at: at,
          sessions: [
            RemindedSession(
              coursId: k8A,
              timeSlotId: slot(2),
              day: DateTime(2026, 10, 13),
            ),
          ],
        ),
      ],
    );
  }

  testWidgets('le visa, les remarques et la relance se lisent', (tester) async {
    review.show(reviewed());
    await open(tester);

    expect(find.textContaining('Visée par A. Kabila'), findsOneWidget);
    expect(find.text('Complétez la 4e heure.'), findsOneWidget);
    expect(find.textContaining('1 séance à remplir'), findsWidgets);
    expect(review.read, ['jour']);

    await tap(tester, find.text('Répondre'));
    await tester.enterText(find.byType(EditableText).last, 'C\'est fait');
    await tap(tester, find.text('Répondre').last);
    expect(review.replies, [('jour', 'C\'est fait')]);

    await tap(tester, find.text('Y aller'));
    expect(cubit.state.selected, DateTime(2026, 10, 13));
    await leave(tester);
  });

  testWidgets('visée : la séance remplie se lit, la manquante se remplit', (
    tester,
  ) async {
    review.show(reviewed());
    await open(tester);
    expect(find.text('Remplir'), findsOneWidget);

    cubit.openSeance(idOf(k7A, slot(3)), window: JournalWindowMode.write);
    await settle(tester);
    expect(find.text('Précisez le devoir donné.'), findsOneWidget);
    expect(find.textContaining('gardée'), findsOneWidget);
    expect(review.read, contains('seance'));
    expect(find.byType(EditableText), findsNothing);
    expect(find.text('Modifier la séance'), findsNothing);
    await CaptureBench.shoot(tester, 'suivi_seance');
    await leave(tester);
  });

  for (final (name, size, scale) in tjFormats) {
    testWidgets('le suivi tient en $name', (tester) async {
      review.show(reviewed());
      await open(tester, size: size, scale: scale);
      expect(tester.takeException(), isNull);
      await CaptureBench.shoot(tester, 'suivi_$name');
      await leave(tester);
    });
  }

  testWidgets('« Remplir » puis « Annuler »', (tester) async {
    await open(tester);
    expect(find.text('Séances du jour'), findsOneWidget);
    expect(find.text('2 séances, 1 à remplir'), findsOneWidget);
    expect(find.text('1 sur 2 séances'), findsOneWidget);

    await tap(tester, find.text('Remplir'));
    expect(find.text('2 séances, tout est rempli'), findsOneWidget);
    expect(find.text('Journée complète'), findsOneWidget);
    expect(
      find.text('Séance de 10:20 remplie avec « Proportionnalité »'),
      findsOneWidget,
    );
    await CaptureBench.shoot(tester, 'jo_poste_rempli');

    await tester.tap(find.text('Annuler'));
    await settle(tester);
    expect(find.text('2 séances, 1 à remplir'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('la saisie s\'enregistre au fil de l\'eau', (tester) async {
    await open(tester);
    cubit.openSeance(idOf(k7B, slot(4)), window: JournalWindowMode.write);
    await settle(tester);
    expect(find.text('Remplir la séance'), findsOneWidget);

    await tap(tester, find.text('Écrire librement'));
    expect(find.text('Il manque l\'objectif et le contenu.'), findsOneWidget);
    expect(bench.journal.saved, isEmpty);

    await tester.enterText(find.byType(EditableText).at(0), 'Réviser');
    await tester.pump(AppMotion.autosaveDebounce);
    await settle(tester);
    expect(bench.journal.saved.single.fields.objectif, 'Réviser');
    expect(find.text('Il manque le contenu.'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).at(1), 'Les fractions');
    // Fermée avant la pause : rien ne se perd.
    await tap(tester, find.text('Terminé'));
    expect(bench.journal.saved.last.fields.contenu, 'Les fractions');
    expect(cubit.state.seanceId, isNull);
    await settle(tester);
    expect(find.text('2 séances, tout est rempli'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('partir du chapitre écrit la séance', (tester) async {
    await open(tester);
    cubit.openSeance(idOf(k7B, slot(4)), window: JournalWindowMode.write);
    await settle(tester);
    await tap(tester, find.text('Reprendre le chapitre 7 : Proportionnalité'));

    final saved = bench.journal.saved.last;
    expect(saved.chapitreId, 'ch-7b');
    expect(saved.fields.strategie, 'Jeu de rôle, Exposé magistral');
    expect(find.text('Modifier la séance'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('la leçon se choisit, se termine, et se lit', (tester) async {
    bench.lessons = lessonsOf7B;
    await open(tester);
    cubit.openSeance(idOf(k7B, slot(4)), window: JournalWindowMode.write);
    await settle(tester);
    await tap(tester, find.text('Reprendre le chapitre 7 : Proportionnalité'));
    final taken = bench.journal.saved.last;
    expect(taken.lesson, const JournalLesson('l2'), reason: 'la 1 est faite');
    expect(taken.fields.contenu, 'Prendre 1/2 d\'un tout');
    expect(taken.fields.objectif, 'Partager');

    await tap(tester, find.text('Leçon terminée avec cette séance'));
    await tester.pump(AppMotion.autosaveDebounce);
    await settle(tester);
    expect(
      bench.journal.saved.last.lesson,
      const JournalLesson('l2', done: true),
    );

    cubit.setWindow(JournalWindowMode.read);
    await settle(tester);
    expect(find.text('Chapitre 7, leçon 2 sur 3'), findsWidgets);
    expect(find.text('Leçon terminée'), findsWidgets);
    await leave(tester);
  });

  testWidgets('modifier une séance garde sa leçon', (tester) async {
    bench.lessons = lessonsOf7B;
    final seance = bench.entryOn(
      k7B,
      slot(4),
      lesson: const JournalLesson('l3', done: true),
    );
    await open(tester);
    cubit.openSeance(seance, window: JournalWindowMode.write);
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Autre objectif');
    await tester.pump(AppMotion.autosaveDebounce);
    await settle(tester);
    expect(
      bench.journal.saved.single.lesson,
      const JournalLesson('l3', done: true),
    );
    await leave(tester);
  });

  testWidgets('copier l\'autre classe prévient, et laisse l\'observation', (
    tester,
  ) async {
    bench.write(
      k7A,
      JournalWeekBench.wednesday,
      slot(3),
      JournalWeekBench.written.copyWith(observation: 'Classe agitée'),
    );
    await open(tester);
    cubit.openSeance(idOf(k7B, slot(4)), window: JournalWindowMode.write);
    await settle(tester);
    expect(find.textContaining('Elle porte sur « Fractions »'), findsOneWidget);

    await tap(tester, find.text('Copier la séance de 7e CTEB A'));
    final saved = bench.journal.saved.last;
    expect(saved.coursId, k7B);
    expect(saved.fields.contenu, 'Fractions : addition et soustraction');
    expect(saved.fields.observation, isEmpty);
    // Le chapitre de l'autre classe n'existe pas ici.
    expect(saved.chapitreId, isNull);
    await leave(tester);
  });

  testWidgets('« Vider » demande, puis rend la séance vide', (tester) async {
    await open(tester);
    cubit.openSeance(idOf(k7A, slot(3)), window: JournalWindowMode.write);
    await settle(tester);
    await tap(tester, find.byTooltip('Vider la séance'));
    expect(
      find.text('Effacer tout le contenu de cette séance ?'),
      findsOneWidget,
    );
    expect(bench.journal.saved, isEmpty);

    await tap(tester, find.text('Vider la séance').last);
    expect(bench.journal.saved.single.fields, JournalFields.empty);
    expect(find.text('Écrire librement'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('lecture : d\'une séance à l\'autre', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('Voir le détail').first);
    expect(find.text('À la fin de la séance, l\'élève doit'), findsOneWidget);
    expect(find.text('1 sur 2'), findsOneWidget);

    await tap(tester, find.byTooltip('Séance suivante'));
    expect(
      find.text('Rien n\'est encore écrit pour cette séance.'),
      findsOneWidget,
    );
    expect(cubit.state.seance?.coursId, k7B);
    await leave(tester);
  });

  testWidgets('lecture seule : aucun geste d\'écriture', (tester) async {
    await open(tester, editable: false);
    expect(find.text('Remplir'), findsNothing);
    expect(find.byTooltip('Modifier'), findsNothing);
    expect(find.text('Enregistrement automatique'), findsNothing);

    await tap(tester, find.byTooltip('Voir le détail').first);
    expect(find.text('Modifier'), findsNothing);
    expect(find.text('Fermer'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('sans cours ce jour, sans cours du tout, en échec', (
    tester,
  ) async {
    await open(tester);
    cubit.select(DateTime(2026, 10, 17));
    await settle(tester);
    expect(find.text('Séances du jour'), findsNothing);
    await CaptureBench.shoot(tester, 'jo_poste_jourvide');
    await leave(tester);

    bench.withCourses = false;
    cubit = bench.cubit();
    await open(tester);
    expect(find.text('Aucun cours pour le moment'), findsOneWidget);
    await leave(tester);

    bench.failure = const StorageFailure('ko');
    cubit = bench.cubit();
    await open(tester);
    expect(find.text('Réessayer'), findsOneWidget);
    await leave(tester);
  });

  const formats = [
    ('tel', Size(360, 740), 1.0),
    ('tel13', Size(360, 740), 1.3),
    ('paysage', Size(740, 360), 1.0),
    ('t7', Size(600, 960), 1.0),
    ('t7l', Size(960, 600), 1.0),
    ('t10', Size(800, 1280), 1.0),
    ('t10l', Size(1280, 800), 1.0),
    ('poste', Size(1440, 900), 1.0),
    ('poste13', Size(1440, 900), 1.3),
    ('grand', Size(1920, 1080), 1.0),
  ];
  for (final (name, size, scale) in formats) {
    testWidgets('tient en $name', (tester) async {
      bench.lessons = {...lessonsOf7B, k7A: lessonsOf7B[k7B]!};
      bench.entryOn(
        k7A,
        slot(3),
        lesson: const JournalLesson('l2', done: true),
      );
      await open(tester, size: size, scale: scale);
      Future<void> shoot(String key) async {
        expect(tester.takeException(), isNull, reason: '$name $key');
        await CaptureBench.shoot(tester, 'jo_${name}_$key');
      }

      expect(find.byType(AppPageBackground), findsOneWidget);
      await shoot('jour');
      cubit.setMode(JournalViewMode.cahier);
      await settle(tester);
      expect(
        find.byType(JournalSheet),
        size.width < 600 ? findsNothing : findsOneWidget,
      );
      await shoot('cahier');
      cubit
        ..setMode(JournalViewMode.seances)
        ..select(DateTime(2026, 10, 15));
      await settle(tester);
      await shoot('demain');
      cubit
        ..goToday()
        ..openSeance(idOf(k7A, slot(3)));
      await settle(tester);
      await shoot('lecture');
      cubit.openSeance(idOf(k7B, slot(4)), window: JournalWindowMode.write);
      await settle(tester);
      await shoot('depart');
      cubit.openSeance(idOf(k7A, slot(3)), window: JournalWindowMode.write);
      await settle(tester);
      await shoot('saisie');
      await leave(tester);
    });
  }

  testWidgets('écrite ailleurs, fenêtre ouverte : la séance s\'affiche', (
    tester,
  ) async {
    await open(tester);
    cubit.openSeance(idOf(k7B, slot(4)), window: JournalWindowMode.write);
    await settle(tester);
    expect(find.text('Écrire librement'), findsOneWidget);

    bench.write(
      k7B,
      JournalWeekBench.wednesday,
      slot(4),
      JournalWeekBench.written,
      at: bench.instant,
    );
    await cubit.refresh();
    await settle(tester);
    expect(find.text('Écrire librement'), findsNothing);
    expect(find.text('Fractions : addition et soustraction'), findsWidgets);

    // Une version plus récente encore remplace l'éditeur au repos.
    bench.write(
      k7B,
      JournalWeekBench.wednesday,
      slot(4),
      JournalWeekBench.written.copyWith(contenu: 'Repris au téléphone'),
      at: bench.instant.add(const Duration(minutes: 1)),
    );
    await cubit.refresh();
    await settle(tester);
    expect(find.text('Repris au téléphone'), findsWidgets);
    expect(bench.journal.saved, isEmpty);
    await leave(tester);
  });

  testWidgets('4 000 caractères au plus par rubrique', (tester) async {
    await open(tester);
    cubit.openSeance(idOf(k7B, slot(4)), window: JournalWindowMode.write);
    await settle(tester);
    await tap(tester, find.text('Écrire librement'));
    await tester.enterText(find.byType(EditableText).at(1), 'a' * 4100);
    await tester.pump(AppMotion.autosaveDebounce);
    await settle(tester);
    expect(bench.journal.saved.last.fields.contenu, hasLength(4000));
    await leave(tester);
  });
}

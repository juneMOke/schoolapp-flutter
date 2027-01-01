import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/teacher_journals/data/teacher_journals_repository_impl.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_status.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/repositories/teacher_journals_repository.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_sheet_cubit.dart';

class _Repository extends Mock implements TeacherJournalsRepository {}

class _Server implements HttpClientAdapter {
  Object? answer;
  int status = 200;
  late RequestOptions asked;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    asked = options;
    return ResponseBody.fromString(
      answer == null ? '' : jsonEncode(answer),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

/// La forme rendue par le serveur (`JournauxSemaineDto`).
Map<String, Object?> _weekJson() => {
  'aujourdhui': '2026-10-14',
  'lundi': '2026-10-12',
  'totaux': {
    'enseignants': 1,
    'aRelancer': 1,
    'aViser': 0,
    'remplies': 1,
    'dues': 2,
    'reponsesALire': 3,
  },
  'enseignants': [
    {
      'teacherId': 't1',
      'nom': 'Anne Kashala',
      'sexe': 'F',
      'matieres': ['Mathématiques'],
      'cours': 2,
      'coursEnRetard': 1,
      'remplies': 1,
      'dues': 2,
      'jours': [
        {
          'date': '2026-10-12',
          'etat': 'VISED',
          'attendues': 1,
          'remplies': 1,
          'visa': {'par': 'MOKE Junior', 'le': '2026-10-13T08:00:00Z'},
          'modifieeDepuisVisa': true,
        },
        {
          'date': '2026-10-13',
          'etat': 'INCOMPLETE',
          'attendues': 1,
          'remplies': 0,
          'visa': null,
          'modifieeDepuisVisa': false,
        },
        {'date': '2026-10-14', 'etat': 'ETAT_INCONNU'},
      ],
      'manquantes': [
        {
          'coursId': 'c1',
          'date': '2026-10-13',
          'timeSlotId': 's1',
          'debut': '11:10:00',
          'branche': 'Mathématiques',
          'classe': '8e A',
        },
      ],
      'relance': null,
      'relanceeAujourdhui': false,
    },
    {'nom': 'sans identifiant'},
  ],
};

void main() {
  group('serveur', () {
    late _Server server;
    late TeacherJournalsRepositoryImpl repository;
    const root = '/api/v1/academics/journaux';

    setUp(() {
      server = _Server();
      repository = TeacherJournalsRepositoryImpl(
        dio: Dio(BaseOptions(baseUrl: 'http://ecole.test'))
          ..httpClientAdapter = server,
        extras: const {'requiredAuth': true},
      );
    });

    test('la semaine en cours : rien à demander, tout à lire', () async {
      server.answer = _weekJson();
      final week = (await repository.week()).getOrElse(
        () => throw StateError('échec'),
      );
      expect(server.asked.path, root);
      expect(server.asked.queryParameters, isEmpty);
      expect(week.unreadReplies, 3);
      final teacher = week.teachers.single;
      expect(teacher.lateCourses, 1);
      expect(teacher.missing.single.start, '11:10');
      // Un état que l'app ne connaît pas s'écarte, sans perdre la semaine.
      expect(teacher.days, hasLength(2));
      expect(teacher.days.first.state, JournalDayState.visaed);
      expect(teacher.days.first.changedSinceVisa, isTrue);
      expect(teacher.days.first.visa?.by, 'MOKE Junior');
    });

    test('une autre semaine, un visa posé puis retiré', () async {
      server.answer = _weekJson();
      await repository.week(monday: DateTime(2026, 10, 5));
      expect(server.asked.queryParameters, {'semaine': '2026-10-05'});

      server.answer = {'par': 'MOKE Junior', 'le': '2026-10-14T08:00:00Z'};
      final visa = await repository.sign('t1', DateTime(2026, 10, 12));
      expect(server.asked.method, 'PUT');
      expect(server.asked.path, '$root/t1/visas/2026-10-12');
      expect(visa.isRight(), isTrue);

      server
        ..answer = null
        ..status = 204;
      final removed = await repository.unsign('t1', DateTime(2026, 10, 12));
      expect(server.asked.method, 'DELETE');
      expect(removed.isRight(), isTrue);
    });

    test('la fiche : séances, leçon, remarques et avancement', () async {
      server.answer = {
        'aujourdhui': '2026-10-14',
        'lundi': '2026-10-12',
        'enseignant': (_weekJson()['enseignants']! as List).first,
        'journalEvaluationRequiredFrom': null,
        'jours': [
          {
            'date': '2026-10-12',
            'etat': 'COMPLETE',
            'attendues': 1,
            'remplies': 1,
            'modifieeDepuisVisa': false,
            'lignes': [
              {
                'coursId': 'c1',
                'classroomId': 'k1',
                'branche': 'Mathématiques',
                'classroomLabel': '8e A',
                'inTimetable': true,
                'creneau': {
                  'id': 's1',
                  'slotOrder': 1,
                  'startTime': '07:30:00',
                  'endTime': '08:20:00',
                },
                'chapitreTitre': 'Fractions',
                'leconTitre': 'Comparer',
                'leconRang': 2,
                'leconsDuChapitre': 4,
                'entry': {
                  'id': 'e1',
                  'coursId': 'c1',
                  'date': '2026-10-12',
                  'timeSlotId': 's1',
                  'chapitreId': 'h1',
                  'leconId': 'l2',
                  'leconTerminee': true,
                  'objectif': 'Comparer deux fractions',
                  'contenu': 'Comparer',
                },
              },
            ],
            'remarques': [
              {
                'id': 'm1',
                'date': '2026-10-12',
                'coursId': 'c1',
                'timeSlotId': 's1',
                'texte': 'Bien rempli',
                'par': 'MOKE Junior',
                'le': '2026-10-13T08:00:00Z',
                'lueLe': null,
                'reponses': [
                  {'id': 'p1', 'texte': 'Merci', 'le': '2026-10-13T09:00:00Z'},
                ],
              },
            ],
          },
        ],
        'avancement': [
          {
            'coursId': 'c1',
            'classroomId': 'k1',
            'branche': 'Mathématiques',
            'classe': '8e A',
            'vu': 20,
            'attendu': 35,
            'enRetard': true,
          },
        ],
      };
      final sheet = (await repository.sheet(
        't1',
      )).getOrElse(() => throw StateError('échec'));
      expect(server.asked.path, '$root/t1');
      final day = sheet.openingDay!;
      final line = day.lines.single;
      expect(line.line.status, JournalStatus.filled);
      expect(line.rank, (rank: 2, count: 4, done: true));
      expect(day.remarksOn(line.line).single.replies.single.text, 'Merci');
      expect(day.dayRemarks, isEmpty);
      expect(sheet.courses.single.progress.late, isTrue);
    });

    test('relancer, répondre, marquer lue : ce qui part', () async {
      server.answer = {
        'resultats': [
          {'teacherId': 't1', 'resultat': 'SENT'},
          {'teacherId': 't2', 'resultat': 'ALREADY_TODAY'},
        ],
      };
      final results = (await repository.remind(
        id: 'r',
        monday: DateTime(2026, 10, 12),
        teacherIds: ['t1', 't2'],
        message: 'Merci',
      )).getOrElse(() => throw StateError('échec'));
      expect(server.asked.path, '$root/relances');
      expect(server.asked.data, {
        'id': 'r',
        'semaine': '2026-10-12',
        'teacherIds': ['t1', 't2'],
        'message': 'Merci',
      });
      expect(results['t2'], ReminderResult.alreadyToday);

      server
        ..answer = null
        ..status = 204;
      expect((await repository.markRead('p1')).isRight(), isTrue);
      expect(server.asked.path, '$root/reponses/p1/lue');
    });

    test('une réponse illisible est un échec, pas une semaine vide', () async {
      server.answer = {'lundi': '2026-10-12'};
      expect((await repository.week()).isLeft(), isTrue);
    });
  });

  group('cubit', () {
    late _Repository repository;
    late TeacherJournalsCubit cubit;
    final monday = DateTime(2026, 10, 12);
    TeacherJournalsWeek week(DateTime monday) =>
        TeacherJournalsWeek(today: DateTime(2026, 10, 14), monday: monday);

    setUp(() {
      repository = _Repository();
      when(() => repository.week(monday: any(named: 'monday'))).thenAnswer(
        (call) async =>
            Right(week(call.namedArguments[#monday] as DateTime? ?? monday)),
      );
      cubit = TeacherJournalsCubit(
        repository: repository,
        schoolToday: () => DateTime(2026, 10, 14),
      );
    });

    tearDown(() => cubit.close());

    test('quatre semaines en arrière, jamais en avant', () async {
      await cubit.load();
      expect(cubit.canGoForward, isFalse);
      cubit.shiftWeek(1);
      expect(cubit.state.monday, isNull);
      for (var i = 0; i < 4; i++) {
        expect(cubit.canGoBack, isTrue);
        cubit.shiftWeek(-1);
      }
      await pumpEventQueue();
      expect(cubit.state.monday, DateTime(2026, 9, 14));
      expect(cubit.canGoBack, isFalse);
      cubit.goToday();
      await pumpEventQueue();
      expect(cubit.state.week?.monday, monday);
    });

    test('changer vite de semaine : la dernière demande gagne', () async {
      await cubit.load();
      final slow = Completer<Either<Failure, TeacherJournalsWeek>>();
      final before = DateTime(2026, 10, 5);
      when(
        () => repository.week(monday: before),
      ).thenAnswer((_) => slow.future);
      cubit
        ..shiftWeek(-1)
        ..goToday();
      await pumpEventQueue();
      slow.complete(Right(week(before)));
      await pumpEventQueue();
      expect(cubit.state.week?.monday, monday);
    });

    test('une adresse hors bornes ramène à la semaine en cours', () async {
      cubit.follow(monday: DateTime(2026, 6, 8), view: JournalsView.toSign);
      expect(cubit.state.monday, isNull);
      expect(cubit.state.view, JournalsView.toSign);
      cubit.follow(monday: DateTime(2026, 10, 7), view: JournalsView.all);
      await pumpEventQueue();
      expect(cubit.state.monday, DateTime(2026, 10, 5));
    });

    test('viser relit la fiche ; un refus la laisse telle quelle', () async {
      final sheet = TeacherJournalSheet(
        today: monday,
        monday: monday,
        teacher: const TeacherJournal(teacherId: 't1', name: 'x'),
      );
      when(
        () => repository.sheet('t1', monday: any(named: 'monday')),
      ).thenAnswer((_) async => Right(sheet));
      final fiche = TeacherSheetCubit(repository)..show('t1', null);
      addTearDown(fiche.close);
      await pumpEventQueue();
      when(() => repository.sign('t1', monday)).thenAnswer(
        (_) async => Right(JournalGesture(by: 'x', at: DateTime.utc(2026))),
      );
      expect(await fiche.sign(monday), isNull);
      verify(() => repository.sheet('t1', monday: null)).called(2);
      when(
        () => repository.sign('t1', monday),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      expect(await fiche.sign(monday), isA<NetworkFailure>());
      expect(fiche.state.sheet, sheet);
      verifyNever(() => repository.sheet('t1', monday: null));
    });

    test('répondre coupé en route : le même envoi repart', () async {
      registerFallbackValue((
        id: '',
        teacherId: '',
        date: monday,
        courseId: null,
        timeSlotId: null,
        text: '',
      ));
      final reply = UnreadReply(
        id: 'r1',
        teacherId: 't1',
        name: 'x',
        date: monday,
        remark: 'a',
        text: 'b',
        at: DateTime.utc(2026),
      );
      when(() => repository.replies()).thenAnswer((_) async => Right([reply]));
      when(() => repository.remark(any())).thenAnswer(
        (_) async => Right(
          JournalRemark(
            id: 'n1',
            date: monday,
            text: 'c',
            at: DateTime.utc(2026),
          ),
        ),
      );
      when(
        () => repository.markRead('r1'),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      cubit.showView(JournalsView.replies);
      await pumpEventQueue();
      expect(await cubit.answer(reply, 'n1', 'c'), isA<NetworkFailure>());
      expect(cubit.state.replies, [reply]);
      when(
        () => repository.markRead('r1'),
      ).thenAnswer((_) async => const Right(unit));
      when(() => repository.replies()).thenAnswer((_) async => const Right([]));
      expect(await cubit.answer(reply, 'n1', 'c'), isNull);
      expect(cubit.state.replies, isEmpty);
    });

    test('ouvrir un jour d\'une autre semaine y emmène', () async {
      await cubit.load();
      cubit.openTeacher('t1', day: DateTime(2026, 10, 7));
      await pumpEventQueue();
      expect(cubit.state.monday, DateTime(2026, 10, 5));
      expect(cubit.canShow(DateTime(2026, 6, 8)), isFalse);
      cubit.shiftWeek(1);
      expect(cubit.state.teacherId, 't1');
      expect(cubit.state.day, isNull);
    });
  });
}

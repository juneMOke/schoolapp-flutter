import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/teacher_journals/data/teacher_journals_repository_impl.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/repositories/teacher_journals_repository.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';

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

    test('viser relit la semaine ; un refus la laisse telle quelle', () async {
      await cubit.load();
      when(() => repository.sign('t1', monday)).thenAnswer(
        (_) async => Right(JournalGesture(by: 'x', at: DateTime.utc(2026))),
      );
      expect(await cubit.sign('t1', monday), isNull);
      await pumpEventQueue();
      verify(() => repository.week(monday: null)).called(2);

      when(
        () => repository.sign('t1', monday),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      expect(await cubit.sign('t1', monday), isA<NetworkFailure>());
      expect(cubit.state.load, JournalsLoad.ready);
      verifyNever(() => repository.week(monday: null));
    });
  });
}

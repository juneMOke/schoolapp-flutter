import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/school_calendar/data/online/calendar_online_api.dart';
import 'package:school_app_flutter/features/school_calendar/data/repositories/school_calendar_repository_impl.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_refusal.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import '../../../core/offline/offline_full_test_db.dart';

class _Adapter implements HttpClientAdapter {
  int status = 204;
  Object? body;
  RequestOptions? sent;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    sent = options;
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Supprimer un brouillon (contrat Agenda v2, D6 et F1 à F3).
void main() {
  late Database db;
  late _Adapter adapter;
  late SchoolCalendarRepositoryImpl repository;

  final draft = SchoolCalendar(
    id: 'cal',
    yearLabel: '2027-2028',
    status: CalendarStatus.draft,
    startDate: DateTime.utc(2027, 9, 6),
    endDate: DateTime.utc(2028, 7, 7),
    framework: FrameworkState.awaited,
    revision: 7,
  );

  Future<void> event(String id, String status, {String calendarId = 'cal'}) =>
      db.insert('school_calendar_events', {
        'id': id,
        'school_id': 's',
        'calendar_id': calendarId,
        'nature': 'SCHOOL_LIFE',
        'title': id,
        'start_date': '2027-10-01',
        'end_date': '2027-10-01',
        'scope': 'SCHOOL',
        'client_updated_at': 1,
        'sync_status': status,
        'synced_at': 1,
      });

  setUp(() async {
    db = await openFullOfflineDb();
    adapter = _Adapter();
    repository = SchoolCalendarRepositoryImpl(
      db: db,
      online: CalendarOnlineApi(Dio()..httpClientAdapter = adapter, const {}),
      currentUser: CurrentUserContext()..set('u', schoolId: 's'),
      ids: const IdGenerator(Uuid()),
    );
    await db.insert('school_calendars', {
      'id': 'cal',
      'school_id': 's',
      'year_label': '2027-2028',
      'status': 'DRAFT',
      'start_date': '2027-09-06',
      'end_date': '2028-07-07',
      'framework': 'AWAITED',
      'synced_at': 1,
    });
    await event('envoye', 'SYNCED');
    await event('attente', 'PENDING_SYNC');
  });
  tearDown(() => db.close());

  test('envoie la révision et retire le brouillon de l’appareil', () async {
    final result = await repository.deleteDraft(draft);

    expect(result.isRight(), isTrue);
    expect(adapter.sent!.method, 'DELETE');
    expect(adapter.sent!.path, endsWith('/calendars/cal'));
    expect(adapter.sent!.queryParameters, {'revision': 7});
    expect(await db.query('school_calendars'), isEmpty);
    final left = await db.query('school_calendar_events');
    expect([for (final e in left) e['id']], ['attente']);
  });

  test('404 : déjà supprimé ailleurs, c’est fait', () async {
    adapter.status = 404;
    expect((await repository.deleteDraft(draft)).isRight(), isTrue);
    expect(await db.query('school_calendars'), isEmpty);
  });

  test('un refus garde tout et dit pourquoi', () async {
    adapter
      ..status = 422
      ..body = {'detailCode': 'CALENDAR_CHANGED'};
    final failure = (await repository.deleteDraft(draft)).swap().toOption();
    expect(
      failure.toNullable(),
      const CalendarRefusalFailure(CalendarRefusal.changed),
    );
    expect(await db.query('school_calendars'), hasLength(1));
    expect(await db.query('school_calendar_events'), hasLength(2));
  });

  test('publier : le refus nomme les événements hors de l’année', () async {
    adapter
      ..status = 422
      ..body = {
        'detailCode': 'CALENDAR_EVENTS_OUT_OF_YEAR',
        'details': {
          'eventIds': ['envoye'],
        },
      };
    final failure = (await repository.publish(draft)).swap().toOption();
    expect(
      failure.toNullable(),
      const CalendarRefusalFailure(
        CalendarRefusal.eventsOutOfYear,
        eventIds: ['envoye'],
      ),
    );
  });

  test('un refus sans calendrier se montre, puis s’écarte', () async {
    await event('refuse', 'SYNC_ERROR');
    // Refusé pour une autre raison, son calendrier n'est pas encore descendu.
    await event('ailleurs', 'SYNC_ERROR', calendarId: 'autre');
    expect(await repository.orphanedRefusals(), isEmpty);

    await repository.deleteDraft(draft);
    expect(
      [for (final e in await repository.orphanedRefusals()) e.element.id],
      ['refuse'],
    );

    await repository.dismissOrphanedRefusals();
    expect(await repository.orphanedRefusals(), isEmpty);
    // Le geste encore en attente n'est pas écarté avec eux.
    final left = await db.query('school_calendar_events', orderBy: 'id');
    expect([for (final e in left) e['id']], ['ailleurs', 'attente']);
  });

  test('la copie locale échoue : la suppression reste faite', () async {
    await db.execute('DROP TABLE school_calendar_events');
    expect((await repository.deleteDraft(draft)).isRight(), isTrue);
  });
}

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/features/school_calendar/data/online/calendar_online_api.dart';
import 'package:school_app_flutter/features/school_calendar/data/repositories/school_calendar_repository_impl.dart';
import 'package:school_app_flutter/features/school_calendar/data/sync/calendar_pullers.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

class _Coordinator implements PullCoordinator {
  final PullRunReport report;

  _Coordinator(this.report);

  @override
  Future<PullRunReport> pullSubset(Set<String> resources) async => report;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Status implements HttpClientAdapter {
  final int status;

  _Status(this.status);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    '{}',
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );

  @override
  void close({bool force = false}) {}
}

/// Ce que fait l'intercepteur de l'application : un 403 porte son [Failure].
class _AppErrors extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) =>
      handler.next(
        err.response?.statusCode == 403
            ? err.copyWith(error: const UnauthorizedFailure())
            : err,
      );
}

PullRunReport _failed(String resource, PullDiagnosticKind kind) =>
    PullRunReport(diagnostics: [PullDiagnostic(resource, kind)]);

/// Pourquoi les calendriers ne sont pas descendus : ce que la liste vide dit
/// au lieu d'« aucun calendrier ».
void main() {
  sqfliteFfiInit();

  Future<Failure?> refresh(PullRunReport report, {int status = 200}) async {
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    addTearDown(db.close);
    return SchoolCalendarRepositoryImpl(
      db: db,
      online: CalendarOnlineApi(
        Dio()
          ..httpClientAdapter = _Status(status)
          ..interceptors.add(_AppErrors()),
        const {},
      ),
      currentUser: CurrentUserContext()..set('u', schoolId: 's'),
      ids: const IdGenerator(Uuid()),
      coordinator: _Coordinator(report),
    ).refresh();
  }

  const calendars = kCalendarCalendarsResource;

  test('tout est descendu : rien à dire', () async {
    expect(await refresh(const PullRunReport()), isNull);
  });

  test('hors ligne : le réseau', () async {
    expect(await refresh(const PullRunReport.offline()), isA<NetworkFailure>());
  });

  test('sans session utilisable : la session', () async {
    expect(await refresh(const PullRunReport.skipped()), isA<AuthFailure>());
  });

  test('flux interdit par le plan : le droit', () async {
    expect(
      await refresh(_failed(calendars, PullDiagnosticKind.forbidden)),
      isA<UnauthorizedFailure>(),
    );
  });

  test('flux en échec : la lecture en direct donne la cause', () async {
    final report = _failed(calendars, PullDiagnosticKind.failed);
    expect(await refresh(report, status: 403), isA<UnauthorizedFailure>());
    expect(await refresh(report, status: 500), isA<ServerFailure>());
    expect(await refresh(report), isA<ServerFailure>());
  });

  test('un autre flux en échec ne cache pas les calendriers', () async {
    expect(
      await refresh(
        _failed(kCalendarEventsResource, PullDiagnosticKind.failed),
      ),
      isNull,
    );
  });
}

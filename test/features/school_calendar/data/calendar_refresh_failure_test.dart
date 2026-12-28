import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/features/school_calendar/data/online/calendar_online_api.dart';
import 'package:school_app_flutter/features/school_calendar/data/repositories/school_calendar_repository_impl.dart';
import 'package:school_app_flutter/features/school_calendar/data/sync/calendar_pullers.dart';
import 'package:uuid/uuid.dart';

import '../../../core/offline/offline_full_test_db.dart';

class _Coordinator implements PullCoordinator {
  final PullRunReport report;

  _Coordinator(this.report);

  @override
  Future<PullRunReport> pullSubset(Set<String> resources) async => report;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PullRunReport _failed(
  String resource,
  PullDiagnosticKind kind, [
  Failure? cause,
]) => PullRunReport(
  failed: 1,
  diagnostics: [PullDiagnostic(resource, kind, cause: cause)],
);

/// Pourquoi les calendriers ne sont pas descendus : ce que la liste vide dit
/// au lieu d'« aucun calendrier ».
void main() {
  Future<Failure?> refresh(PullRunReport report) async {
    final db = await openFullOfflineDb();
    addTearDown(db.close);
    return SchoolCalendarRepositoryImpl(
      db: db,
      online: CalendarOnlineApi(Dio(), const {}),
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

  test('flux en échec : la cause du tirage, telle quelle', () async {
    Future<Failure?> because(Failure? cause) =>
        refresh(_failed(calendars, PullDiagnosticKind.failed, cause));
    expect(await because(const NetworkFailure()), isA<NetworkFailure>());
    expect(
      await because(const UnauthorizedFailure()),
      isA<UnauthorizedFailure>(),
    );
    // Un 401 sur une lecture : la session, pas un mot de passe faux.
    expect(
      await because(const InvalidCredentialsFailure()),
      isA<AuthFailure>(),
    );
    expect(await because(null), isA<ServerFailure>());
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

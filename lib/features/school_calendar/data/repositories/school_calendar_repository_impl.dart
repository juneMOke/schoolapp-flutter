import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/plan/sync_plan_keys.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/core/offline/tombstone/tombstone_targets.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_event_dao.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_reference_dao.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/calendar_scope_options_dao.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope_options.dart';
import 'package:school_app_flutter/features/school_calendar/data/online/calendar_online_api.dart';
import 'package:school_app_flutter/features/school_calendar/data/sync/calendar_events_outbox_handler.dart';
import 'package:school_app_flutter/features/school_calendar/data/sync/calendar_pullers.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/repositories/school_calendar_repository.dart';
import 'package:sqflite_common/sqlite_api.dart';

class SchoolCalendarRepositoryImpl implements SchoolCalendarRepository {
  final Database _db;
  final CalendarReferenceDao _reference;
  final CalendarEventDao _events;
  final CalendarOnlineApi _online;
  final CurrentUserContext _currentUser;
  final IdGenerator _ids;
  final PullCoordinator? _coordinator;
  final SyncEngine? _engine;
  final PullCompletionBus? _pulls;
  final DateTime Function() _now;

  SchoolCalendarRepositoryImpl({
    required Database db,
    required CalendarOnlineApi online,
    required CurrentUserContext currentUser,
    required IdGenerator ids,
    PullCoordinator? coordinator,
    SyncEngine? engine,
    PullCompletionBus? pulls,
    DateTime Function()? now,
  }) : _db = db,
       _reference = CalendarReferenceDao(db),
       _events = CalendarEventDao(db),
       _online = online,
       _currentUser = currentUser,
       _ids = ids,
       _coordinator = coordinator,
       _engine = engine,
       _pulls = pulls,
       _now = now ?? DateTime.now;

  static const Set<String> resources = {
    kCalendarFrameworkResource,
    kCalendarCalendarsResource,
    kCalendarEventsResource,
  };

  String get _schoolId => _currentUser.schoolId ?? '';

  @override
  Stream<void> get changes {
    late final StreamController<void> controller;
    StreamSubscription<Set<String>>? pulls;
    void Function()? stopFlush;
    void ping() {
      if (!controller.isClosed) controller.add(null);
    }

    controller = StreamController<void>(
      onListen: () {
        pulls = _pulls?.stream
            .where((r) => r.any(resources.contains))
            .listen((_) => ping());
        stopFlush = _engine?.addFlushCompleteListener(ping);
      },
      onCancel: () async {
        stopFlush?.call();
        await pulls?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<CalendarLibrary> library() async => CalendarLibrary(
    calendars: await _reference.calendars(_schoolId),
    frameworks: await _reference.frameworks(_schoolId),
    partial: await _isPartial(),
  );

  /// Les calendriers sont là, mais leurs dates n'ont encore jamais fini de
  /// descendre : ce que l'écran compte est incomplet, et il le dit.
  Future<bool> _isPartial() async {
    final meta = SyncMetaDao(_db);
    Future<bool> pulled(String resource, {bool drafts = false}) async =>
        await meta.getSyncedAt(
          CalendarPullHandler.cursorKey(resource, _schoolId, drafts: drafts),
        ) !=
        null;
    return !await pulled(kCalendarFrameworkResource) ||
        !(await pulled(kCalendarEventsResource) ||
            await pulled(kCalendarEventsResource, drafts: true));
  }

  @override
  Future<List<SchoolEventRecord>> events(String calendarId) =>
      _events.eventsOf(calendarId);

  @override
  Future<CalendarScopeOptions> scopeOptions() =>
      CalendarScopeOptionsDao(_db).current(_schoolId);

  @override
  String newEventId() => _ids.newId();

  @override
  Future<Either<Failure, Unit>> saveEvent({
    required String calendarId,
    required CalendarElement element,
  }) => _write([
    SchoolEventRecord(
      element: element,
      calendarId: calendarId,
      clientUpdatedAtMs: 0,
    ),
  ]);

  @override
  Future<Either<Failure, Unit>> deleteEvent({
    required String calendarId,
    required CalendarElement element,
  }) => deleteEvents(calendarId: calendarId, elements: [element]);

  @override
  Future<Either<Failure, Unit>> deleteEvents({
    required String calendarId,
    required List<CalendarElement> elements,
  }) => _write([
    for (final element in elements)
      SchoolEventRecord(
        element: element,
        calendarId: calendarId,
        clientUpdatedAtMs: 0,
        deleted: true,
      ),
  ]);

  /// Le geste et son envoi dans **une** transaction : un geste gardé part
  /// toujours, un envoi ne part jamais sans son geste. Plusieurs lignes
  /// posées ensemble partent dans le même lot.
  Future<Either<Failure, Unit>> _write(List<SchoolEventRecord> records) async {
    final schoolId = _schoolId;
    if (schoolId.isEmpty) {
      return const Left(StorageFailure('Aucune école courante'));
    }
    try {
      final nowMs = _now().millisecondsSinceEpoch;
      await _db.transaction((txn) async {
        for (final record in records) {
          await CalendarEventDao.saveLocal(
            txn,
            record,
            schoolId: schoolId,
            nowMs: nowMs,
          );
        }
        await OutboxDao(txn).enqueue(
          calendarEventsOutboxEntry(schoolId: schoolId, createdAt: nowMs),
        );
      });
      final engine = _engine;
      if (engine != null) unawaited(engine.flush());
      return const Right(unit);
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }

  @override
  Future<int> pendingCount(String calendarId) =>
      _events.pendingCount(_schoolId, calendarId: calendarId);

  @override
  Future<List<SchoolEventRecord>> takeSuperseded(String calendarId) =>
      _events.takeSuperseded(calendarId);

  @override
  Future<List<SchoolEventRecord>> orphanedRefusals() =>
      _events.orphanedRefusals(_schoolId);

  @override
  Future<void> dismissOrphanedRefusals() =>
      _events.dismissOrphanedRefusals(_schoolId);

  @override
  Future<Failure?> refresh() async {
    final coordinator = _coordinator;
    if (coordinator == null) return null;
    final report = await coordinator.pullSubset(resources);
    if (report.offline) return const NetworkFailure();
    // Sauté : plus de session utilisable.
    if (report.skipped) return const AuthFailure();
    for (final d in report.diagnostics) {
      if (d.resource != kCalendarCalendarsResource) continue;
      if (d.kind == PullDiagnosticKind.forbidden) {
        return const UnauthorizedFailure();
      }
      // Des calendriers sont déjà là : ils s'affichent, la cause ne servirait
      // à personne.
      if ((await _reference.calendars(_schoolId)).isNotEmpty) {
        return const ServerFailure();
      }
      // Le bilan ne porte qu'un texte : la même lecture, en direct, dit s'il
      // s'agit du réseau, de la session, du droit ou du serveur.
      return (await _online.creatableYears()).fold(
        (failure) => failure,
        (_) => const ServerFailure(),
      );
    }
    return null;
  }

  @override
  Future<Either<Failure, List<({String yearLabel, FrameworkState framework})>>>
  creatableYears() async => (await _online.creatableYears()).map(
    (years) => [
      for (final y in years) (yearLabel: y.yearLabel, framework: y.framework),
    ],
  );

  @override
  Future<Either<Failure, SchoolCalendar>> create(
    String yearLabel, {
    String? id,
  }) => _keep(_online.create(id: id ?? _ids.newId(), yearLabel: yearLabel));

  @override
  Future<Either<Failure, SchoolCalendar>> duplicate({
    required SchoolCalendar source,
    required List<CalendarNature> natures,
    String? targetId,
  }) => _keep(
    _online.duplicate(
      sourceId: source.id,
      targetId: targetId ?? _ids.newId(),
      natures: natures,
    ),
  );

  /// Les dates des périodes changent à la publication (K4) : le socle des
  /// notes se retire aussi.
  @override
  Future<Either<Failure, SchoolCalendar>> publish(
    SchoolCalendar calendar,
  ) async {
    final result = await _keep(
      _online.publish(id: calendar.id, revision: calendar.revision),
    );
    final coordinator = _coordinator;
    if (result.isRight() && coordinator != null) {
      unawaited(
        coordinator.pullSubset({
          ...resourcesOf(SyncPlanKeys.academicsGradesReferential),
        }),
      );
    }
    return result;
  }

  @override
  Future<Either<Failure, Unit>> deleteDraft(SchoolCalendar draft) async {
    final result = await _online.deleteDraft(
      id: draft.id,
      revision: draft.revision,
    );
    if (result.isRight()) {
      await _tryLocal(
        () => _db.transaction((txn) async {
          // Un geste en attente reste : son refus sera montré.
          await txn.rawDelete(kDeleteSyncedCalendarEventsSql, [draft.id]);
          await txn.rawUpdate(kOrphanRefusedCalendarEventsSql, [draft.id]);
          await txn.delete(
            'school_calendars',
            where: 'id = ?',
            whereArgs: [draft.id],
          );
        }),
      );
      unawaited(refresh());
    }
    return result;
  }

  @override
  Future<Either<Failure, PrintableDocument>> frameworkDocument(
    String yearLabel,
  ) => _online.frameworkDocument(yearLabel);

  /// Recopie l'en-tête rendu sans attendre le tirage, puis tire les flux :
  /// les événements dupliqués et les périodes changées descendent par eux.
  Future<Either<Failure, SchoolCalendar>> _keep(
    Future<Either<Failure, SchoolCalendar>> call,
  ) async {
    final result = await call;
    final calendar = result.toOption().toNullable();
    if (calendar != null && _schoolId.isNotEmpty) {
      await _tryLocal(
        () => _db.insert(
          'school_calendars',
          CalendarReferenceDao.calendarRow(
            calendar,
            schoolId: _schoolId,
            nowMs: _now().millisecondsSinceEpoch,
          ),
          conflictAlgorithm: ConflictAlgorithm.replace,
        ),
      );
      unawaited(refresh());
    }
    return result;
  }

  /// La copie locale d'un geste que le serveur a déjà fait : si elle échoue, le
  /// geste reste un succès et le tirage qui suit la refera.
  static Future<void> _tryLocal(Future<void> Function() write) async {
    try {
      await write();
    } catch (_) {}
  }
}

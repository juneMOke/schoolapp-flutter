import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/class_journal/data/local/journal_review_dao.dart';
import 'package:school_app_flutter/features/class_journal/data/sync/journal_review_dto.dart';
import 'package:school_app_flutter/features/class_journal/data/sync/journal_review_sync.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_review.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_fill_rule.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';

class _Api extends Mock implements JournalReviewApi {}

DioException _refusal(int status, [String? code]) {
  final request = RequestOptions(path: '/');
  return DioException(
    requestOptions: request,
    response: Response(
      requestOptions: request,
      statusCode: status,
      data: code == null ? null : {'detailCode': code},
    ),
  );
}

Map<String, Object?> wire(
  String id,
  String type, {
  Map<String, Object?> also = const {},
}) => {
  'id': id,
  'type': type,
  'jour': '2027-01-11',
  'actif': true,
  'auteur': 'A. Kabila',
  'faitLe': '2027-01-12T08:00:00Z',
  ...also,
};

void main() {
  late Database db;
  late JournalReviewDao dao;
  final user = CurrentUserContext()..set('u-1', schoolId: 's-1');
  final monday = DateTime(2027, 1, 11);
  final rule = JournalFillRule(evaluationRequiredFrom: DateTime(2027, 2));

  Future<void> pull(List<Map<String, Object?>> items, {String uid = 'u-1'}) =>
      dao.apply(
        [for (final i in items) JournalReviewDto.tryParse(i)!],
        ownerUid: uid,
        nowMs: 1,
      );
  Future<JournalReview> read([String uid = 'u-1']) => dao.read(uid);
  Future<void> reply(String text, {String id = 'rep'}) => dao.reply(
    'rq',
    id: id,
    text: text,
    uid: 'u-1',
    schoolId: 's-1',
    nowMs: 1000,
  );
  Future<void> open() =>
      dao.markRead(['rq'], uid: 'u-1', schoolId: 's-1', nowMs: 1000);

  setUp(() async {
    db = await openFullOfflineDb();
    dao = JournalReviewDao(db);
  });
  tearDown(() => db.close());

  test('un visa vaut pour son jour ; retiré, il ne compte plus', () async {
    await pull([wire('v', 'VISA')]);
    expect((await read()).visas[monday]?.by, 'A. Kabila');
    expect((await read('u-2')).visas, isEmpty);

    await pull([
      wire('v', 'VISA', also: {'actif': false}),
    ]);
    expect((await read()).visas, isEmpty);
  });

  test('lue ici, une remarque le reste si le serveur l\'ignore', () async {
    await pull([
      wire('rq', 'REMARQUE', also: {'texte': 'Complétez'}),
    ]);
    expect((await read()).unreadDays, [monday]);
    await open();
    await open();
    await pull([
      wire('rq', 'REMARQUE', also: {'texte': 'Complétez'}),
    ]);

    expect((await read()).unreadDays, isEmpty);
    final queued = await db.query('outbox');
    expect(queued, hasLength(1));
  });

  test('une réponse se garde, part une fois, et vaut lecture', () async {
    await pull([
      wire('rq', 'REMARQUE', also: {'texte': 'Complétez'}),
    ]);
    await reply('C\'est fait');
    await reply('C\'est fait');

    final remark = (await read()).remarks.single;
    expect(remark.read, isTrue);
    expect(remark.replies.single.text, 'C\'est fait');
    expect(remark.replies.single.syncState, RecordSyncState.pending);
    expect(await db.query('outbox'), hasLength(1));
  });

  test('une relance cesse une fois les séances remplies', () async {
    await pull([
      wire(
        'rl',
        'RELANCE',
        also: {
          'texte': 'Merci de compléter',
          'seances': [
            for (final slot in ['s1', 's2'])
              {'coursId': 'c', 'date': '2027-01-11', 'timeSlotId': slot},
          ],
        },
      ),
    ]);
    Future<void> fill(String slot) => db.insert('journal_seance', {
      'id': slot,
      'cours_id': 'c',
      'date_seance': '2027-01-11',
      'time_slot_id': slot,
      'objectif': 'Lire',
      'contenu': 'Un texte',
      'updated_at': 1,
    });
    expect((await read()).pending(rule)!.$2, hasLength(2));
    await fill('s1');
    expect((await read()).pending(rule)!.$2.single.timeSlotId, 's2');
    await fill('s2');
    expect((await read()).pending(rule), isNull);
  });

  group('envoi', () {
    late _Api api;
    setUp(() async {
      api = _Api();
      await pull([
        wire('rq', 'REMARQUE', also: {'texte': 'Complétez'}),
      ]);
    });

    Future<OutboxDispatchResult> send(
      JournalReviewGesture gesture,
      String id,
    ) async => JournalReviewOutboxHandler(
      gesture,
      api: api,
      dao: dao,
      currentUser: user,
      now: () => 2,
    ).dispatch((await OutboxDao(db).byId(gesture.entry(id, 'u-1')))!);

    test('la réponse part avec son auteur et passe « envoyée »', () async {
      await reply('Fait');
      when(() => api.reply(any())).thenAnswer(
        (_) async => JournalReviewDto.tryParse(
          wire('rep', 'REPONSE', also: {'texte': 'Fait', 'parentId': 'rq'}),
        ),
      );
      final result = await send(JournalReviewGesture.reply, 'rep');

      expect(result.outcome, OutboxDispatchOutcome.acked);
      final body = verify(() => api.reply(captureAny())).captured.single as Map;
      expect(body['authorId'], 'u-1');
      expect(body['remarqueId'], 'rq');
      expect(
        (await read()).remarks.single.replies.single.syncState,
        RecordSyncState.synced,
      );
    });

    test('refusée, la réponse garde son texte', () async {
      await reply('Fait');
      when(
        () => api.reply(any()),
      ).thenThrow(_refusal(422, 'JOURNAL_REMARK_UNKNOWN'));
      await send(JournalReviewGesture.reply, 'rep');

      final kept = (await read()).remarks.single.replies.single;
      expect((kept.text, kept.syncState), ('Fait', RecordSyncState.failed));
    });

    test('sans réseau, la réponse attend', () async {
      await reply('Fait');
      when(() => api.reply(any())).thenThrow(
        DioException.connectionError(
          requestOptions: RequestOptions(path: '/'),
          reason: 'coupé',
        ),
      );
      final result = await send(JournalReviewGesture.reply, 'rep');

      expect(result.outcome, OutboxDispatchOutcome.retry);
      expect(
        (await read()).remarks.single.replies.single.syncState,
        RecordSyncState.pending,
      );
    });

    test('une lecture refusée ne dérange personne', () async {
      await open();
      when(() => api.markRead(any())).thenThrow(_refusal(422));
      final result = await send(JournalReviewGesture.read, 'rq');

      expect(result.outcome, OutboxDispatchOutcome.acked);
      final body =
          verify(() => api.markRead(captureAny())).captured.single as Map;
      expect(jsonEncode(body['lectures']), contains('"remarqueId":"rq"'));
    });
  });
}

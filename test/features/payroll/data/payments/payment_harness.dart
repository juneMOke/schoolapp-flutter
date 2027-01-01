import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_cipher.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/blob_key_service.dart';
import 'package:school_app_flutter/core/storage/encrypted_blob/encrypted_blob_store.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_disbursement_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/manual_arrear_outbox_handlers.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_api.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_declaration_handler.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_refusal_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_step_handlers.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_proof_blobs.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_proof_sender.dart';
import 'package:school_app_flutter/features/payroll/data/repositories/manual_arrear_repository_impl.dart';
import 'package:school_app_flutter/features/payroll/data/repositories/payroll_payment_repository_impl.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_cancellation_outbox_handler.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_sync_api.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_local_writer.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../../offline_full_db.dart';

const school = 's-1';
const month = '2026-08';

class _Keys implements BlobKeyService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<BlobKey> getOrCreate() async => BlobKey(
    bytes: Uint8List.fromList(List<int>.generate(32, (i) => i)),
    createdNow: false,
  );
}

/// Une requête partie sur le fil.
typedef Sent = ({String path, Object? data});

/// Le serveur : une réponse par chemin, la vraie mise en forme de Dio.
class FakeServer implements HttpClientAdapter {
  final List<Sent> sent = [];

  /// Fin de chemin → (statut, corps). Consommées dans l'ordre ; la dernière
  /// reste.
  final Map<String, List<(int, Object?)>> answers = {};
  bool offline = false;
  void Function(List<int> body)? onBody;

  void answer(String path, Object? body, {int status = 200}) =>
      (answers[path] ??= []).add((status, body));

  void refuse(
    String path,
    String code, {
    int status = 422,
    Map<String, dynamic>? details,
  }) => answer(path, {
    'code': status == 403 ? 'FORBIDDEN' : 'UNPROCESSABLE',
    'detailCode': code,
    'message': code,
    'details': ?details,
  }, status: status);

  List<Sent> to(String path) => [
    for (final request in sent)
      if (request.path.endsWith(path)) request,
  ];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'hors ligne',
      );
    }
    if (onBody case final read? when requestStream != null) {
      read([await for (final chunk in requestStream) ...chunk]);
    }
    sent.add((path: options.path, data: options.data));
    final queue = answers.entries
        .where((entry) => options.path.endsWith(entry.key))
        .firstOrNull
        ?.value;
    final (status, body) = queue == null || queue.isEmpty
        ? (200, <String, dynamic>{})
        : queue.length == 1
        ? queue.single
        : queue.removeAt(0);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class PaymentHarness {
  final Database db;
  final Directory base;
  final FakeServer server = FakeServer();
  DateTime now = DateTime.utc(2026, 9, 5, 9);

  PaymentHarness._(this.db, this.base);

  static Future<PaymentHarness> open() async {
    final db = await openFullOfflineDb();
    final base = await Directory.systemTemp.createTemp('paie_v2');
    addTearDown(() async {
      await db.close();
      await base.delete(recursive: true);
    });
    return PaymentHarness._(db, base);
  }

  late final user = CurrentUserContext()..set('u-1', schoolId: school);
  late final outbox = OutboxDao(db);
  late final local = PayrollPaymentLocal(db);
  late final salaries = PayrollDisbursementDao(db);
  late final Dio dio = Dio()..httpClientAdapter = server;
  late final api = PayrollPaymentApi(dio);
  late final blobs = PayrollProofBlobs(
    EncryptedBlobStore(
      directoryName: 'payroll_proofs',
      keyService: _Keys(),
      cipher: runBlobCipherTask,
      baseDirectory: () async => base,
    ),
  );

  /// La partie `declaration` de chaque déclaration envoyée. Un `MultipartFile`
  /// ne se lit qu'une fois : on la relit du flux de la requête.
  final List<Map<String, dynamic>> declarations = [];

  void captureDeclarations() => server.onBody = (body) {
    final match = RegExp(
      r'name="declaration".*?\r\n\r\n(.*?)\r\n--',
      dotAll: true,
    ).firstMatch(utf8.decode(body, allowMalformed: true));
    if (match != null) {
      declarations.add(jsonDecode(match[1]!) as Map<String, dynamic>);
    }
  };

  DateTime _tick() => now = now.add(const Duration(seconds: 1));

  late final repository = PayrollPaymentRepositoryImpl(
    local: local,
    writer: StaffLocalWriter(currentUser: user),
    blobs: blobs,
    api: api,
    extras: const {},
    ids: const IdGenerator(Uuid()),
    now: _tick,
  );
  late final arrears = ManualArrearRepositoryImpl(
    arrears: local.arrears,
    writer: StaffLocalWriter(currentUser: user),
    blobs: blobs,
    api: api,
    extras: const {},
    ids: const IdGenerator(Uuid()),
    now: _tick,
  );

  late final List<OutboxSyncHandler> _handlers = () {
    final refusals = PayrollPaymentRefusalDao(db);
    final proofs = PayrollProofSender(db, blobs);
    const extras = <String, dynamic>{};
    return <OutboxSyncHandler>[
      PayrollPaymentDraftHandler(
        api: api,
        payments: local.payments,
        refusals: refusals,
        disbursements: salaries,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
      PayrollPaymentGestureHandler(
        api: api,
        payments: local.payments,
        refusals: refusals,
        disbursements: salaries,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
      PayrollPaymentDeclarationHandler(
        proofs: proofs,
        api: api,
        payments: local.payments,
        refusals: refusals,
        disbursements: salaries,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
      PayrollPaymentProofHandler(
        proofs: proofs,
        api: api,
        payments: local.payments,
        refusals: refusals,
        disbursements: salaries,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
      PayrollPaymentDisbursementHandler(
        api: api,
        payments: local.payments,
        refusals: refusals,
        disbursements: salaries,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
      PayrollCancellationOutboxHandler.disbursement(
        store: salaries.cancellations,
        sender: PayrollSyncApi(dio).cancelDisbursement,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
      PayrollCancellationOutboxHandler.manualDisbursement(
        store: local.money.manualCancellations,
        sender: PayrollSyncApi(dio).cancelDisbursement,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
      ManualArrearProofHandler(
        proofs: proofs,
        api: api,
        arrears: local.arrears,
        db: db,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
      ManualArrearGestureHandler(
        api: api,
        arrears: local.arrears,
        db: db,
        outbox: outbox,
        currentUser: user,
        extras: extras,
      ),
      for (final declares in [false, true])
        ManualArrearSendHandler(
          declares: declares,
          proofs: proofs,
          api: api,
          arrears: local.arrears,
          db: db,
          outbox: outbox,
          currentUser: user,
          extras: extras,
        ),
    ];
  }();

  /// Un tour de la file, comme le moteur : chaque entrée en attente une fois,
  /// dans l'ordre de pose. Rend `type : issue`.
  Future<List<String>> flush() async {
    final outcomes = <String>[];
    for (final entry in await outbox.pendingAll()) {
      final handler = _handlers
          .where((h) => h.aggregateType == entry.aggregateType)
          .firstOrNull;
      if (handler == null) continue;
      final result = await handler.dispatch(entry);
      switch (result.outcome) {
        case OutboxDispatchOutcome.acked:
          await outbox.markAcked(entry.id);
        case OutboxDispatchOutcome.failed:
          await outbox.markSyncError(entry.id, result.error);
        case OutboxDispatchOutcome.blocked:
        case OutboxDispatchOutcome.retry:
          break;
      }
      outcomes.add('${entry.aggregateType}:${result.outcome.name}');
    }
    return outcomes;
  }

  Future<PayrollPayment> payment(String id) async =>
      (await local.payments.find(id, schoolId: school))!;

  /// Un salaire figé, mois validé.
  Future<void> freeze(String staff, int net, {String of = month}) async {
    await db.insert('payroll_lines', {
      'school_id': school,
      'month': of,
      'staff_member_id': staff,
      'currency': 'USD',
      'net_in_cents': net,
      'line': '{}',
    });
  }
}

PayrollPaymentLine line(
  String staff,
  int amount, {
  int? due,
  String key = month,
  PayrollItemSource source = PayrollItemSource.payroll,
}) => PayrollPaymentLine(
  staffMemberId: staff,
  items: [
    PayrollPaymentItem(
      source: source,
      key: key,
      dueInCents: due ?? amount,
      amountInCents: amount,
    ),
  ],
);

PayrollPaymentDraft draft(List<PayrollPaymentLine> lines, {String? id}) =>
    PayrollPaymentDraft(
      id: id,
      kind: PayrollPaymentKind.salaries,
      month: month,
      currency: 'USD',
      lines: lines,
    );

/// `PayrollPaymentDelta`, tel que le serveur le rend.
Map<String, dynamic> delta(
  String id,
  String status,
  List<PayrollPaymentLine> lines, {
  Map<String, dynamic> extra = const {},
}) => {
  'id': id,
  'reference': 'PAI-202609-01',
  'kind': 'SALARIES',
  'circuit': 'VALIDATION',
  'status': status,
  'month': month,
  'currency': 'USD',
  'sharePercent': 100,
  'roundingStepInCents': 1,
  'lines': [
    for (final line in lines)
      {
        'staffMemberId': line.staffMemberId,
        'adjusted': line.adjusted,
        'items': [
          for (final item in line.items)
            {
              'source': item.source.wire,
              if (item.source == PayrollItemSource.manual)
                'manualArrearId': item.key
              else
                'month': item.key,
              'dueInCents': item.dueInCents,
              'amountInCents': item.amountInCents,
              'paidInCents': item.paidInCents,
              'remainingInCents': item.remainingInCents,
            },
        ],
      },
  ],
  'gestures': <Object>[],
  'proofs': <Object>[],
  'clientUpdatedAt': '2026-09-01T00:00:00Z',
  ...extra,
};

CapturedDocument pdf([String name = 'accord.pdf']) => CapturedDocument(
  bytes: Uint8List.fromList('%PDF-1.4 accord'.codeUnits),
  mimeType: DocumentMimeType.pdf,
  source: DocumentCaptureSource.import,
  sha256Hex: 'x',
  capturedAt: DateTime.utc(2026, 9, 5),
  fileName: name,
);

T right<T>(dynamic either) =>
    either.fold((Object f) => fail('refusé : $f'), (T value) => value) as T;

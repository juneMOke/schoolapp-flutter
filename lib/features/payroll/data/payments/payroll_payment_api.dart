import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';
import 'package:school_app_flutter/core/offline/outbox_author.dart';
import 'package:school_app_flutter/features/payroll/data/payments/manual_arrear_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_delta.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_money_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_wire.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_disbursement_dto.dart';

/// Un fichier joint à un envoi, relu du magasin chiffré au moment de partir.
typedef PayrollProofFile = ({
  String id,
  String? fileName,
  String contentType,
  Uint8List bytes,
});

/// L'accusé d'une écriture : le paiement à jour, et les versements créés.
class PayrollPaymentAck {
  /// `null` : corps absent ou illisible. L'écriture est faite, la descente
  /// suivante dira l'état.
  final PayrollPaymentDelta? payment;
  final ManualArrearDelta? manualArrear;
  final List<PayrollDisbursementDto> disbursements;
  final List<ManualDisbursementDto> manualDisbursements;

  const PayrollPaymentAck({
    this.payment,
    this.manualArrear,
    this.disbursements = const [],
    this.manualDisbursements = const [],
  });

  /// L'objet, sous son nom ou nu.
  factory PayrollPaymentAck.of(Object? raw) {
    if (raw is! Map) return const PayrollPaymentAck();
    final money = raw[PayrollPaymentWire.disbursements];
    return PayrollPaymentAck(
      payment: PayrollPaymentDelta.tryParse(
        raw[PayrollPaymentWire.payment] ?? raw,
      ),
      manualArrear: ManualArrearDelta.tryParse(
        raw[PayrollPaymentWire.manualArrear] ?? raw,
      ),
      disbursements: [
        if (money is List)
          for (final item in money)
            if (item is! Map || item.text('manualArrearId') == null)
              ?PayrollDisbursementDto.tryParse(item),
      ],
      manualDisbursements: [
        if (money is List)
          for (final item in money) ?ManualDisbursementDto.tryParse(item),
      ],
    );
  }
}

/// Les routes des paiements et des arriérés créés à la main (contrat §4, §5).
/// Écrit sur Dio : multipart à l'aller, binaire au retour d'une preuve.
class PayrollPaymentApi {
  final Dio _dio;

  const PayrollPaymentApi(this._dio);

  Future<PayrollPaymentAck> submitDraft(
    Map<String, dynamic> extras,
    Map<String, dynamic> body,
  ) => _post(AppConstants.syncPayrollPaymentsEndpoint, extras, body);

  Future<PayrollPaymentAck> submitGesture(
    Map<String, dynamic> extras,
    Map<String, dynamic> body,
  ) => _post(AppConstants.syncPayrollPaymentGesturesEndpoint, extras, body);

  Future<PayrollPaymentAck> submitDisbursement(
    Map<String, dynamic> extras,
    Map<String, dynamic> body,
  ) =>
      _post(AppConstants.syncPayrollPaymentDisbursementsEndpoint, extras, body);

  Future<PayrollPaymentAck> declare(
    Map<String, dynamic> extras,
    Map<String, dynamic> declaration,
    List<PayrollProofFile> proofs,
  ) => _post(
    AppConstants.syncPayrollPaymentDeclarationsEndpoint,
    extras,
    _multipart(declaration, proofs),
  );

  Future<PayrollPaymentAck> addProof(
    Map<String, dynamic> extras, {
    required String paymentId,
    required String authorId,
    required PayrollProofFile proof,
  }) => _addProof(
    AppConstants.syncPayrollPaymentProofsEndpoint,
    extras,
    ownerId: paymentId,
    authorId: authorId,
    proof: proof,
  );

  /// La même chose pour un arriéré créé à la main.
  Future<PayrollPaymentAck> addManualArrearProof(
    Map<String, dynamic> extras, {
    required String arrearId,
    required String authorId,
    required PayrollProofFile proof,
  }) => _addProof(
    AppConstants.syncPayrollManualArrearProofsEndpoint,
    extras,
    ownerId: arrearId,
    authorId: authorId,
    proof: proof,
  );

  Future<PayrollPaymentAck> _addProof(
    String path,
    Map<String, dynamic> extras, {
    required String ownerId,
    required String authorId,
    required PayrollProofFile proof,
  }) => _post(
    path.replaceFirst('{id}', Uri.encodeComponent(ownerId)),
    extras,
    FormData()
      ..files.addAll([
        MapEntry(
          'metadata',
          _json({'id': proof.id, kOutboxAuthorIdKey: authorId}),
        ),
        MapEntry('file', _file(proof)),
      ]),
  );

  Future<Uint8List> downloadProof(
    Map<String, dynamic> extras, {
    required String paymentId,
    required String proofId,
  }) => _downloadProof(
    AppConstants.payrollPaymentProofEndpoint,
    extras,
    ownerId: paymentId,
    proofId: proofId,
  );

  Future<Uint8List> downloadManualArrearProof(
    Map<String, dynamic> extras, {
    required String arrearId,
    required String proofId,
  }) => _downloadProof(
    AppConstants.payrollManualArrearProofEndpoint,
    extras,
    ownerId: arrearId,
    proofId: proofId,
  );

  Future<Uint8List> _downloadProof(
    String path,
    Map<String, dynamic> extras, {
    required String ownerId,
    required String proofId,
  }) async {
    final response = await _dio.get<List<int>>(
      path
          .replaceFirst('{id}', Uri.encodeComponent(ownerId))
          .replaceFirst('{proofId}', Uri.encodeComponent(proofId)),
      options: Options(extra: extras, responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data ?? const []);
  }

  /// Sans preuve, en JSON ; avec, en multipart, comme une déclaration.
  Future<PayrollPaymentAck> submitManualArrear(
    Map<String, dynamic> extras,
    Map<String, dynamic> body,
    List<PayrollProofFile> proofs,
  ) => _post(
    AppConstants.syncPayrollManualArrearsEndpoint,
    extras,
    proofs.isEmpty
        ? body
        : _multipart(body, proofs, part: PayrollPaymentWire.manualArrear),
  );

  Future<PayrollPaymentAck> declareManualArrear(
    Map<String, dynamic> extras,
    Map<String, dynamic> declaration,
    List<PayrollProofFile> proofs,
  ) => _post(
    AppConstants.syncPayrollManualArrearDeclarationsEndpoint,
    extras,
    _multipart(declaration, proofs),
  );

  Future<PayrollPaymentAck> submitManualArrearGesture(
    Map<String, dynamic> extras,
    Map<String, dynamic> body,
  ) =>
      _post(AppConstants.syncPayrollManualArrearGesturesEndpoint, extras, body);

  Future<KeysetPageDto<PayrollPaymentDelta>> pullPayments(
    Map<String, dynamic> extras,
    String? cursor,
    int limit,
  ) => _pull(
    AppConstants.syncPayrollPaymentsEndpoint,
    extras,
    cursor,
    limit,
    PayrollPaymentDelta.tryParse,
  );

  Future<KeysetPageDto<ManualArrearDelta>> pullManualArrears(
    Map<String, dynamic> extras,
    String? cursor,
    int limit,
  ) => _pull(
    AppConstants.syncPayrollManualArrearsEndpoint,
    extras,
    cursor,
    limit,
    ManualArrearDelta.tryParse,
  );

  Future<KeysetPageDto<ManualDisbursementDto>> pullManualDisbursements(
    Map<String, dynamic> extras,
    String? cursor,
    int limit,
  ) => _pull(
    AppConstants.syncPayrollManualArrearDisbursementsEndpoint,
    extras,
    cursor,
    limit,
    ManualDisbursementDto.tryParse,
  );

  Future<PayrollPaymentAck> _post(
    String path,
    Map<String, dynamic> extras,
    Object body,
  ) async {
    final response = await _dio.post<dynamic>(
      path,
      data: body,
      options: Options(extra: extras),
    );
    return PayrollPaymentAck.of(response.data);
  }

  Future<KeysetPageDto<I>> _pull<I>(
    String path,
    Map<String, dynamic> extras,
    String? cursor,
    int limit,
    I? Function(Object? raw) parse,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {'cursor': ?cursor, 'limit': limit},
      options: Options(extra: extras),
    );
    return ParsedKeysetPage.fromJson(response.data!, parse);
  }

  static FormData _multipart(
    Map<String, dynamic> body,
    List<PayrollProofFile> proofs, {
    String part = PayrollPaymentWire.declarationPart,
  }) {
    final form = FormData()..files.add(MapEntry(part, _json(body)));
    for (final proof in proofs) {
      form.files.add(MapEntry(PayrollPaymentWire.proofsPart, _file(proof)));
    }
    return form;
  }

  static MultipartFile _json(Map<String, dynamic> body) =>
      MultipartFile.fromString(
        jsonEncode(body),
        contentType: DioMediaType('application', 'json'),
      );

  static MultipartFile _file(PayrollProofFile proof) => MultipartFile.fromBytes(
    proof.bytes,
    filename: proof.fileName ?? '${proof.id}${_extensionOf(proof.contentType)}',
    contentType: DioMediaType.parse(proof.contentType),
  );

  static String _extensionOf(String contentType) => switch (contentType) {
    'application/pdf' => '.pdf',
    'image/png' => '.png',
    _ => '.jpg',
  };
}

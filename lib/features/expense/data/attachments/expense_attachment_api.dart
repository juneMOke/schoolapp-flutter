import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/expense/data/attachments/expense_attachment_payload.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_sync_models.dart';
import 'package:school_app_flutter/features/expense/data/voucher/expense_voucher_api.dart';

/// L'envoi et la relecture d'une pièce facultative (contrat v2 §2.4). Écrit
/// sur Dio : multipart à l'aller, binaire au retour.
class ExpenseAttachmentApi {
  final Dio _dio;

  const ExpenseAttachmentApi(this._dio);

  Future<ExpenseSyncResponseDto> submit(
    Map<String, dynamic> extras,
    ExpenseAttachmentPayload payload,
    Uint8List bytes,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AppConstants.syncExpenseAttachmentsEndpoint.replaceFirst(
        '{expenseId}',
        Uri.encodeComponent(payload.expenseId),
      ),
      data: FormData.fromMap({
        'id': payload.id,
        'kind': payload.kind.wireValue,
        'authorId': payload.authorId,
        'file': MultipartFile.fromBytes(
          bytes,
          filename: '${payload.id}${_extensionOf(payload.contentType)}',
          contentType: DioMediaType.parse(payload.contentType),
        ),
      }),
      options: Options(extra: extras),
    );
    return ExpenseSyncResponseDto.fromJson(response.data ?? const {});
  }

  Future<ExpenseVoucherDownload> download(
    Map<String, dynamic> extras, {
    required String expenseId,
    required String attachmentId,
  }) async {
    final response = await _dio.get<List<int>>(
      AppConstants.expenseAttachmentEndpoint
          .replaceFirst('{expenseId}', Uri.encodeComponent(expenseId))
          .replaceFirst('{attachmentId}', Uri.encodeComponent(attachmentId)),
      options: Options(extra: extras, responseType: ResponseType.bytes),
    );
    final type = response.headers.value(Headers.contentTypeHeader);
    return ExpenseVoucherDownload(
      bytes: Uint8List.fromList(response.data ?? const []),
      contentType: (type ?? '').split(';').first.trim().toLowerCase(),
    );
  }

  static String _extensionOf(String contentType) => switch (contentType) {
    'application/pdf' => '.pdf',
    'image/png' => '.png',
    'image/webp' => '.webp',
    _ => '.jpg',
  };
}

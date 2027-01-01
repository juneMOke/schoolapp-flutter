import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_documents.dart';
import 'package:school_app_flutter/features/documents/data/utils/editique_failure_mapper.dart';

class PayrollPaymentDocumentsImpl implements PayrollPaymentDocuments {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const PayrollPaymentDocumentsImpl(this._dio, this._extras);

  @override
  Future<Either<Failure, Uint8List>> signatureSheet(String paymentId) async {
    try {
      final response = await _dio.get<List<int>>(
        AppConstants.payrollPaymentSignatureSheetEndpoint.replaceFirst(
          '{id}',
          Uri.encodeComponent(paymentId),
        ),
        options: Options(
          extra: _extras,
          responseType: ResponseType.bytes,
          headers: const {'Accept': AppConstants.pdfAcceptHeader},
        ),
      );
      final bytes = Uint8List.fromList(response.data ?? const []);
      return bytes.isEmpty
          ? const Left(ServerFailure('Feuille vide'))
          : Right(bytes);
    } on DioException catch (e) {
      return Left(EditiqueFailureMapper.fromDioException(e));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }
}

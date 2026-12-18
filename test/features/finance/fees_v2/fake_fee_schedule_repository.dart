import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_write.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/repositories/fee_schedule_repository.dart';

import 'fee_schedule_fixture.dart';

/// Un dépôt en mémoire : il rend [data] (ou [loadFailure]) et note chaque
/// écriture ; [writeResult] décide de la réponse du « serveur ».
class FakeFeeScheduleRepository implements FeeScheduleRepository {
  FeeScheduleData data;
  Failure? loadFailure;
  Either<Failure, FeeWriteOutcome> writeResult = const Right(
    FeeWriteOutcome(feeItemId: 'fi-new'),
  );
  final created = <FeeItemWrite>[];
  final updated = <FeeItemWrite>[];
  final deleted = <(String, String?)>[];
  int loads = 0;

  FakeFeeScheduleRepository({FeeScheduleData? data}) : data = data ?? demoData;

  @override
  Future<Either<Failure, FeeScheduleData>> load(
    AcademicYearContext context,
  ) async {
    loads++;
    final f = loadFailure;
    return f == null ? Right(data) : Left(f);
  }

  @override
  Future<Either<Failure, FeeWriteOutcome>> create(FeeItemWrite fee) async {
    created.add(fee);
    return writeResult;
  }

  @override
  Future<Either<Failure, FeeWriteOutcome>> update(FeeItemWrite fee) async {
    updated.add(fee);
    return writeResult;
  }

  @override
  Future<Either<Failure, FeeWriteOutcome>> delete(
    String feeItemId, {
    String? levelId,
  }) async {
    deleted.add((feeItemId, levelId));
    return writeResult;
  }

  @override
  Future<Either<Failure, PrintableDocument>> classSheet({
    required String academicYearId,
    required String levelId,
  }) async => const Left(NetworkFailure('hors ligne'));

  @override
  Future<Either<Failure, PrintableDocument>> schoolGrid(
    String academicYearId,
  ) async => const Left(NetworkFailure('hors ligne'));
}

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/enrollment/data/datasources/enrollment_directory_api.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_directory_repository.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

class EnrollmentDirectoryRepositoryImpl
    implements EnrollmentDirectoryRepository {
  final EnrollmentDirectoryApi _api;

  const EnrollmentDirectoryRepositoryImpl(this._api);

  @override
  Future<Either<Failure, StudentDirectoryPage>> students(
    StudentDirectoryQuery query,
  ) => guardOnline(() => _api.students(query));

  @override
  Future<Either<Failure, CashReportFile>> export(
    StudentDirectoryQuery query,
    CashReportFormat format,
  ) => guardOnline(() => _api.export(query, format));

  @override
  Future<Either<Failure, CashReportFile>> pendingReenrollmentXlsx([
    PendingReenrollmentQuery? query,
  ]) => guardOnline(() => _api.pendingReenrollmentXlsx(query));

  @override
  Future<Either<Failure, Unit>> setReenrollmentDeadline(
    String academicYearId,
    String? deadline,
  ) => guardOnline(() async {
    await _api.setReenrollmentDeadline(academicYearId, deadline);
    return unit;
  });
}

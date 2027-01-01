import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';

/// Les lignes de l'année et le réglage qui fixe le périmètre (R1).
class FirstEnrollmentSnapshot extends Equatable {
  final List<FirstEnrollmentRow> rows;

  /// `CHECKBOX`, `REENROLLMENT_MODULE`, ou `null` tant que le référentiel ne
  /// l'a pas dit (tout est alors montré).
  final String? formerSource;

  const FirstEnrollmentSnapshot({required this.rows, this.formerSource});

  @override
  List<Object?> get props => [rows, formerSource];
}

abstract class FirstEnrollmentRepository {
  Future<Either<Failure, FirstEnrollmentSnapshot>> load(String academicYearId);
}

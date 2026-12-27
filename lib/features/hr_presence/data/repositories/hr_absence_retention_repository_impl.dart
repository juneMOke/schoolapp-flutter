import 'package:school_app_flutter/features/hr_presence/data/local/hr_absence_retention_dao.dart';
import 'package:school_app_flutter/features/hr_presence/domain/repositories/hr_absence_retention_repository.dart';

class HrAbsenceRetentionRepositoryImpl implements HrAbsenceRetentionRepository {
  final HrAbsenceRetentionDao _dao;

  const HrAbsenceRetentionRepositoryImpl(this._dao);

  @override
  Future<Set<String>> ofMonth(String schoolId, String month) =>
      _dao.ofMonth(schoolId, month);

  @override
  Future<void> retain(
    String schoolId,
    Iterable<({String staffMemberId, String day})> absences, {
    required int nowMs,
  }) => _dao.retain(schoolId, absences, nowMs: nowMs);

  @override
  Future<void> forget(String schoolId, String staffMemberId, String day) =>
      _dao.forget(schoolId, staffMemberId, day);
}

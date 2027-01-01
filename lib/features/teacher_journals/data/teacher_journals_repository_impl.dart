import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/teacher_journals/data/teacher_journals_wire.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/repositories/teacher_journals_repository.dart';

class TeacherJournalsRepositoryImpl implements TeacherJournalsRepository {
  static const _root = AppConstants.academicsTeacherJournalsEndpoint;

  final Dio _dio;
  final Map<String, dynamic> _extras;
  final DateTime Function() _now;

  const TeacherJournalsRepositoryImpl({
    required Dio dio,
    required Map<String, dynamic> extras,
    DateTime Function() now = DateTime.now,
  }) : _dio = dio,
       _extras = extras,
       _now = now;

  Future<Either<Failure, T>> _call<T>(
    String method,
    String path,
    T Function(Object? body) read, {
    Map<String, Object> query = const {},
    Object? body,
  }) => guardOnline(() async {
    final response = await _dio.request<Object?>(
      path,
      queryParameters: query,
      data: body,
      options: Options(method: method, extra: _extras),
    );
    return read(response.data);
  });

  @override
  Future<Either<Failure, TeacherJournalsWeek>> week({DateTime? monday}) =>
      _call(
        'GET',
        _root,
        TeacherJournalsWire.week,
        query: {
          if (monday != null) 'semaine': TeacherJournalsWire.dayParam(monday),
        },
      );

  @override
  Future<Either<Failure, JournalGesture>> sign(
    String teacherId,
    DateTime day,
  ) => _call('PUT', _visa(teacherId, day), TeacherJournalsWire.gesture);

  @override
  Future<Either<Failure, Unit>> unsign(String teacherId, DateTime day) =>
      _call('DELETE', _visa(teacherId, day), (_) => unit);

  @override
  Future<Either<Failure, TeacherJournalSheet>> sheet(
    String teacherId, {
    DateTime? monday,
  }) => _call(
    'GET',
    '$_root/$teacherId',
    (body) =>
        TeacherJournalsWire.sheet(body, now: SchoolTime.wallClock(_now())),
    query: {
      if (monday != null) 'semaine': TeacherJournalsWire.dayParam(monday),
    },
  );

  @override
  Future<Either<Failure, JournalRemark>> remark(RemarkDraft draft) => _call(
    'POST',
    '$_root/remarques',
    TeacherJournalsWire.remark,
    body: {
      'id': draft.id,
      'teacherId': draft.teacherId,
      'date': TeacherJournalsWire.dayParam(draft.date),
      'coursId': draft.courseId,
      'timeSlotId': draft.timeSlotId,
      'texte': draft.text,
    },
  );

  @override
  Future<Either<Failure, Map<String, ReminderResult>>> remind({
    required String id,
    required DateTime monday,
    required List<String> teacherIds,
    required String message,
  }) => _call(
    'POST',
    '$_root/relances',
    TeacherJournalsWire.reminders,
    body: {
      'id': id,
      'semaine': TeacherJournalsWire.dayParam(monday),
      'teacherIds': teacherIds,
      'message': message,
    },
  );

  @override
  Future<Either<Failure, List<UnreadReply>>> replies() =>
      _call('GET', '$_root/reponses', TeacherJournalsWire.replies);

  @override
  Future<Either<Failure, Unit>> markRead(String replyId) =>
      _call('PUT', '$_root/reponses/$replyId/lue', (_) => unit);

  static String _visa(String teacherId, DateTime day) =>
      '$_root/$teacherId/visas/${TeacherJournalsWire.dayParam(day)}';
}

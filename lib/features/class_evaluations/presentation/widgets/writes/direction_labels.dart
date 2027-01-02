import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_gesture.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_writes.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

abstract final class DirectionLabels {
  /// Ce que le serveur a refusé, avec la classe qui bloque s'il y en a
  /// plusieurs ; sans réponse, on ne sait pas si c'est écrit.
  static String failure(
    AppLocalizations l10n,
    Failure failure, {
    List<CourseTracking> courses = const [],
  }) {
    if (!DirectionRefusal.isSure(failure)) return l10n.crsDirNoAnswer;
    if (failure is UnauthorizedFailure) return l10n.crsDirNoRight;
    if (failure is NotFoundFailure) return l10n.crsDirGone;
    final reason = _reason(l10n, DirectionRefusal.codeOf(failure));
    final id = DirectionRefusal.courseOf(failure);
    final course = courses.length < 2
        ? null
        : courses.where((c) => c.coursId == id).firstOrNull;
    return course == null
        ? l10n.crsDirRefused(reason)
        : l10n.crsDirRefusedFor(course.className, reason);
  }

  static String _reason(AppLocalizations l10n, String? code) => switch (code) {
    DirectionRefusal.changed => l10n.crsDirReasonChanged,
    DirectionRefusal.past => l10n.crsDirReasonPast,
    EvaluationGestureCodes.alreadyUsed => l10n.crsEdReasonUsed,
    EvaluationGestureCodes.locked => l10n.crsEdReasonLocked,
    EvaluationGestureCodes.periodClosed => l10n.crsEdReasonClosed,
    EvaluationGestureCodes.examNotAllowed ||
    EvaluationGestureCodes.noExam => l10n.crsEdReasonExam,
    EvaluationGestureCodes.maxReached => l10n.crsDirReasonExamTaken,
    EvaluationGestureCodes.chapitreMismatch => l10n.crsEdReasonChapter,
    EvaluationGestureCodes.coursStopped => l10n.crsEdReasonStopped,
    _ => l10n.crsEdReasonOther,
  };

  static String classes(AppLocalizations l10n, List<String> names) =>
      names.length == 1
      ? names.single
      : l10n.crsNwAnd(names.take(names.length - 1).join(', '), names.last);
}

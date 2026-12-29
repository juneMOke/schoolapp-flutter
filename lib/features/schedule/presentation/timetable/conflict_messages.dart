import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un conflit nomme la classe, et dit quand il vient de son brouillon : le
/// planificateur sait alors que rien n'est encore publié là-bas.
extension ConflictMessages on AppLocalizations {
  /// « Kalala a déjà cours en 7e CTEB A ».
  String teacherBusy(String teacher, TeacherBooking booking) => booking.isDraft
      ? agdTtBusyInDraft(teacher, booking.classroomLabel)
      : classTimetableBusyIn(teacher, booking.classroomLabel);

  /// « Conflit avec 7e CTEB A ».
  String conflictWith(TeacherBooking booking) => booking.isDraft
      ? agdTtConflictDraft(booking.classroomLabel)
      : classTimetableConflictWith(booking.classroomLabel);
}

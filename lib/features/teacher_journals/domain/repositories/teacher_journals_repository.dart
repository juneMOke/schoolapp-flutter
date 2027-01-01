import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';

/// Ce que le serveur accepte au plus.
abstract final class TeacherJournalLimits {
  static const int remark = 2000;
  static const int reminder = 1000;
}

/// Une remarque à envoyer. Renvoyer le même [id] ne l'écrit pas deux fois.
/// Le cours et le créneau vont ensemble ; sans eux, elle porte sur la journée.
typedef RemarkDraft = ({
  String id,
  String teacherId,
  DateTime date,
  String? courseId,
  String? timeSlotId,
  String text,
});

/// Les journaux des enseignants, suivis par la direction. Tout est en ligne :
/// sa tablette n'a ni les emplois du temps ni les journaux.
abstract interface class TeacherJournalsRepository {
  /// [monday] nul : la semaine en cours, selon le serveur.
  Future<Either<Failure, TeacherJournalsWeek>> week({DateTime? monday});

  Future<Either<Failure, JournalGesture>> sign(String teacherId, DateTime day);

  Future<Either<Failure, Unit>> unsign(String teacherId, DateTime day);

  Future<Either<Failure, TeacherJournalSheet>> sheet(
    String teacherId, {
    DateTime? monday,
  });

  Future<Either<Failure, JournalRemark>> remark(RemarkDraft draft);

  /// Une relance par jour et par enseignant : chacun rend son résultat.
  Future<Either<Failure, Map<String, ReminderResult>>> remind({
    required String id,
    required DateTime monday,
    required List<String> teacherIds,
    required String message,
  });

  /// Les réponses non lues, toutes semaines confondues.
  Future<Either<Failure, List<UnreadReply>>> replies();

  Future<Either<Failure, Unit>> markRead(String replyId);
}

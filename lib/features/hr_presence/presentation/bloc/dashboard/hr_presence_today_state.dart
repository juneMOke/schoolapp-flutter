import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/dashboard/morning_board.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

/// Ce que le tableau de bord montre quelle que soit la période choisie.
class HrPresenceTodayState extends Equatable {
  /// Aujourd'hui, au jour civil de l'école ; vide avant la première lecture.
  final String today;

  /// Le registre de la tablette ; `null` tant qu'il n'est pas lu.
  final MorningBoard? board;

  /// Tout le fichier de la tablette, par identifiant : les cartes nomment des
  /// agents que le serveur ne désigne que par leur identifiant.
  final Map<String, StaffMember> members;
  final Failure? boardFailure;
  final HrAttendanceOverview? overview;
  final Failure? overviewFailure;

  const HrPresenceTodayState({
    this.today = '',
    this.board,
    this.members = const {},
    this.boardFailure,
    this.overview,
    this.overviewFailure,
  });

  /// Le fichier du personnel de la tablette est lu, et vide.
  bool get fileEmpty => board != null && members.isEmpty;

  /// Un jour fermé du calendrier n'est connu que de la vue d'ensemble ; sans
  /// elle, on s'en tient aux jours de semaine.
  bool get isClassDay =>
      today.isNotEmpty &&
      SchoolDayCalendar.isWeekday(today) &&
      (overview?.date != today || (overview?.classDay ?? true));

  /// Le registre du matin, quand quelqu'un y est attendu.
  MorningBoard? get expectedBoard => isClassDay ? board : null;

  HrPresenceTodayState withBoard({
    required String today,
    required MorningBoard board,
    required Map<String, StaffMember> members,
  }) => HrPresenceTodayState(
    today: today,
    board: board,
    members: members,
    overview: overview,
    overviewFailure: overviewFailure,
  );

  HrPresenceTodayState withBoardFailure(String today, Failure failure) =>
      HrPresenceTodayState(
        today: today,
        board: board,
        members: members,
        boardFailure: failure,
        overview: overview,
        overviewFailure: overviewFailure,
      );

  /// Une vue d'ensemble lue, son échec, ou (sans argument) sa relecture.
  HrPresenceTodayState withOverview({
    HrAttendanceOverview? overview,
    Failure? failure,
  }) => HrPresenceTodayState(
    today: today,
    board: board,
    members: members,
    boardFailure: boardFailure,
    overview: overview,
    overviewFailure: failure,
  );

  @override
  List<Object?> get props => [
    today,
    board,
    members,
    boardFailure,
    overview,
    overviewFailure,
  ];
}

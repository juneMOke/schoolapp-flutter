import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/hr_presence/domain/dashboard/morning_board.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';

/// Une ligne de « À traiter » : ce qui attend, et où l'on va le régler.
sealed class DashboardTodoLine extends Equatable {
  const DashboardTodoLine();
}

/// Les agents pas encore pointés ce matin → le registre du jour.
class WaitingThisMorning extends DashboardTodoLine {
  final int count;

  const WaitingThisMorning(this.count);

  @override
  List<Object?> get props => [count];
}

/// Les absences non justifiées du mois → la fenêtre des agents concernés.
class UnjustifiedThisMonth extends DashboardTodoLine {
  final int count;

  /// Du plus touché au moins touché.
  final List<String> agents;

  const UnjustifiedThisMonth(this.count, this.agents);

  @override
  List<Object?> get props => [count, agents];
}

/// Les agents en retard trois fois ou plus → leur fenêtre.
class FrequentlyLate extends DashboardTodoLine {
  final List<String> agents;

  const FrequentlyLate(this.agents);

  @override
  List<Object?> get props => [agents];
}

/// Les jours-agent oubliés avant aujourd'hui → le registre du premier trou.
class UnscoredBefore extends DashboardTodoLine {
  final int count;
  final String? firstDay;

  const UnscoredBefore(this.count, this.firstDay);

  @override
  List<Object?> get props => [count, firstDay];
}

/// Un agent aux absences répétées → sa fenêtre.
class RepeatedlyAbsent extends DashboardTodoLine {
  final String agent;
  final int count;

  const RepeatedlyAbsent(this.agent, this.count);

  @override
  List<Object?> get props => [agent, count];
}

/// Les lignes de « À traiter », dans l'ordre de la spec (R8).
abstract final class DashboardTodo {
  /// Alertes d'absences répétées montrées au plus.
  static const int maxRepeated = 2;

  /// [board] `null` : le registre de la tablette n'est pas lu, ou aujourd'hui
  /// n'est pas un jour de classe — personne n'est attendu.
  static List<DashboardTodoLine> lines({
    MorningBoard? board,
    HrAttendanceTodo todo = HrAttendanceTodo.none,
  }) {
    final waiting = board?.waiting.length ?? 0;
    return [
      if (waiting > 0) WaitingThisMorning(waiting),
      if (todo.unjustifiedTotal > 0)
        UnjustifiedThisMonth(
          todo.unjustifiedTotal,
          _ids(todo.unjustifiedAbsences),
        ),
      if (todo.frequentLate.isNotEmpty) FrequentlyLate(_ids(todo.frequentLate)),
      if (todo.unscoredBefore > 0)
        UnscoredBefore(todo.unscoredBefore, todo.firstUnscoredDate),
      for (final agent in todo.repeated.take(maxRepeated))
        RepeatedlyAbsent(agent.staffMemberId, agent.count),
    ];
  }

  static List<String> _ids(List<HrAttendanceAgentCount> agents) => [
    for (final agent in agents) agent.staffMemberId,
  ];
}

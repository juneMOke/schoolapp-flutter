import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/dashboard/morning_board.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_attendance_stats_use_cases.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_today_state.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_sync_signals.dart';

export 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_today_state.dart';

/// Les cartes qui ne suivent pas la période : « Ce matin », toujours lu sur
/// la tablette, et la vue d'ensemble du mois (à traiter, paie, tendance,
/// catégories), du serveur ou de la tablette.
///
/// Les deux lectures sont indépendantes : l'une peut échouer sans emporter
/// l'autre. Une relecture garde les chiffres à l'écran jusqu'à la réponse.
class HrPresenceTodayCubit extends Cubit<HrPresenceTodayState> {
  final LoadStaffAttendanceUseCase _loadRegister;
  final GetHrAttendanceOverviewUseCase _getOverview;
  final StaffSyncSignals _signals;
  final DateTime Function() _now;

  void Function()? _unwatch;
  int _ticket = 0;

  HrPresenceTodayCubit({
    required LoadStaffAttendanceUseCase loadRegister,
    required GetHrAttendanceOverviewUseCase getOverview,
    required StaffSyncSignals signals,
    DateTime Function() now = DateTime.now,
  }) : _loadRegister = loadRegister,
       _getOverview = getOverview,
       _signals = signals,
       _now = now,
       super(const HrPresenceTodayState());

  Future<void> start() {
    _unwatch ??= _signals.watch(() => unawaited(reload()));
    return reload();
  }

  Future<void> reload() async {
    final ticket = ++_ticket;
    final today = SchoolDayCalendar.dayOf(SchoolTime.today(_now()));
    await Future.wait([_readRegister(today, ticket), _readOverview(ticket)]);
  }

  Future<void> _readRegister(String today, int ticket) async {
    final result = await _loadRegister(from: today, to: today);
    if (isClosed || ticket != _ticket) return;
    result.fold(
      (failure) => emit(state.withBoardFailure(today, failure)),
      (snapshot) => emit(
        state.withBoard(
          today: today,
          board: MorningBoard.of(snapshot, day: today),
          members: {for (final member in snapshot.members) member.id: member},
        ),
      ),
    );
  }

  Future<void> _readOverview(int ticket) async {
    // Après un échec, la relecture se voit : le squelette remplace l'erreur.
    if (state.overviewFailure != null) emit(state.withOverview());
    final result = await _getOverview();
    if (isClosed || ticket != _ticket) return;
    result.fold((failure) {
      if (state.overview != null) return;
      emit(state.withOverview(failure: failure));
    }, (overview) => emit(state.withOverview(overview: overview)));
  }

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}

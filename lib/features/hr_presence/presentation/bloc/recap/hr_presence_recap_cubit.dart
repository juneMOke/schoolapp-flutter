import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_absence_retention_use_cases.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_attendance_stats_use_cases.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_state.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_commands.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_notice.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_sync_signals.dart';

export 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_state.dart';

/// Le récapitulatif pour la paie : les totaux du mois **lus au serveur**
/// (route 5, D1), et la clôture **écrite sur la tablette** puis envoyée par
/// l'outbox, comme au Pointage — elle se pose hors ligne.
///
/// « Retenir » une absence est un choix gardé sur la tablette : il fait
/// avancer la clôture et ne change aucun montant.
///
/// La clôture n'est qu'un verrou : rien n'est transmis, la Paie lit le
/// résumé du mois clos (E4). La direction peut le rouvrir, motif à l'appui,
/// tant que sa paie n'est pas validée.
class HrPresenceRecapCubit extends Cubit<HrPresenceRecapState> {
  final GetHrAttendanceRecapUseCase _getRecap;
  final LoadStaffAttendanceUseCase _loadLocal;
  final CountUnsyncedStaffAttendanceUseCase _countUnsynced;
  final StaffAttendanceCommands _commands;
  final StaffSyncSignals _signals;
  final HrAbsenceRetentionUseCases _retentions;
  final String? Function() _schoolId;
  final DateTime Function() _now;
  void Function()? _unwatch;
  int _ticket = 0;

  HrPresenceRecapCubit({
    required GetHrAttendanceRecapUseCase getRecap,
    required LoadStaffAttendanceUseCase loadLocal,
    required CountUnsyncedStaffAttendanceUseCase countUnsynced,
    required StaffAttendanceCommands commands,
    required StaffSyncSignals signals,
    required HrAbsenceRetentionUseCases retentions,
    required String? Function() schoolId,
    DateTime? yearStart,
    DateTime Function() now = DateTime.now,
  }) : _getRecap = getRecap,
       _loadLocal = loadLocal,
       _countUnsynced = countUnsynced,
       _commands = commands,
       _signals = signals,
       _retentions = retentions,
       _schoolId = schoolId,
       _now = now,
       super(_initial(yearStart, now()));

  static HrPresenceRecapState _initial(DateTime? yearStart, DateTime now) {
    final current = SchoolDayCalendar.monthOf(
      // Le mois de l'école, comme le serveur : pas celui de la tablette.
      SchoolDayCalendar.dayOf(SchoolTime.today(now)),
    );
    return HrPresenceRecapState(
      month: current,
      currentMonth: current,
      firstMonth: yearStart == null
          ? null
          : SchoolDayCalendar.monthOf(SchoolDayCalendar.dayOf(yearStart)),
    );
  }

  /// Le jour de l'école, `AAAA-MM-JJ`.
  String get today => SchoolDayCalendar.dayOfFields(SchoolTime.today(_now()));

  Future<void> load() {
    // Un envoi achevé (la clôture, un pointage) change ce que sait le
    // serveur : relire, sans squelette.
    _unwatch ??= _signals.watch(() => unawaited(_read(silent: true)));
    return _read();
  }

  Future<void> retry() => _read();

  /// Relit après une justification, sans squelette.
  Future<void> refresh() => _read(silent: true);

  Future<void> stepMonth(int direction) {
    if (direction < 0 && !state.canStepBack) return Future.value();
    final month = SchoolDayCalendar.addMonths(state.month, direction);
    if (month.compareTo(state.currentMonth) > 0) return Future.value();
    emit(state.copyWith(month: month));
    return _read();
  }

  Future<void> goCurrentMonth() {
    if (state.isCurrentMonth) return Future.value();
    emit(state.copyWith(month: state.currentMonth));
    return _read();
  }

  /// Le mois choisi dans le sélecteur ; à venir ou d'avant la rentrée, rien.
  Future<void> showMonth(String month) {
    if (!_isValid(month) || month == state.month) return Future.value();
    emit(state.copyWith(month: month));
    return _read();
  }

  /// Le mois lu dans l'adresse ; illisible, à venir ou d'avant la rentrée,
  /// le mois en cours.
  Future<void> applyLocation(String? month) {
    final asked = month != null && _isValid(month) ? month : state.currentMonth;
    if (asked == state.month) return Future.value();
    emit(state.copyWith(month: asked));
    return _read();
  }

  bool _isValid(String month) =>
      SchoolDayCalendar.isDay('$month-01') &&
      month.compareTo(state.currentMonth) <= 0 &&
      (state.firstMonth == null || month.compareTo(state.firstMonth!) >= 0);

  void setText(String text) {
    if (text != state.text) emit(state.copyWith(text: text));
  }

  /// Le contrat lu dans l'adresse ; inconnu, tous.
  void applyContract(StaffContractFilter? contract) {
    if (contract != state.contract) emit(state.copyWith(contract: contract));
  }

  /// Le filtre « avec retenue » lu dans l'adresse.
  void applyDeducted(bool deductedOnly) {
    if (deductedOnly != state.deductedOnly) {
      emit(state.copyWith(deductedOnly: deductedOnly));
    }
  }

  /// L'agent dont la fenêtre est ouverte ; `null` la dit fermée.
  void setOpenAgent(String? staffMemberId) {
    if (staffMemberId != state.openAgentId) {
      emit(state.copyWith(openAgentId: staffMemberId));
    }
  }

  void clearFilters() =>
      emit(state.copyWith(text: '', contract: null, deductedOnly: false));

  /// Confirme la retenue de ces absences, sur cette tablette. `false` : rien
  /// n'a été écrit.
  Future<bool> retain(List<HrAttendanceUnjustifiedDay> absences) async {
    final school = _schoolId();
    if (school == null || absences.isEmpty) return false;
    final month = state.month;
    final written = await _retentions.retain(school, [
      for (final absence in absences)
        (staffMemberId: absence.staffMemberId, day: absence.date),
    ], nowMs: _now().millisecondsSinceEpoch);
    if (written.isLeft()) return false;
    if (!isClosed && state.month == month) {
      emit(
        state.copyWith(
          retained: {
            ...state.retained,
            for (final absence in absences)
              HrAbsenceRetentionUseCases.keyOf(
                absence.staffMemberId,
                absence.date,
              ),
          },
        ),
      );
    }
    return true;
  }

  /// Une absence justifiée : le choix de la retenir s'efface, et les chiffres
  /// se relisent.
  Future<void> justified(String staffMemberId, String day) async {
    final school = _schoolId();
    if (school != null) {
      await _retentions.forget(school, staffMemberId, day);
    }
    if (!isClosed) await refresh();
  }

  /// Pose la clôture du mois affiché sur la tablette ; l'outbox l'envoie.
  /// Rend l'annonce à faire.
  Future<StaffAttendanceNotice?> closeMonth() async {
    if (state.closingBusy || state.isClosed) return null;
    emit(state.copyWith(closingBusy: true));
    final notice = await _commands.closeMonth(state.month);
    if (isClosed) return notice;
    emit(state.copyWith(closingBusy: false));
    await _readLocal(_ticket);
    return notice;
  }

  /// Rouvre le mois affiché, motif à l'appui ; l'outbox l'envoie. Rend
  /// l'annonce à faire.
  Future<StaffAttendanceNotice?> reopenMonth(String reason) async {
    if (state.reopeningBusy || !state.isClosed) return null;
    emit(state.copyWith(reopeningBusy: true));
    final notice = await _commands.reopenMonth(state.month, reason);
    if (isClosed) return notice;
    emit(state.copyWith(reopeningBusy: false));
    await _readLocal(_ticket);
    return notice;
  }

  Future<void> _read({bool silent = false}) async {
    final ticket = ++_ticket;
    if (!silent || state.recap == null) {
      emit(
        state.copyWith(
          status: HrPresenceRecapStatus.loading,
          recap: null,
          failure: null,
          localLock: null,
          unsynced: 0,
          unsyncedByAgent: const {},
          failed: 0,
          retained: const {},
        ),
      );
    }
    unawaited(_readLocal(ticket));
    final result = await _getRecap(state.month);
    // Lues après la réponse, avant d'afficher : un choix posé pendant
    // l'attente compte, et une absence tranchée ne repasse pas par « à
    // trancher ».
    final retained = await _readRetentions(state.month);
    if (isClosed || ticket != _ticket) return;
    result.fold(
      (failure) {
        if (silent && state.recap != null) return;
        emit(
          state.copyWith(
            status: HrPresenceRecapStatus.failure,
            failure: failure,
          ),
        );
      },
      (recap) => emit(
        state.copyWith(
          status: HrPresenceRecapStatus.ready,
          recap: recap,
          retained: retained,
        ),
      ),
    );
  }

  Future<Set<String>?> _readRetentions(String month) async {
    final school = _schoolId();
    if (school == null) return null;
    final read = await _retentions.ofMonth(school, month);
    return read.fold((_) => null, (choices) => choices);
  }

  /// Le verrou du mois et les pointages non envoyés : la tablette seule.
  Future<void> _readLocal(int ticket) async {
    final month = state.month;
    final from = SchoolDayCalendar.firstOf(month);
    final to = SchoolDayCalendar.daysOf(month).last;
    final local = await _loadLocal(from: from, to: to);
    final byAgent = await _countUnsynced.byAgent(from: from, to: to);
    if (isClosed || ticket != _ticket) return;
    emit(
      state.copyWith(
        localLock: local.fold(
          (_) => state.localLock,
          (s) => s.monthLock(month),
        ),
        failed: local.fold(
          (_) => state.failed,
          (s) => s.records.values
              .expand((days) => days.values)
              .where((record) => record.syncState == RecordSyncState.failed)
              .length,
        ),
        unsynced: byAgent.fold(
          (_) => state.unsynced,
          (counts) => counts.values.fold<int>(0, (sum, n) => sum + n),
        ),
        unsyncedByAgent: byAgent.fold((_) => state.unsyncedByAgent, (c) => c),
      ),
    );
  }

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_attendance_stats_use_cases.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_state.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_sync_signals.dart';

export 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_state.dart';

/// La Fiche individuelle : un profil par agent sur le mois ou l'année.
/// Changer de portée relit ; recherche, catégorie, profil, tri et page se
/// jouent sur les lignes déjà lues. L'agent ouvert est ici pour que l'adresse
/// le retienne.
class HrPresenceProfilesCubit extends Cubit<HrPresenceProfilesState> {
  final GetHrAttendanceProfilesUseCase _getProfiles;
  final CountUnsyncedStaffAttendanceUseCase? _countUnsynced;
  final StaffSyncSignals? _signals;
  void Function()? _unwatch;
  int _ticket = 0;

  HrPresenceProfilesCubit({
    required GetHrAttendanceProfilesUseCase getProfiles,
    CountUnsyncedStaffAttendanceUseCase? countUnsynced,
    StaffSyncSignals? signals,
    DateTime? yearStart,
    DateTime Function() now = DateTime.now,
  }) : _getProfiles = getProfiles,
       _countUnsynced = countUnsynced,
       _signals = signals,
       super(_initial(yearStart, now()));

  static HrPresenceProfilesState _initial(DateTime? yearStart, DateTime now) {
    final current = SchoolDayCalendar.monthOf(
      // Le mois de l'école, comme le serveur : pas celui de la tablette.
      SchoolDayCalendar.dayOf(SchoolTime.today(now)),
    );
    return HrPresenceProfilesState(
      month: current,
      currentMonth: current,
      firstMonth: yearStart == null
          ? null
          : SchoolDayCalendar.monthOf(SchoolDayCalendar.dayOf(yearStart)),
    );
  }

  Future<void> load() {
    // Un pointage envoyé ou reçu change les profils : relire en silence.
    _unwatch ??= _signals?.watch(() => unawaited(refresh()));
    return _read();
  }

  Future<void> setYearly(bool yearly) {
    if (yearly == state.yearly) return Future.value();
    emit(state.copyWith(yearly: yearly, page: 1));
    return _read();
  }

  Future<void> stepMonth(int direction) {
    if (direction < 0 && !state.canStepBack) return Future.value();
    final month = SchoolDayCalendar.addMonths(state.month, direction);
    if (month.compareTo(state.currentMonth) > 0) return Future.value();
    emit(state.copyWith(month: month, page: 1));
    return _read();
  }

  Future<void> goCurrentMonth() {
    if (state.isCurrentMonth && !state.yearly) return Future.value();
    emit(state.copyWith(month: state.currentMonth, yearly: false, page: 1));
    return _read();
  }

  /// La portée et l'agent lus dans l'adresse ; un mois illisible, à venir ou
  /// d'avant la rentrée vaut le mois en cours. Sous l'année, un mois écrit
  /// dit que la fenêtre montre ce mois-là.
  Future<void> applyLocation({
    required bool yearly,
    String? month,
    StaffCategory? category,
    PresenceProfile? profile,
    HrProfileSort sort = HrProfileSort.name,
    bool? ascending,
    String? agentId,
  }) {
    final asked = _validMonth(month);
    final shown = asked ?? (yearly ? state.month : state.currentMonth);
    final reread = yearly != state.yearly || (!yearly && shown != state.month);
    final next = state.copyWith(
      yearly: yearly,
      month: shown,
      category: category,
      profile: profile,
      sort: sort,
      ascending: ascending ?? sort.ascendingFirst,
      openAgent: agentId == null
          ? null
          : (id: agentId, annual: yearly && asked == null),
    );
    if (next == state) return Future.value();
    // Seule la fenêtre s'ouvre ou se ferme : la liste garde sa page.
    final sameList = next.copyWith(openAgent: state.openAgent) == state;
    emit(sameList ? next : next.copyWith(page: 1));
    return reread ? _read() : Future.value();
  }

  String? _validMonth(String? month) {
    if (month == null || !SchoolDayCalendar.isDay('$month-01')) return null;
    if (month.compareTo(state.currentMonth) > 0) return null;
    final first = state.firstMonth;
    if (first != null && month.compareTo(first) < 0) return null;
    return month;
  }

  void setText(String text) {
    if (text != state.text) emit(state.copyWith(text: text, page: 1));
  }

  void setCategory(StaffCategory? category) =>
      emit(state.copyWith(category: category, page: 1));

  /// Un second appui sur la tuile active la retire.
  void toggleProfile(PresenceProfile? profile) => emit(
    state.copyWith(profile: state.profile == profile ? null : profile, page: 1),
  );

  void clearFilters() =>
      emit(state.copyWith(text: '', category: null, profile: null, page: 1));

  /// Une autre colonne prend son sens d'usage ; la même s'inverse.
  void sortBy(HrProfileSort sort) => emit(
    state.copyWith(
      sort: sort,
      ascending: sort == state.sort ? !state.ascending : sort.ascendingFirst,
      page: 1,
    ),
  );

  void setPage(int page) => emit(state.copyWith(page: page));

  void setPageSize(int size) => emit(state.copyWith(pageSize: size, page: 1));

  /// Ouvre la fenêtre d'un agent : sur le mois de la page, sur son année, ou
  /// sur [month] (une case de l'année).
  void openAgent(String id, {String? month}) {
    final asked = _validMonth(month);
    emit(
      state.copyWith(
        month: asked,
        openAgent: (id: id, annual: state.yearly && asked == null),
      ),
    );
  }

  /// La fenêtre est passée au voisin.
  void followAgent(String id) {
    final open = state.openAgent;
    if (open == null || open.id == id) return;
    emit(state.copyWith(openAgent: (id: id, annual: open.annual)));
  }

  /// La fenêtre a changé de mois : la page la suit — en vue mensuelle elle se
  /// relit, en vue annuelle elle retient seulement où l'on est, ou que la
  /// fenêtre montre l'année ([annual]).
  Future<void> followScope(String month, {required bool annual}) {
    final open = state.openAgent;
    if (state.yearly && annual && open != null) {
      emit(state.copyWith(openAgent: (id: open.id, annual: true)));
      return Future.value();
    }
    final asked = _validMonth(month);
    if (annual || asked == null) return Future.value();
    if (asked == state.month && open?.annual != true) return Future.value();
    emit(
      state.copyWith(
        month: asked,
        openAgent: open == null ? null : (id: open.id, annual: false),
      ),
    );
    return state.yearly ? Future.value() : _read();
  }

  void closeAgent() {
    if (state.openAgent != null) emit(state.copyWith(openAgent: null));
  }

  Future<void> retry() => _read();

  /// Relecture silencieuse : un échec garde la liste affichée.
  Future<void> refresh() => _read(silent: true);

  Future<void> _read({bool silent = false}) async {
    final ticket = ++_ticket;
    unawaited(_count(ticket));
    // Rien d'affiché à garder : la relecture est une première lecture.
    final quiet = silent && state.data != null;
    if (!quiet) {
      emit(
        state.copyWith(
          status: HrPresenceProfilesStatus.loading,
          data: null,
          failure: null,
        ),
      );
    }
    final result = await _getProfiles(state.scope);
    if (isClosed || ticket != _ticket) return;
    result.fold(
      (failure) {
        if (quiet) return;
        emit(
          state.copyWith(
            status: HrPresenceProfilesStatus.failure,
            failure: failure,
          ),
        );
      },
      (data) {
        emit(
          state.copyWith(
            status: HrPresenceProfilesStatus.ready,
            data: data,
            failure: null,
          ),
        );
      },
    );
  }

  Future<void> _count(int ticket) async {
    final count = _countUnsynced;
    if (count == null) return;
    final first = state.yearly
        ? state.firstMonth ?? state.currentMonth
        : state.month;
    final last = state.yearly ? state.currentMonth : state.month;
    final result = await count(
      from: SchoolDayCalendar.firstOf(first),
      to: SchoolDayCalendar.daysOf(last).last,
    );
    if (isClosed || ticket != _ticket) return;
    result.fold((_) {}, (value) => emit(state.copyWith(unsynced: value)));
  }

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}

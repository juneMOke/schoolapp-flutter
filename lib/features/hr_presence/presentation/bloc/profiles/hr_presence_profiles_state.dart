import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

enum HrPresenceProfilesStatus { loading, ready, failure }

const Object _undefined = Object();

/// L'agent dont la fenêtre est ouverte, et sur quoi : son année, ou le mois
/// de la page.
typedef HrPresenceOpenAgent = ({String id, bool annual});

class HrPresenceProfilesState extends Equatable {
  /// Le mois de la portée mensuelle `AAAA-MM` — gardé quand on passe à
  /// l'année, pour y revenir ; la fenêtre d'un agent partage le même.
  final String month;

  /// Le mois en cours `AAAA-MM` : la navigation s'y arrête.
  final String currentMonth;
  final String? firstMonth;
  final bool yearly;
  final HrPresenceProfilesStatus status;
  final HrAttendanceProfiles? data;
  final Failure? failure;
  final String text;
  final StaffCategory? category;

  /// La tuile de profil active ; un second appui la retire.
  final PresenceProfile? profile;
  final HrProfileSort sort;
  final bool ascending;

  /// À partir de 1.
  final int page;
  final int pageSize;
  final HrPresenceOpenAgent? openAgent;

  /// Les pointages de la portée encore sur la tablette.
  final int unsynced;

  const HrPresenceProfilesState({
    required this.month,
    required this.currentMonth,
    this.firstMonth,
    this.yearly = false,
    this.status = HrPresenceProfilesStatus.loading,
    this.data,
    this.failure,
    this.text = '',
    this.category,
    this.profile,
    this.sort = HrProfileSort.name,
    this.ascending = true,
    this.page = 1,
    this.pageSize = 10,
    this.openAgent,
    this.unsynced = 0,
  });

  HrProfileScope get scope =>
      yearly ? const HrProfileScope.year() : HrProfileScope.month(month);

  bool get isCurrentMonth => month == currentMonth;

  bool get canStepBack {
    final first = firstMonth;
    return first == null || month.compareTo(first) > 0;
  }

  bool get hasFilters =>
      text.trim().isNotEmpty || category != null || profile != null;

  /// Le mois affiché n'a aucun jour de classe.
  bool get isHoliday => !yearly && data?.classDays == 0;

  List<HrAttendanceProfileRow> get staff => data?.staff ?? const [];

  /// Un compte par profil, sur tout le personnel — pas sur les filtres.
  Map<PresenceProfile, int> get profileCounts {
    final counts = {for (final profile in PresenceProfile.values) profile: 0};
    for (final row in staff) {
      counts[row.profile] = counts[row.profile]! + 1;
    }
    return counts;
  }

  /// Les agents à surveiller, sur tout le personnel.
  List<HrAttendanceProfileRow> get watched =>
      HrPresenceProfileRanking.watched(staff);

  /// Les lignes retenues, dans l'ordre choisi : ce que la fenêtre parcourt.
  List<HrAttendanceProfileRow> get visibleRows =>
      HrPresenceProfileRanking.sorted(
        [
          for (final row in staff)
            if ((category == null || row.agent.category == category) &&
                (profile == null || row.profile == profile) &&
                SearchNormalizationHelper.containsAllWords([
                  row.agent.lastName,
                  row.agent.middleName,
                  row.agent.firstName,
                  row.agent.jobTitle,
                  row.agent.staffNumber,
                ], text))
              row,
        ],
        sort,
        ascending: ascending,
      );

  HrPresenceProfilesState copyWith({
    String? month,
    bool? yearly,
    HrPresenceProfilesStatus? status,
    Object? data = _undefined,
    Object? failure = _undefined,
    String? text,
    Object? category = _undefined,
    Object? profile = _undefined,
    HrProfileSort? sort,
    bool? ascending,
    int? page,
    int? pageSize,
    Object? openAgent = _undefined,
    int? unsynced,
  }) => HrPresenceProfilesState(
    month: month ?? this.month,
    currentMonth: currentMonth,
    firstMonth: firstMonth,
    yearly: yearly ?? this.yearly,
    status: status ?? this.status,
    data: identical(data, _undefined)
        ? this.data
        : data as HrAttendanceProfiles?,
    failure: identical(failure, _undefined)
        ? this.failure
        : failure as Failure?,
    text: text ?? this.text,
    category: identical(category, _undefined)
        ? this.category
        : category as StaffCategory?,
    profile: identical(profile, _undefined)
        ? this.profile
        : profile as PresenceProfile?,
    sort: sort ?? this.sort,
    ascending: ascending ?? this.ascending,
    page: page ?? this.page,
    pageSize: pageSize ?? this.pageSize,
    openAgent: identical(openAgent, _undefined)
        ? this.openAgent
        : openAgent as HrPresenceOpenAgent?,
    unsynced: unsynced ?? this.unsynced,
  );

  @override
  List<Object?> get props => [
    month,
    currentMonth,
    firstMonth,
    yearly,
    status,
    data,
    failure,
    text,
    category,
    profile,
    sort,
    ascending,
    page,
    pageSize,
    openAgent,
    unsynced,
  ];
}

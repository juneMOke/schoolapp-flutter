import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/person_name_comparator.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/recap/hr_recap_closing.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_lock.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';

enum HrPresenceRecapStatus { loading, ready, failure }

const Object _undefined = Object();

class HrPresenceRecapState extends Equatable {
  /// `AAAA-MM`.
  final String month;
  final String currentMonth;
  final String? firstMonth;
  final HrPresenceRecapStatus status;
  final HrAttendanceRecap? recap;
  final Failure? failure;

  /// Le verrou du mois sur la tablette : une clôture posée ici et pas encore
  /// reçue par le serveur, qui ne la voit pas encore.
  final StaffAttendanceLock? localLock;

  /// Pointages du mois encore sur la tablette (D1).
  final int unsynced;

  /// Les mêmes, par agent : sa ligne servie ne les compte pas encore.
  final Map<String, int> unsyncedByAgent;

  /// Les pointages du mois que le serveur a refusés : à reprendre au Registre.
  final int failed;

  /// Les absences dont la retenue est confirmée ici (`agent|jour`).
  final Set<String> retained;

  /// L'agent dont la fenêtre est ouverte ; il tient dans l'adresse.
  final String? openAgentId;
  final String text;

  /// `null` : tous les contrats.
  final StaffContractFilter? contract;

  /// Les seuls agents à qui le mois retient quelque chose.
  final bool deductedOnly;

  /// Une clôture est en cours d'écriture : le bouton se désarme.
  final bool closingBusy;

  /// Une réouverture est en cours d'écriture.
  final bool reopeningBusy;

  const HrPresenceRecapState({
    required this.month,
    required this.currentMonth,
    this.firstMonth,
    this.status = HrPresenceRecapStatus.loading,
    this.recap,
    this.failure,
    this.localLock,
    this.unsynced = 0,
    this.unsyncedByAgent = const {},
    this.failed = 0,
    this.retained = const {},
    this.openAgentId,
    this.text = '',
    this.contract,
    this.deductedOnly = false,
    this.closingBusy = false,
    this.reopeningBusy = false,
  });

  bool get isCurrentMonth => month == currentMonth;

  bool get canStepBack {
    final first = firstMonth;
    return first == null || month.compareTo(first) > 0;
  }

  /// Où en est la clôture ; `null` tant que le mois n'est pas lu.
  HrRecapClosing? get closing => recap == null
      ? null
      : HrRecapClosing(recap: recap!, lock: localLock, retained: retained);

  bool get isClosed => closing?.isClosed ?? (localLock?.locked ?? false);

  /// « Avec retenue » ne filtre que là où sa puce s'affiche : venu d'une
  /// adresse sur une école qui ne retient pas, il viderait l'écran sans
  /// moyen de le défaire.
  bool get deductedFilter => deductedOnly && (recap?.showsDeduction ?? true);

  bool get hasFilters =>
      text.trim().isNotEmpty || contract != null || deductedFilter;

  /// Pointages de cet agent encore sur la tablette.
  int unsyncedOf(String staffMemberId) => unsyncedByAgent[staffMemberId] ?? 0;

  List<HrAttendanceRecapRow> get _searched => [
    for (final row in recap?.staff ?? const <HrAttendanceRecapRow>[])
      if (SearchNormalizationHelper.containsAllWords([
        row.agent.lastName,
        row.agent.middleName,
        row.agent.firstName,
        row.agent.jobTitle,
        row.agent.staffNumber,
      ], text))
        row,
  ];

  /// Les agents de la recherche par filtre de contrat, pour les puces.
  Map<StaffContractFilter, int> get contractCounts {
    final counts = <StaffContractFilter, int>{};
    for (final row in _searched) {
      for (final filter in StaffContractFilter.values) {
        if (filter.matches(row.agent.contractKind)) {
          counts[filter] = (counts[filter] ?? 0) + 1;
        }
      }
    }
    return counts;
  }

  int get searchedCount => _searched.length;

  static bool _deducted(HrAttendanceRecapRow row) =>
      (row.pay?.absenceDeductionInCents ?? 0) > 0;

  List<HrAttendanceRecapRow> get _byContract => [
    for (final row in _searched)
      if (contract == null || contract!.matches(row.agent.contractKind)) row,
  ];

  /// Les agents de la recherche et du contrat à qui le mois retient.
  int get deductedCount => _byContract.where(_deducted).length;

  /// Le tableau : la plus grosse retenue d'abord, puis le nom. Deux devises ne
  /// se comparent pas : l'ordre des devises du bandeau départage.
  List<HrAttendanceRecapRow> get visibleRows => [
    for (final row in _byContract)
      if (!deductedFilter || _deducted(row)) row,
  ]..sort(_compare);

  int _compare(HrAttendanceRecapRow a, HrAttendanceRecapRow b) {
    final deductedA = _deducted(a);
    final deductedB = _deducted(b);
    if (deductedA != deductedB) return deductedA ? -1 : 1;
    if (deductedA) {
      final byCurrency = _currencyRank(a).compareTo(_currencyRank(b));
      if (byCurrency != 0) return byCurrency;
      final byAmount = b.pay!.absenceDeductionInCents!.compareTo(
        a.pay!.absenceDeductionInCents!,
      );
      if (byAmount != 0) return byAmount;
    }
    return _byName(a, b);
  }

  int _currencyRank(HrAttendanceRecapRow row) => (recap?.totals.amounts ?? [])
      .indexWhere((amount) => amount.currency == row.pay!.currency);

  static final _byName = PersonNameComparator.by<HrAttendanceRecapRow>(
    lastName: (row) => row.agent.lastName,
    surname: (row) => row.agent.middleName,
    firstName: (row) => row.agent.firstName,
    id: (row) => row.agent.staffMemberId,
  );

  HrPresenceRecapState copyWith({
    String? month,
    HrPresenceRecapStatus? status,
    Object? recap = _undefined,
    Object? failure = _undefined,
    Object? localLock = _undefined,
    int? unsynced,
    Map<String, int>? unsyncedByAgent,
    int? failed,
    Set<String>? retained,
    Object? openAgentId = _undefined,
    String? text,
    Object? contract = _undefined,
    bool? deductedOnly,
    bool? closingBusy,
    bool? reopeningBusy,
  }) => HrPresenceRecapState(
    month: month ?? this.month,
    currentMonth: currentMonth,
    firstMonth: firstMonth,
    status: status ?? this.status,
    recap: identical(recap, _undefined)
        ? this.recap
        : recap as HrAttendanceRecap?,
    failure: identical(failure, _undefined)
        ? this.failure
        : failure as Failure?,
    localLock: identical(localLock, _undefined)
        ? this.localLock
        : localLock as StaffAttendanceLock?,
    unsynced: unsynced ?? this.unsynced,
    unsyncedByAgent: unsyncedByAgent ?? this.unsyncedByAgent,
    failed: failed ?? this.failed,
    retained: retained ?? this.retained,
    openAgentId: identical(openAgentId, _undefined)
        ? this.openAgentId
        : openAgentId as String?,
    text: text ?? this.text,
    contract: identical(contract, _undefined)
        ? this.contract
        : contract as StaffContractFilter?,
    deductedOnly: deductedOnly ?? this.deductedOnly,
    closingBusy: closingBusy ?? this.closingBusy,
    reopeningBusy: reopeningBusy ?? this.reopeningBusy,
  );

  @override
  List<Object?> get props => [
    month,
    currentMonth,
    firstMonth,
    status,
    recap,
    failure,
    localLock,
    unsynced,
    unsyncedByAgent,
    text,
    contract,
    deductedOnly,
    closingBusy,
    reopeningBusy,
    failed,
    retained,
    openAgentId,
  ];
}

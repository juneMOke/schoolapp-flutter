import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_year.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/hr_local_presence.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_sheet.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/school_class_days.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_settings.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

import '../../../staff/staff_builders.dart';

const _year = HrSchoolYear(
  name: '2026-2027',
  from: '2026-09-01',
  to: '2027-07-02',
);

StaffContract _contract(String agent, int cents, {bool hourly = false}) =>
    StaffContract(
      id: 'c-$agent',
      staffMemberId: agent,
      kind: hourly ? StaffContractKind.vacataire : StaffContractKind.permanent,
      payMode: hourly ? StaffPayMode.hourly : null,
      effectiveFrom: '2025-09-01',
      amount: Money(cents, 'USD'),
      recordedAt: '2025-09-01T08:00:00Z',
      syncState: RecordSyncState.synced,
    );

/// Bokele (320 $) et Mwamba (300 $), permanentes ; Kalala, 6 $ de l'heure.
final _contracts = {
  'bokele': [_contract('bokele', 32000)],
  'mwamba': [_contract('mwamba', 30000)],
  'kalala': [_contract('kalala', 600, hourly: true)],
};

final List<StaffMember> _members = [
  for (final (id, name) in [
    ('mwamba', 'Mwamba'),
    ('bokele', 'Bokele'),
    ('kalala', 'Kalala'),
  ])
    member(
      id,
      lastName: name,
      category: id == 'kalala'
          ? StaffCategory.teacher
          : StaffCategory.administrative,
      contracts: [_contracts[id]!.single.asPeriod],
    ),
];

StaffAttendanceRecord _mark(
  String agent,
  String day,
  PresenceStatus status, {
  int late = 0,
  int? worked,
  bool justified = false,
}) => StaffAttendanceRecord(
  id: '$agent-$day',
  staffMemberId: agent,
  workDate: day,
  status: status,
  lateMinutes: late,
  workedMinutes: worked,
  justification: justified
      ? StaffAttendanceJustification(reason: StaffAbsenceReason.values.first)
      : null,
);

HrLocalPresence _presence(
  List<StaffAttendanceRecord> marks, {
  String today = '2026-09-04',
  Set<String> closed = const {},
  bool pay = true,
  bool deduction = true,
}) {
  final records = <String, Map<String, StaffAttendanceRecord>>{};
  for (final mark in marks) {
    (records[mark.staffMemberId] ??= {})[mark.workDate] = mark;
  }
  return HrLocalPresence(
    sheet: PresenceSheet(
      members: _members,
      records: records,
      days: SchoolClassDays(
        years: const [SchoolYearBounds(start: '2026-09-01', end: '2027-07-02')],
        closedDays: closed,
        today: today,
      ),
    ),
    snapshot: StaffAttendanceSnapshot(
      members: _members,
      records: records,
      locks: const {},
      settings: StaffAttendanceSettings.defaults,
      hasEverSynced: true,
    ),
    year: _year,
    payroll: pay
        ? PayrollSnapshot(
            members: _members,
            contractsByMember: _contracts,
            settings: PayrollSettings(
              monthlyHoursDivisor: 160,
              overtimeMultiplierPermille: 1300,
              allowanceEligibleKinds: const {},
              byCurrency: const {},
              absenceDeductionEnabled: deduction,
            ),
            profiles: const {},
            headers: const {},
            variables: const {},
            frozenLines: const {},
            summaries: const {},
            gestures: const [],
            advances: const [],
            disbursements: const [],
            schoolYears: const [],
            shareTraces: const {},
            hasEverSynced: true,
          )
        : null,
    canClose: true,
    canReopen: true,
    knownFrom: _year.from,
  );
}

T _right<T>(dynamic either) =>
    either.fold((Object l) => throw StateError('$l'), (Object r) => r) as T;

const _p = PresenceStatus.present;
const _a = PresenceStatus.absent;
const _l = PresenceStatus.late;

void main() {
  group('Récapitulatif', () {
    final presence = _presence([
      _mark('bokele', '2026-09-04', _a),
      _mark('mwamba', '2026-09-04', _a),
      _mark('kalala', '2026-09-01', _p, worked: 360),
    ]);

    test('la maquette : 14,55 et 13,64 dollars retenus, 28,19 en tout', () {
      final recap = _right<dynamic>(presence.recap('2026-09'));
      final deductions = {
        for (final row in recap.staff)
          row.agent.staffMemberId: row.pay.absenceDeductionInCents,
      };
      expect(deductions, {'bokele': 1455, 'mwamba': 1364, 'kalala': null});
      final total = recap.totals.amounts.single;
      expect(total.absenceDeductionInCents, 2819);
      expect(
        total.grossInCents - total.absenceDeductionInCents,
        total.grossAfterAbsenceInCents,
      );
      expect(recap.workingDays, 22);
      expect(recap.source, HrPresenceSource.tablet);
    });

    test('les jours à compléter et les absences à trancher', () {
      final recap = _right<dynamic>(presence.recap('2026-09'));
      expect(
        [for (final d in recap.unscoredDays) (d.date, d.staffCount)],
        [('2026-09-01', 2), ('2026-09-02', 2), ('2026-09-03', 2)],
      );
      expect(
        [
          for (final d in recap.unjustifiedDays)
            (d.staffMemberId, d.deductionInCents),
        ],
        [('bokele', 1455), ('mwamba', 1364)],
      );
    });

    test('une absence du samedi se retient, se voit, et ne pèse pas', () {
      final recap = _right<dynamic>(
        _presence([
          _mark('bokele', '2026-09-05', _a),
        ], today: '2026-09-07').recap('2026-09'),
      );
      expect(recap.totals.unjustifiedAbsences, 1);
      expect(recap.unjustifiedDays.single.date, '2026-09-05');
      expect(recap.unjustifiedDays.single.classDay, isFalse);
      expect(recap.totals.amounts.single.absenceDeductionInCents, 1455);
      expect(recap.totals.presenceRatePct, isNull);
    });

    test('sans droit sur la paie : ni montant ni devise', () {
      final recap = _right<dynamic>(
        _presence([
          _mark('bokele', '2026-09-04', _a),
        ], pay: false).recap('2026-09'),
      );
      expect(recap.totals.amounts, isNull);
      expect(recap.hasPay, isFalse);
      expect(recap.unjustifiedDays.single.deductionInCents, isNull);
    });

    test('clôture : la veille refusée, le dernier jour de classe acceptée', () {
      bool closable(String today) => _right<dynamic>(
        _presence(const [], today: today).recap('2026-09'),
      ).closable;
      expect(closable('2026-09-29'), isFalse);
      expect(closable('2026-09-30'), isTrue);
    });
  });

  group('Tableau de bord', () {
    final presence = _presence([
      _mark('bokele', '2026-09-01', _l, late: 37),
      _mark('bokele', '2026-09-02', _p),
      _mark('mwamba', '2026-09-01', _a, justified: true),
    ]);

    test('la tuile ne compte pas le vacataire à l’heure, la barre si', () {
      final board = _right<dynamic>(
        presence.dashboard(from: '2026-09-01', to: '2026-09-30'),
      );
      expect(board.to, '2026-09-04');
      expect(board.kpis.unscored, 5);
      final first = board.series.first;
      expect((first.onTime, first.late, first.absences), (0, 1, 1));
      expect((first.unscored, first.hourlyUnscored), (0, 1));
    });

    test('du moins au plus assidu, sans pointage en dernier', () {
      final board = _right<dynamic>(
        presence.dashboard(from: '2026-09-01', to: '2026-09-04'),
      );
      expect(
        [for (final row in board.staff) row.agent.staffMemberId],
        ['mwamba', 'bokele', 'kalala'],
      );
    });

    test('le calendrier : A à Z, 31 jours au plus', () {
      final board = _right<dynamic>(
        presence.dashboard(from: '2026-09-01', to: '2026-09-04'),
      );
      expect(board.calendar.staff.first.agent.staffMemberId, 'bokele');
      expect(board.calendar.staff.first.cells, [
        HrAttendanceCell.late,
        HrAttendanceCell.present,
        HrAttendanceCell.none,
        HrAttendanceCell.none,
      ]);
      dynamic calendar(String to) => _right<dynamic>(
        presence.dashboard(from: '2026-10-01', to: to),
      ).calendar;
      expect(calendar('2026-12-31'), isNotNull);
      dynamic october(String to) => _right<dynamic>(
        _presence(
          const [],
          today: '2026-11-20',
        ).dashboard(from: '2026-10-01', to: to),
      ).calendar;
      expect(october('2026-10-31'), isNotNull);
      expect(october('2026-11-01'), isNull);
    });

    test('un férié publié n’est ni un jour de classe ni un trou', () {
      final board = _right<dynamic>(
        _presence(
          const [],
          closed: {'2026-09-03'},
        ).dashboard(from: '2026-09-01', to: '2026-09-04'),
      );
      expect(board.classDays, 3);
      expect(board.kpis.unscored, 6);
    });

    test('avant l’année de la tablette : l’erreur réseau, jamais des 0', () {
      final presence = _presence(const []);
      expect(
        presence.recap('2026-06').fold((f) => f, (_) => null),
        isA<NetworkFailure>(),
      );
      // Une semaine à cheval sur la rentrée n'a rien à chercher ailleurs.
      expect(
        presence.dashboard(from: '2026-08-31', to: '2026-09-04').isRight(),
        isTrue,
      );
    });
  });

  group('Cartes hors période', () {
    test('à traiter, tendance, catégories, effet sur la paie', () {
      final overview = _right<dynamic>(
        _presence([
          for (final day in ['01', '02', '03'])
            _mark('bokele', '2026-09-$day', _l, late: 12),
          _mark('mwamba', '2026-09-02', _a),
          _mark('mwamba', '2026-09-03', _a),
        ]).overview(),
      );
      expect(overview.classDay, isTrue);
      expect(overview.todo.unjustifiedAbsences.single.count, 2);
      expect(overview.todo.repeated, isEmpty);
      expect(overview.todo.frequentLate.single.staffMemberId, 'bokele');
      expect(overview.todo.unscoredBefore, 1);
      expect(overview.todo.firstUnscoredDate, '2026-09-01');
      expect(overview.trend.single.weekStart, '2026-08-31');
      expect(overview.hasTrend, isFalse);
      expect(
        [for (final c in overview.categories) (c.category, c.staffCount)],
        [(StaffCategory.teacher, 1), (StaffCategory.administrative, 2)],
      );
      expect(overview.payEffect.totals.single.absenceDeductionInCents, 2727);
    });

    test('retenue coupée : aucun montant', () {
      final overview = _right<dynamic>(
        _presence([
          _mark('bokele', '2026-09-03', _a),
        ], deduction: false).overview(),
      );
      expect(overview.payEffect.hasDeduction, isFalse);
    });
  });

  group('Fiche', () {
    test('l’année : un mois sans pointage reste vide, le futur est futur', () {
      final profiles = _right<HrAttendanceProfiles>(
        _presence([
          _mark('bokele', '2026-09-01', _p),
        ]).profiles(const HrProfileScope.year()),
      );
      final bokele = profiles.staff.first;
      expect(bokele.months, hasLength(11));
      expect(bokele.months.first.presenceRatePct, 100);
      expect(bokele.months[1].state, HrAttendanceMonthState.future);
      expect(profiles.staff.last.months.first.presenceRatePct, isNull);
    });

    test('le mois d’un agent porte sa ligne de paie', () {
      final month = _right<dynamic>(
        _presence([
          _mark('bokele', '2026-09-04', _a),
        ]).agentMonth('BOKELE', '2026-09'),
      );
      expect(month.days, hasLength(22));
      expect(month.payEffect.unjustifiedAbsences, 1);
      expect(month.payEffect.pay.grossAfterAbsenceInCents, 32000 - 1455);
      expect(month.trend.single.month, '2026-09');
    });
  });
}

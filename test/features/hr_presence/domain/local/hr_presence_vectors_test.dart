import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_year.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/hr_local_presence.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_sheet.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/school_class_days.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_settings.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

import '../../../staff/staff_builders.dart';
import 'hr_presence_wire.dart';

typedef _Json = Map<String, dynamic>;

List<_Json> _list(Object? value) => (value! as List).cast<_Json>();

/// Les vecteurs partagés avec le serveur, copiés à l'octet : la tablette doit
/// répondre ce que répond chaque route.
void main() {
  final file = File('test/fixtures/hr/hr-presence-vectors.json');
  final root = jsonDecode(file.readAsStringSync()) as _Json;
  for (final scenario in _list(root['cases'])) {
    group(scenario['name'] as String, () {
      final presence = _presence(scenario);
      final expected = scenario['expected'] as _Json;

      for (final question in _list(expected['dashboard'])) {
        final from = question['from'] as String;
        final to = question['to'] as String;
        test('tableau de bord $from → $to', () {
          final answer = _right(presence.dashboard(from: from, to: to));
          expect(HrPresenceWire.dashboard(answer), question['body']);
        });
      }
      test('vue d\'ensemble', () {
        final answer = _right(presence.overview());
        expect(HrPresenceWire.overview(answer), expected['overview']);
      });
      for (final question in _list(expected['profiles'])) {
        final month = question['month'] as String?;
        test('profils ${month ?? 'de l\'année'}', () {
          final answer = _right(
            presence.profiles(
              month == null
                  ? const HrProfileScope.year()
                  : HrProfileScope.month(month),
            ),
          );
          expect(HrPresenceWire.profiles(answer), question['body']);
        });
      }
      for (final question in _list(expected['agentMonth'])) {
        final id = question['staffMemberId'] as String;
        final month = question['month'] as String;
        test('agent $id en $month', () {
          final answer = _right(presence.agentMonth(id, month));
          expect(HrPresenceWire.agentMonth(answer), question['body']);
        });
      }
      for (final question in _list(expected['recap'])) {
        final month = question['month'] as String;
        test('récapitulatif de $month', () {
          final answer = _right(presence.recap(month));
          expect(HrPresenceWire.recap(answer), question['body']);
        });
      }
    });
  }
}

T _right<T>(Either<Failure, T> value) =>
    value.fold((failure) => fail('$failure'), (answer) => answer);

HrLocalPresence _presence(_Json scenario) {
  final years = _list(scenario['years']);
  final current = years.where((year) => year['current'] as bool).firstOrNull;
  final members = [
    for (final agent in _list(scenario['agents'])) _member(agent),
  ];
  final records = <String, Map<String, StaffAttendanceRecord>>{};
  for (final json in _list(scenario['records'])) {
    final record = _record(json);
    (records[record.staffMemberId] ??= {})[record.workDate] = record;
  }
  return HrLocalPresence(
    sheet: PresenceSheet(
      members: members,
      records: records,
      days: SchoolClassDays(
        years: [
          for (final year in years)
            SchoolYearBounds(
              start: year['from'] as String,
              end: year['to'] as String,
            ),
        ],
        closedDays: {...(scenario['closed'] as List).cast<String>()},
        today: scenario['today'] as String,
      ),
    ),
    snapshot: StaffAttendanceSnapshot(
      members: members,
      records: records,
      locks: const {},
      settings: StaffAttendanceSettings.defaults,
      hasEverSynced: true,
    ),
    year: current == null
        ? null
        : HrSchoolYear(
            name: current['name'] as String,
            from: current['from'] as String,
            to: current['to'] as String,
          ),
    payroll: null,
    canClose: false,
    canReopen: false,
    knownFrom: years.first['from'] as String,
  );
}

StaffMember _member(_Json agent) => member(
  agent['id'] as String,
  lastName: agent['lastName'] as String,
  middleName: agent['middleName'] as String?,
  firstName: agent['firstName'] as String,
  category: StaffCategory.fromWire(agent['category'] as String?),
  contracts: [
    for (final (index, contract) in _list(agent['contracts']).indexed)
      period(
        StaffContractKind.fromWire(contract['kind'] as String?),
        id: '${agent['id']}-$index',
        payMode: StaffPayMode.fromWire(contract['payMode'] as String?),
        from: contract['effectiveFrom'] as String,
        endsOn: contract['endsOn'] as String?,
      ),
  ],
);

StaffAttendanceRecord _record(_Json json) {
  final reason = StaffAbsenceReason.fromWire(json['reason'] as String?);
  return StaffAttendanceRecord(
    id: '${json['staffMemberId']}-${json['date']}',
    staffMemberId: json['staffMemberId'] as String,
    workDate: json['date'] as String,
    status: StaffPresenceWire.fromStaffWire(json['status'] as String?)!,
    arrival: ClockTime.tryParse(json['arrival'] as String?),
    lateMinutes: json['lateMinutes'] as int,
    workedMinutes: json['workedMinutes'] as int?,
    justification: reason == null
        ? null
        : StaffAttendanceJustification(reason: reason),
  );
}

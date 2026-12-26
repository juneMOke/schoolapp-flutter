import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_local_dashboard.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_seniority_band.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_member_row.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_period.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_type.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

import '../hr_personnel_builders.dart' show document;

typedef _Json = Map<String, dynamic>;

/// Les vecteurs écrits par le serveur (`src/test/resources/hr/`), copiés à
/// l'octet : la tablette doit rendre exactement ce qu'il rend.
void main() {
  final vectors =
      jsonDecode(
            File(
              'test/fixtures/hr/staff-dashboard-vectors.json',
            ).readAsStringSync(),
          )
          as _Json;

  for (final raw in vectors['cases'] as List<dynamic>) {
    final json = raw as _Json;
    group(json['name'], () {
      final dashboard = HrLocalDashboard.of(
        _snapshotOf(json),
        today: json['asOf'] as String,
        yearStart: json['schoolYearStart'] as String?,
        documentsVisible: true,
      );

      test('les chiffres', () {
        final expected = json['stats'] as _Json;
        final stats = dashboard.stats();
        expect(stats.source, HrDashboardSource.tablet);
        expect(stats.headcount, expected['headcount']);
        expect(stats.sexes, _split(expected['sexes'] as _Json));
        final seniority = expected['seniority'] as _Json;
        expect(stats.averageSeniority, seniority['average']);
        expect(stats.seniorityBase, seniority['base']);
        final dean = expected['dean'] as _Json?;
        expect(stats.dean?.staffMemberId, dean?['id']);
        expect(stats.dean?.years, dean?['years']);
        expect(stats.categories, [
          for (final c in (expected['categories'] as List).cast<_Json>())
            HrCategoryCount(key: _category(c['category']), split: _split(c)),
        ]);
        expect(
          [for (final e in stats.seniorityBands.entries) (e.key.wire, e.value)],
          [
            for (final b in (expected['seniorityBands'] as List).cast<_Json>())
              (b['band'], b['count']),
          ],
        );
        expect(stats.seniorityUnknown, expected['seniorityUnknown']);
        final dossiers = expected['dossiers'] as _Json;
        expect(
          stats.dossiers,
          HrDossierTotals(
            complete: dossiers['complete'] as int,
            incomplete: dossiers['incomplete'] as int,
          ),
        );
        expect(stats.newThisYear, expected['newThisYear']);
      });

      test('chaque agent', () {
        final rows = {
          for (final row
              in dashboard
                  .members(HrRosterQuery.none, page: 0, size: 100)
                  .items)
            row.id: row,
        };
        for (final agent in (json['agents'] as List).cast<_Json>()) {
          final expected = agent['expected'] as _Json;
          final row = rows[agent['id']]!;
          final reason = agent['staffNumber'] as String;
          final dossier = expected['dossier'] as _Json;
          expect(
            row.seniorityYears,
            expected['seniorityYears'],
            reason: reason,
          );
          expect(
            HrSeniorityBand.of(row.seniorityYears)?.wire,
            expected['seniorityBand'],
            reason: reason,
          );
          expect(
            row.contractKind?.wire,
            expected['contractKind'],
            reason: reason,
          );
          expect(
            row.dossier,
            HrDossierCount(
              provided: dossier['provided'] as int,
              required: dossier['required'] as int,
            ),
            reason: reason,
          );
        }
      });

      for (final list in (json['lists'] as List).cast<_Json>()) {
        final asked = {...list}..remove('ids');
        test('la liste $asked', () {
          expect([
            for (final row
                in dashboard.members(_query(list), page: 0, size: 100).items)
              row.id,
          ], list['ids']);
        });
      }
    });
  }

  test('sans le droit de voir les pièces, les dossiers sont inconnus', () {
    final json = (vectors['cases'] as List).first as _Json;
    final dashboard = HrLocalDashboard.of(
      _snapshotOf(json),
      today: json['asOf'] as String,
      yearStart: null,
      documentsVisible: false,
    );
    expect(dashboard.knowsDossiers, isFalse);
    expect(dashboard.stats().dossiers, isNull);
    expect(
      dashboard
          .members(HrRosterQuery.none, page: 0, size: 100)
          .items
          .every((row) => row.dossier == null),
      isTrue,
    );
  });

  test('une page : la bonne tranche, le total entier', () {
    final json = (vectors['cases'] as List).first as _Json;
    final page = HrLocalDashboard.of(
      _snapshotOf(json),
      today: json['asOf'] as String,
      yearStart: null,
      documentsVisible: true,
    ).members(HrRosterQuery.none, page: 1, size: 12);
    final total = (json['agents'] as List).length;
    expect(total, inInclusiveRange(13, 24), reason: 'deux pages de 12');
    expect(page.totalElements, total);
    expect(page.totalPages, 2);
    expect(page.items, hasLength(total - 12));
  });
}

HrSexSplit _split(_Json json) => HrSexSplit(
  women: json['women'] as int,
  men: json['men'] as int,
  unknown: json['unknown'] as int,
);

HrCategoryKey _category(Object? wire) =>
    HrCategoryKey.of(StaffCategory.fromWire(wire as String?));

HrRosterQuery _query(_Json list) => HrRosterQuery(
  text: list['q'] as String? ?? '',
  category: list['category'] == null ? null : _category(list['category']),
  seniority: HrSeniorityBand.fromWire(list['seniority'] as String?),
  incompleteOnly: list['dossier'] == 'INCOMPLETE',
  sort: switch (list['sort']) {
    'NAME' => HrRosterSort.name,
    'NAME_DESC' => HrRosterSort.nameDescending,
    'OLDEST' => HrRosterSort.oldest,
    'NEWEST' => HrRosterSort.newest,
    final other => throw StateError('ordre inconnu : $other'),
  },
);

/// La règle d'exigence du serveur (`StaffDocumentRequirements`).
StaffDocumentType _type(
  StaffDocumentCode code, [
  Set<StaffContractKind>? kinds,
]) => StaffDocumentType(
  code: code,
  rawCode: code.wire,
  label: code.wire,
  alwaysRequired: kinds == null,
  requiredFor: kinds ?? const {},
);

final _types = [
  _type(StaffDocumentCode.identity),
  _type(StaffDocumentCode.diploma),
  _type(StaffDocumentCode.appointmentLetter, {
    StaffContractKind.permanent,
    StaffContractKind.conventionne,
  }),
  _type(StaffDocumentCode.decree, {StaffContractKind.conventionne}),
  _type(StaffDocumentCode.employmentContract, {StaffContractKind.permanent}),
  _type(StaffDocumentCode.serviceContract, {StaffContractKind.vacataire}),
];

StaffFileSnapshot _snapshotOf(_Json json) {
  final agents = (json['agents'] as List).cast<_Json>();
  return StaffFileSnapshot(
    hasEverSynced: true,
    documentTypes: _types,
    documentsByMember: {
      for (final a in agents)
        a['id'] as String: [
          for (final code in (a['filed'] as List).cast<String>())
            document(a['id'] as String, code),
        ],
    },
    members: [
      for (final a in agents)
        StaffMember(
          id: a['id'] as String,
          staffNumber: a['staffNumber'] as String,
          lastName: a['lastName'] as String,
          middleName: a['middleName'] as String?,
          firstName: a['firstName'] as String? ?? '',
          sex: StaffSex.fromWire(a['sex'] as String?),
          category: StaffCategory.fromWire(a['category'] as String?),
          jobTitle: a['jobTitle'] as String?,
          entryDate: a['entryDate'] as String?,
          branches: (a['branches'] as List).cast<String>(),
          contracts: [
            for (final (i, c) in (a['contracts'] as List).cast<_Json>().indexed)
              StaffContractPeriod(
                contractId: '${a['id']}-$i',
                kind: StaffContractKind.fromWire(c['kind'] as String?),
                effectiveFrom: c['effectiveFrom'] as String,
                endsOn: c['endsOn'] as String?,
              ),
          ],
          syncState: RecordSyncState.synced,
        ),
    ],
  );
}

/// Des réponses du serveur aux ordres de grandeur d'une école de quatorze
/// agents (contrat Paie v2, §12). Tous les noms sont inventés.
library;

import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_header.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line_parts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

import 'payroll_builders.dart';

const _staff = [
  ('BOKELE ENGAMBE Josiane', 'Secrétaire', 32000, 2270),
  ('KALALA MUTOMBO Didier', 'Enseignant de cours', 3600, 3600),
  ('KANKU TSHIALA Olivier', 'Sentinelle', 14000, 4270),
  ('KASONGO BANZA Patrick', 'Directeur de discipline', 40000, 4340),
  ('KIALA MVUEMBA Hervé', 'Enseignant de cours', 4800, 2270),
  ('LOKWA BOSENGE Fiston', 'Enseignant de cours', 3000, 3000),
  ('MAYALA NZUZI Ruth', 'Enseignant titulaire', 35000, 10200),
  ('MBALA NKOSI Aimée', 'Agent d’entretien', 11000, 200),
  ('MBUYI KALOMBO Jean-Pierre', 'Préfet des études', 25000, 200),
  ('MPUTU LELO Gisèle', 'Enseignant de cours', 15000, 2270),
  ('MWAMBA ILUNGA Clarisse', 'Maître de maternelle', 30000, 2270),
  ('NGOYI KABEYA Marthe', 'Économe', 32000, 200),
  ('NSIMBA LUZOLO Béatrice', 'Censeur', 38000, 4340),
  ('TSHIBANGU ILUNGA Alain', 'Enseignant de cours', 12000, 200),
];

String staffId(int index) =>
    '8f0e2c1a-0000-4000-8000-${'${index + 1}'.padLeft(12, '0')}';

Map<String, dynamic> _month(
  String month, {
  int paid = 0,
  int deferred = 0,
  int unpaid = 0,
  int notYet = 0,
}) => {
  'month': month,
  'status': notYet > 0 ? 'DRAFT' : 'VALIDATED',
  'tracked': true,
  'currencies': [
    {
      'currency': 'USD',
      'paidInCents': paid,
      'deferredInCents': deferred,
      'unpaidInCents': unpaid,
      'notYetInCents': notYet,
    },
  ],
};

Map<String, dynamic> _advance(
  int agent, {
  required int amount,
  required int months,
  required String reason,
  required String grantedOn,
  int? left,
  int taken = 0,
  String phase = 'IN_PROGRESS',
  List<(String, int, String)> schedule = const [],
}) => {
  'advanceId': 'a1000000-0000-4000-8000-${'$agent'.padLeft(12, '0')}',
  'staffMemberId': staffId(agent),
  'fullName': _staff[agent].$1,
  'nature': months > 1 ? 'LOAN' : 'ADVANCE',
  'installments': months,
  'reason': reason,
  'reasonDetail': null,
  'grantedOn': grantedOn,
  'amountInCents': amount,
  'currency': 'USD',
  'remainingInCents': left ?? amount,
  'takenThisMonthInCents': taken,
  'phase': phase,
  'schedule': [
    for (final (month, cents, state) in schedule)
      {'month': month, 'amountInCents': cents, 'state': state},
  ],
};

/// Le mois, en brouillon (septembre) ou validé et versé à moitié (août).
Map<String, dynamic> payrollDashboardSample({
  bool validated = false,
  bool attendanceClosed = false,
}) {
  final rows = [
    for (final (index, (name, job, gross, withheld)) in _staff.indexed)
      () {
        final net = gross - withheld;
        final paid = validated ? (net * 0.6).round() : 0;
        return {
          'staffMemberId': staffId(index),
          'fullName': name,
          'jobTitle': job,
          'plannedInCents': gross,
          'deductionsInCents': withheld,
          'netInCents': net,
          'arrearsInCents': index == 12 ? 29730 : 0,
          'receivedInCents': paid,
          'remainingInCents': net - paid + (index == 12 ? 29730 : 0),
          'status': validated ? 'PARTIAL' : 'TO_DISBURSE',
        };
      }(),
  ];
  int sum(String key) => rows.fold(0, (s, row) => s + (row[key]! as int));
  final gross = sum('plannedInCents');
  final withheld = sum('deductionsInCents');
  final net = sum('netInCents');
  final paid = sum('receivedInCents');
  const legal = 2800;
  const advances = 13330;
  return {
    'month': validated ? '2026-08' : '2026-09',
    'status': validated ? 'VALIDATED' : 'DRAFT',
    'validatedAt': validated ? '2026-08-26T09:12:00Z' : null,
    'provisional': !validated,
    'situationAt': '2026-09-28T09:00:00Z',
    'tracked': true,
    'currencies': [
      {
        'currency': 'USD',
        'forecast': {
          'grossInCents': gross,
          'absenceInCents': 0,
          'advancesInCents': advances,
          'legalInCents': legal,
          'childcareInCents': withheld - legal - advances,
          'customDeductionsInCents': 0,
          'netInCents': net,
          'employerChargesInCents': (gross * 0.152).round(),
        },
        'priorityArrearsInCents': 0,
        'progress': {
          'paidInCents': paid,
          'deferredInCents': 0,
          'unpaidInCents': validated ? net - paid : 0,
          'notYetInCents': validated ? 0 : net,
          'settledCount': 0,
          'partialCount': validated ? 12 : 0,
          'unpaidCount': 0,
        },
        'rows': rows,
        'totals': {
          'plannedInCents': gross,
          'deductionsInCents': withheld,
          'netInCents': net,
          'arrearsInCents': sum('arrearsInCents'),
          'receivedInCents': paid,
          'remainingInCents': sum('remainingInCents'),
        },
      },
    ],
    'months': [
      _month('2026-05', paid: 281200),
      _month('2026-06', paid: 280400),
      _month('2026-07', paid: 252000, unpaid: 29730),
      _month('2026-08', paid: 160729, unpaid: 100000, deferred: 24991),
      if (!validated) _month('2026-09', notYet: net),
    ],
    'advances': [
      _advance(
        4,
        amount: 18000,
        months: 3,
        reason: 'RENT',
        grantedOn: '2026-09-18',
        phase: 'UPCOMING',
        schedule: const [
          ('2026-10', 6000, 'UPCOMING'),
          ('2026-11', 6000, 'UPCOMING'),
          ('2026-12', 6000, 'UPCOMING'),
        ],
      ),
      _advance(
        6,
        amount: 10000,
        months: 1,
        reason: 'SCHOOLING',
        grantedOn: '2026-09-05',
        taken: 10000,
      ),
      _advance(
        1,
        amount: 6000,
        months: 3,
        reason: 'MEDICAL',
        grantedOn: '2026-08-12',
        left: 4000,
        taken: 1330,
        schedule: const [
          ('2026-08', 2000, 'NOT_TAKEN'),
          ('2026-09', 1330, 'CURRENT'),
          ('2026-10', 2000, 'UPCOMING'),
        ],
      ),
      _advance(
        2,
        amount: 4000,
        months: 2,
        reason: 'RENT',
        grantedOn: '2026-06-09',
        left: 0,
        phase: 'SETTLED',
      ),
    ],
    'arrears': [
      for (final (index, cents) in const [
        (0, 22595),
        (11, 19120),
        (3, 14264),
        (6, 13920),
        (10, 11092),
        (8, 10640),
        (9, 5092),
        (2, 4692),
        (7, 4320),
        (13, 4720),
      ])
        {
          'staffMemberId': staffId(index),
          'fullName': _staff[index].$1,
          'dues': [
            {
              'month': '2026-08',
              'currency': 'USD',
              'dueInCents': cents,
              'prioritized': false,
            },
          ],
          'manualDues': const <Object>[],
        },
      {
        'staffMemberId': staffId(12),
        'fullName': _staff[12].$1,
        'dues': [
          {
            'month': '2026-07',
            'currency': 'USD',
            'dueInCents': 29730,
            'prioritized': true,
          },
          {
            'month': '2026-08',
            'currency': 'USD',
            'dueInCents': 15892,
            'prioritized': false,
          },
        ],
        'manualDues': [
          {
            'arrearId': 'b1000000-0000-4000-8000-000000000001',
            'nature': 'OPENING_BALANCE',
            'originMonth': '2026-03',
            'currency': 'USD',
            'dueInCents': 5000,
          },
        ],
      },
    ],
    'circuit': {
      'attendanceClosedAt': validated || attendanceClosed
          ? '2026-08-25T16:00:00Z'
          : null,
      'submittedAt': validated ? '2026-08-25T17:00:00Z' : null,
      'validatedAt': validated ? '2026-08-26T09:12:00Z' : null,
      'settledAt': null,
    },
    'payments': const <Object>[],
    'overDeducted': [
      if (!validated)
        {
          'staffMemberId': staffId(5),
          'fullName': _staff[5].$1,
          'currency': 'USD',
          'excessInCents': 1340,
        },
    ],
  };
}

/// Ce que la tablette sait des mêmes agents : contrats, numéro, lignes des
/// mois validés.
PayrollSnapshot payrollDashboardSnapshot() {
  PayrollLine line(int index, String month) {
    final gross = _staff[index].$3;
    final legal = month == '2026-08' ? 200 : 0;
    return PayrollLine(
      month: month,
      staffMemberId: staffId(index),
      currency: 'USD',
      contractKind: StaffContractKind.permanent,
      baseInCents: gross,
      grossInCents: gross,
      netInCents: gross - _staff[index].$4,
      deductions: PayrollLineDeductions(
        iprInCents: legal,
        childcareInCents: _staff[index].$4 - legal,
      ),
      frozen: true,
    );
  }

  return PayrollSnapshot(
    members: [
      for (final (index, (name, job, _, _)) in _staff.indexed)
        StaffMember(
          syncState: RecordSyncState.synced,
          id: staffId(index),
          lastName: name.split(' ')[0],
          middleName: name.split(' ')[1],
          firstName: name.split(' ')[2],
          jobTitle: job,
          category: StaffCategory.teacher,
          phoneNumber: '+243812345678',
        ),
    ],
    contractsByMember: {
      for (final (index, (_, _, gross, _)) in _staff.indexed)
        staffId(index): [contract(staffId(index), amount: gross)],
    },
    settings: PayrollSettings.defaults,
    profiles: const {},
    headers: {
      for (final month in const ['2026-05', '2026-06', '2026-07', '2026-08'])
        month: PayrollHeader(
          id: 'p-$month',
          month: month,
          status: PayrollStatus.validated,
          validationGestureId: 'g-$month',
        ),
    },
    variables: const {},
    frozenLines: {
      for (final month in const ['2026-05', '2026-06', '2026-07', '2026-08'])
        month: [
          for (var index = 0; index < _staff.length; index++)
            line(index, month),
        ],
    },
    summaries: const {},
    gestures: const [],
    advances: const [],
    disbursements: [
      for (final month in const ['2026-05', '2026-06', '2026-07', '2026-08'])
        for (final (index, (_, _, gross, withheld)) in _staff.indexed)
          if (gross > withheld)
            PayrollDisbursement(
              id: 'd-$month-$index',
              month: month,
              staffMemberId: staffId(index),
              validationGestureId: 'g-$month',
              amount: Money(
                month == '2026-08'
                    ? ((gross - withheld) * 0.6).round()
                    : gross - withheld,
                'USD',
              ),
              mode: PayoutMode.cash,
              paidAt: '$month-28T09:00:00.000Z',
              signedRegister: true,
            ),
    ],
    schoolYears: const [],
    shareTraces: const {},
    hasEverSynced: true,
  );
}

import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_header.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line_parts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/staff_pay_profile.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

import '../../payroll/payroll_builders.dart';

final salariesToday = DateTime(2026, 9, 5);

StaffMember _member(String id, String last, String first, String job) =>
    StaffMember(
      id: id,
      lastName: last,
      firstName: first,
      category: StaffCategory.values.first,
      jobTitle: job,
      syncState: RecordSyncState.synced,
    );

PayrollLine line(
  String member,
  String month,
  int net, {
  int? toPay,
  int advance = 0,
  int absence = 0,
  String currency = 'USD',
  int version = 3,
}) => PayrollLine(
  month: month,
  staffMemberId: member,
  currency: currency,
  baseInCents: net + advance + absence,
  grossInCents: net + advance + absence,
  netInCents: net,
  formulaVersion: version,
  frozen: true,
  deductions: PayrollLineDeductions(absenceInCents: absence),
  payout: toPay == null
      ? null
      : PayrollLinePayout(toPayInCents: toPay, deferredInCents: net - toPay),
  advances: [
    if (advance > 0)
      PayrollLineAdvance(
        advanceId: 'a-1',
        rank: 1,
        installments: 3,
        dueInCents: advance,
        takenInCents: advance,
        carriedInCents: 0,
      ),
  ],
);

PayrollDisbursement paid(
  String member,
  String month,
  int cents, {
  String? id,
  PayoutMode mode = PayoutMode.cash,
  String at = '2026-08-28T10:00:00Z',
  String currency = 'USD',
  String? batchId,
  RecordSyncState sync = RecordSyncState.synced,
}) => PayrollDisbursement(
  id: id ?? 'd-$member-$month-$cents',
  month: month,
  staffMemberId: member,
  validationGestureId: 'g-$month',
  amount: Money(cents, currency),
  mode: mode,
  operator: mode == PayoutMode.mobileMoney
      ? MobileMoneyOperator.orangeMoney
      : null,
  payoutPhone: mode == PayoutMode.mobileMoney ? '+243890000001' : null,
  bankName: mode == PayoutMode.bank ? 'TMB' : null,
  reference: mode == PayoutMode.cash ? null : 'TX431028',
  signedRegister: mode == PayoutMode.cash,
  batchId: batchId,
  paidAt: at,
  syncState: sync,
);

PayrollHeader validated(String month) => PayrollHeader(
  id: 'p-$month',
  month: month,
  status: PayrollStatus.validated,
  validatedAt: '$month-26T09:12:00Z',
  validatedBy: 'Direction Test',
  validationGestureId: 'g-$month',
);

/// Août entamé, juillet presque fini, juin soldé, septembre en préparation.
PayrollSnapshot salariesDemo({
  List<PayrollDisbursement> more = const [],
  List<SalaryAdvance>? advances,
  Map<String, List<PayrollLine>>? lines,
}) {
  final frozen =
      lines ??
      {
        '2026-08': [
          line('m-1', '2026-08', 29730, toPay: 17838),
          line('m-2', '2026-08', 47800, toPay: 28680),
          line('m-3', '2026-08', 39730),
          line('m-4', '2026-08', 35660),
          line('m-5', '2026-08', 60000000, currency: 'CDF'),
        ],
        '2026-07': [
          line('m-1', '2026-07', 30230),
          line('m-2', '2026-07', 29730, advance: 5000, absence: 1200),
        ],
        '2026-06': [line('m-1', '2026-06', 29730)],
      };
  return PayrollSnapshot(
    members: [
      _member('m-1', 'Bokele', 'Josiane', 'Secrétaire'),
      _member('m-2', 'Ngoyi', 'Marthe', 'Enseignante'),
      _member('m-3', 'Nsimba', 'Béatrice', 'Comptable'),
      _member('m-4', 'Kasongo', 'Patrick', 'Surveillant'),
      _member('m-5', 'Mayala', 'Ruth', 'Enseignante'),
    ],
    contractsByMember: {
      for (final id in ['m-1', 'm-2', 'm-3', 'm-4'])
        id: [contract(id, amount: 30000)],
    },
    settings: PayrollSettings.defaults,
    profiles: {
      'm-1': const StaffPayProfile(
        staffMemberId: 'm-1',
        preferredMode: PayoutMode.mobileMoney,
        operator: MobileMoneyOperator.orangeMoney,
        payoutPhone: '+243890000001',
      ),
      'm-3': const StaffPayProfile(
        staffMemberId: 'm-3',
        preferredMode: PayoutMode.bank,
        bankName: 'TMB',
      ),
      'm-4': const StaffPayProfile(
        staffMemberId: 'm-4',
        preferredMode: PayoutMode.mobileMoney,
      ),
    },
    headers: {for (final month in frozen.keys) month: validated(month)},
    variables: const {},
    frozenLines: frozen,
    summaries: const {},
    gestures: const [],
    advances:
        advances ??
        [
          advance(
            'm-2',
            amount: 15000,
            installments: 3,
            firstMonth: '2026-07',
            grantedOn: '2026-07-03',
          ),
          advance(
            'm-4',
            id: 'a-2',
            amount: 3000,
            firstMonth: '2026-09',
            grantedOn: '2026-09-05',
          ),
        ],
    disbursements: [
      paid('m-1', '2026-06', 29730, at: '2026-06-28T10:00:00Z'),
      paid(
        'm-1',
        '2026-07',
        30230,
        mode: PayoutMode.mobileMoney,
        at: '2026-07-28T10:00:00Z',
      ),
      paid('m-1', '2026-08', 7135, mode: PayoutMode.mobileMoney),
      paid('m-2', '2026-08', 10000, at: '2026-09-05T08:00:00Z'),
      ...more,
    ],
    schoolYears: const [],
    shareTraces: const {},
    arrearsPriorities: const {'2026-07|m-2'},
    hasEverSynced: true,
  );
}

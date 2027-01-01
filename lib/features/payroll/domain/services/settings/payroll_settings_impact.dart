import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/attendance_summary.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_advance_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_variables.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_engine.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_math.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_working_days.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

/// Le net d'une devise avant et après un changement de barème.
typedef PayrollNetShift = ({String currency, int before, int after});

/// Ce qu'un barème changerait à une paie pas encore validée, calculé par le
/// moteur même de la paie. Une paie validée n'est jamais recalculée.
class PayrollSettingsImpact {
  /// `YYYY-MM` ; `null` : le mois en cours est déjà validé.
  final String? month;
  final int agents;
  final List<PayrollNetShift> nets;

  /// Les paies que le barème recalculera.
  final int openPayrolls;

  const PayrollSettingsImpact({
    required this.month,
    required this.agents,
    required this.nets,
    required this.openPayrolls,
  });

  static PayrollSettingsImpact of(
    PayrollSnapshot snapshot,
    PayrollSettings next, {
    required String currentMonth,
  }) {
    bool open(String month) =>
        snapshot.headers[month]?.status != PayrollStatus.validated;
    final months = {
      for (final month in snapshot.headers.keys)
        if (open(month)) month,
      if (open(currentMonth)) currentMonth,
    }.toList()..sort();
    if (months.isEmpty) {
      return const PayrollSettingsImpact(
        month: null,
        agents: 0,
        nets: [],
        openPayrolls: 0,
      );
    }
    final month = months.contains(currentMonth) ? currentMonth : months.last;
    final before = _nets(snapshot, month, snapshot.settings);
    final after = _nets(snapshot, month, next);
    return PayrollSettingsImpact(
      month: month,
      agents: before.agents,
      nets: [
        for (final currency in before.nets.keys.toList()..sort())
          (
            currency: currency,
            before: before.nets[currency]!,
            after: after.nets[currency] ?? 0,
          ),
      ],
      openPayrolls: months.length,
    );
  }

  static ({int agents, Map<String, int> nets}) _nets(
    PayrollSnapshot snapshot,
    String month,
    PayrollSettings settings,
  ) {
    final input = PayrollLedger.inputOf(snapshot, month);
    final lines = PayrollEngine.compute(
      PayrollEngineInput(
        month: month,
        settings: settings,
        contractsByMember: input.contractsByMember,
        variables: input.variables,
        profiles: input.profiles,
        deductionTypes: input.deductionTypes,
        deductions: input.deductions,
        attendance: input.attendance,
        advances: input.advances,
      ),
    ).lines;
    final nets = <String, int>{};
    for (final line in lines) {
      nets[line.currency] = (nets[line.currency] ?? 0) + line.netInCents;
    }
    return (agents: lines.length, nets: nets);
  }
}

/// La simulation : un agent permanent au forfait, dont on choisit le brut et
/// ce qui le touche. Le moteur de la paie fait le calcul, donc ses bornes.
class PayrollSettingsSimulation {
  final PayrollLine line;
  final int employerCostInCents;

  const PayrollSettingsSimulation._(this.line, this.employerCostInCents);

  static const String _agent = 'simulation';

  static PayrollSettingsSimulation run(
    PayrollSettings settings, {
    required String month,
    required String currency,
    required int grossInCents,
    int? workedDays,
    int childcareInCents = 0,
    int advanceInCents = 0,
  }) {
    final days = PayrollWorkingDays.of(month);
    final absences = (days - (workedDays ?? days)).clamp(0, days);
    final line = PayrollEngine.compute(
      PayrollEngineInput(
        month: month,
        settings: settings,
        contractsByMember: {
          _agent: [
            StaffContract(
              id: _agent,
              staffMemberId: _agent,
              kind: StaffContractKind.permanent,
              effectiveFrom: '$month-01',
              amount: Money(grossInCents, currency),
              recordedAt: '$month-01T00:00:00.000Z',
              syncState: RecordSyncState.synced,
            ),
          ],
        },
        variables: {
          _agent: PayrollVariables(
            staffMemberId: _agent,
            childcareInCents: childcareInCents,
          ),
        },
        attendance: AttendanceSummary(
          month: month,
          agents: {
            _agent: AttendanceAgentSummary(unjustifiedAbsences: absences),
          },
        ),
        advances: {
          if (advanceInCents > 0)
            _agent: [
              PayrollAdvanceState(
                advanceId: _agent,
                amountInCents: advanceInCents,
                currency: currency,
                installments: 1,
                firstMonth: month,
                maturedMonths: 0,
                alreadyTaken: 0,
              ),
            ],
        },
      ),
    ).lines.single;
    return PayrollSettingsSimulation._(
      line,
      line.grossInCents +
          PayrollMath.roundDiv(
            line.grossInCents * settings.employerChargesPermille,
            1000,
          ),
    );
  }

  /// Ce que coûte une journée non prestée d'un [month] : brut ÷ jours ouvrés.
  static int dayValue(int grossInCents, String month) =>
      PayrollMath.roundDiv(grossInCents, PayrollWorkingDays.of(month));

  int get deductionsInCents => line.grossInCents - line.netInCents;

  int get legalInCents =>
      line.deductions.iprInCents + line.deductions.cnssInCents;
}

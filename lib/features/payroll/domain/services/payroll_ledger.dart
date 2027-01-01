import 'package:school_app_flutter/features/payroll/domain/entities/attendance_summary.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_deduction.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_gesture.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_payout_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_variables.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_advance_schedule.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_attendance_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_deduction_issues.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_engine.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_fingerprinter.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_phase_resolver.dart';

/// Compose le livre d'un mois à partir de ce que la tablette sait : les lignes
/// figées d'une paie validée, sinon le calcul du moteur.
abstract final class PayrollLedger {
  /// [book] : les paiements du circuit ; un paiement soumis ou approuvé
  /// retient la réouverture du mois (contrat Paie v2, §1.4).
  static PayrollMonthView monthView(
    PayrollSnapshot snapshot,
    String month, {
    PayrollPaymentBook book = PayrollPaymentBook.empty,
  }) {
    final header = snapshot.headers[month];
    final server = header?.status ?? PayrollStatus.draft;
    final gestures = gesturesOf(snapshot, month);
    final frozen = snapshot.frozenLines[month];
    final computation = server == PayrollStatus.validated && frozen != null
        ? null
        : PayrollEngine.compute(inputOf(snapshot, month));
    final lines = frozen ?? computation?.lines ?? const <PayrollLine>[];
    final disbursements = liveDisbursements(snapshot, month);
    final payable = lines.where((line) => line.netInCents > 0);
    int paid(PayrollLine line) =>
        (disbursements[line.staffMemberId] ?? const []).fold(
          0,
          (sum, d) => sum + d.amount.amountInCents,
        );
    final allPaid =
        payable.isNotEmpty &&
        payable.every((line) => paid(line) >= line.netInCents);
    final phase = PayrollPhaseResolver.resolve(
      server: server,
      monthGestures: gestures,
      allPaid: allPaid,
    );
    // Formule 3 : la paie de M lit le Pointage de M, et se valide une fois
    // M clos.
    final attendance = PayrollAttendanceRule.stateOf(
      month: month,
      hasSummary: snapshot.summaries.containsKey(month),
      years: snapshot.schoolYears,
    );
    // Une paie figée ne se calcule plus : seuls les refus restent à lire.
    final issues = PayrollDeductionIssues.of(
      entries: snapshot.deductions[month] ?? const {},
      types: snapshot.deductionTypes,
      lines: frozen == null ? lines : const [],
    );
    final deductionBlocker = frozen == null ? issues.blocker : null;
    return PayrollMonthView(
      month: month,
      header: header,
      payoutPolicy: snapshot.payoutPolicies[month],
      absenceDeductionEnabled: snapshot.settings.absenceDeductionEnabled,
      phase: phase,
      lines: lines,
      totals: PayrollFingerprinter.totalsOf(
        PayrollFingerprinter.digestLines(lines),
      ),
      disbursements: disbursements,
      withoutContract: computation?.withoutContract ?? const [],
      // Tant que M n'est pas clos, ses heures ne sont pas encore comptées :
      // « 0 h » n'alerterait sur rien.
      zeroHourMembers: [
        if (attendance != PayrollAttendanceState.open)
          for (final line in lines)
            if (line.isHourly && (line.baseMinutes ?? 0) == 0)
              line.staffMemberId,
      ],
      attendance: attendance,
      awaitingFrozenLines: server == PayrollStatus.validated && frozen == null,
      lastRefusal: _lastRefusal(gestures),
      submitBlocker: _submitBlocker(snapshot, month) ?? deductionBlocker,
      validateBlocker: attendance == PayrollAttendanceState.open
          ? PayrollBlocker.attendanceOpen
          : deductionBlocker,
      deductionIssues: issues,
      reopenBlocker: _hasAnyDisbursement(snapshot, month)
          ? PayrollBlocker.hasDisbursements
          : PayrollPaymentLedger(snapshot, book).activeOn(month).isNotEmpty
          ? PayrollBlocker.hasActivePayment
          : null,
    );
  }

  /// L'historique : les mois tenus, le mois en cours et les mois [opened]
  /// à l'écran (un mois sans paie au serveur s'affiche aussi), du plus
  /// récent au plus ancien — composé une fois par lecture, pas à chaque
  /// rendu.
  static List<PayrollMonthView> history(
    PayrollSnapshot snapshot,
    String currentMonth, {
    Iterable<String> opened = const [],
    PayrollPaymentBook book = PayrollPaymentBook.empty,
  }) {
    final months = {...snapshot.headers.keys, currentMonth, ...opened}.toList()
      ..sort((a, b) => b.compareTo(a));
    return [for (final month in months) monthView(snapshot, month, book: book)];
  }

  /// Ce que le moteur lit pour [month].
  /// Une saisie refusée compte pour ce que le serveur tient, pas pour le
  /// montant refusé : la tablette signe le livre que le serveur retrouvera.
  static Map<String, List<PayrollDeductionEntry>> _countedDeductions(
    PayrollSnapshot snapshot,
    String month,
  ) => {
    for (final entry in (snapshot.deductions[month] ?? const {}).entries)
      entry.key: [for (final deduction in entry.value) ?deduction.counted],
  };

  ///
  /// [attendance] remplace le résumé du mois clos : le récapitulatif des
  /// présences y passe le pointage en direct d'un mois encore ouvert.
  static PayrollEngineInput inputOf(
    PayrollSnapshot snapshot,
    String month, {
    AttendanceSummary? attendance,
  }) => PayrollEngineInput(
    month: month,
    settings: snapshot.settings,
    contractsByMember: {
      for (final member in snapshot.members)
        member.id: snapshot.contractsByMember[member.id] ?? const [],
    },
    variables: snapshot.variables[month] ?? const {},
    profiles: snapshot.profiles,
    deductionTypes: snapshot.deductionTypes,
    deductions: _countedDeductions(snapshot, month),
    attendance: attendance ?? snapshot.summaries[month],
    payoutRatePercent:
        snapshot.payoutPolicies[month]?.ratePercent ?? PayrollPayoutPolicy.full,
    payoutReason: snapshot.payoutPolicies[month]?.reason,
    advances: PayrollAdvanceSchedule.statesOf(
      snapshot.advances,
      month,
      priorLinesOf(snapshot, month),
    ),
  );

  /// La ligne qu'aurait [variables] — l'aperçu en direct des éléments
  /// variables, par le même moteur. [entries] remplace les saisies de
  /// rubriques de l'agent ; `null` : celles de la tablette.
  static PayrollLine? previewLine(
    PayrollSnapshot snapshot,
    String month,
    PayrollVariables variables, {
    List<PayrollDeductionEntry>? entries,
  }) {
    final input = inputOf(snapshot, month);
    final lines = PayrollEngine.compute(
      PayrollEngineInput(
        month: month,
        settings: input.settings,
        contractsByMember: {
          variables.staffMemberId:
              input.contractsByMember[variables.staffMemberId] ?? const [],
        },
        variables: {variables.staffMemberId: variables},
        profiles: input.profiles,
        deductionTypes: input.deductionTypes,
        deductions: {
          variables.staffMemberId:
              entries ?? input.deductions[variables.staffMemberId] ?? const [],
        },
        attendance: input.attendance,
        advances: input.advances,
        payoutRatePercent: input.payoutRatePercent,
        payoutReason: input.payoutReason,
      ),
    ).lines;
    return lines.isEmpty ? null : lines.single;
  }

  /// Les lignes figées des paies validées antérieures à [month].
  static List<PayrollLine> priorLinesOf(
    PayrollSnapshot snapshot,
    String month,
  ) => [
    for (final entry in snapshot.frozenLines.entries)
      if (entry.key.compareTo(month) < 0 &&
          snapshot.headers[entry.key]?.status == PayrollStatus.validated)
        ...entry.value,
  ];

  static List<PayrollGesture> gesturesOf(
    PayrollSnapshot snapshot,
    String month,
  ) => [
    for (final gesture in snapshot.gestures)
      if (gesture.month == month) gesture,
  ];

  /// Les versements vivants — ou encore en file — de chaque agent pour
  /// [month], dans l'ordre de leur instant (B3 : un salaire se règle en
  /// plusieurs fois). Un versement refusé n'en est pas un : il va « à
  /// régulariser ».
  static Map<String, List<PayrollDisbursement>> liveDisbursements(
    PayrollSnapshot snapshot,
    String month,
  ) {
    final result = <String, List<PayrollDisbursement>>{};
    for (final disbursement in snapshot.disbursements) {
      if (disbursement.month == month && disbursement.isLive) {
        (result[disbursement.staffMemberId] ??= []).add(disbursement);
      }
    }
    for (final list in result.values) {
      list.sort((a, b) {
        final byTime = a.paidAt.compareTo(b.paidAt);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
    }
    return result;
  }

  /// Les versements refusés, tous mois confondus : l'argent est parti.
  static List<PayrollDisbursement> toRegularize(PayrollSnapshot snapshot) => [
    for (final disbursement in snapshot.disbursements)
      if (disbursement.needsRegularization && !disbursement.isCancelled)
        disbursement,
  ];

  /// La paie précédente, si elle existe, doit être validée, **figée** sur la
  /// tablette (ses retenues comptent dans ce mois-ci), et sans geste en vol
  /// (une réouverture partie d'ailleurs la rendrait brouillon).
  static PayrollBlocker? _submitBlocker(
    PayrollSnapshot snapshot,
    String month,
  ) {
    final previousMonth = PayrollMonth.previous(month);
    final previous = snapshot.headers[previousMonth];
    if (previous == null) return null;
    final settled =
        previous.status == PayrollStatus.validated &&
        snapshot.frozenLines.containsKey(previousMonth) &&
        !gesturesOf(snapshot, previousMonth).any((g) => g.isInFlight);
    return settled ? null : PayrollBlocker.previousNotValidated;
  }

  /// Le dernier refus du mois — sauf si le serveur a enregistré depuis un
  /// geste plus récent (fait sur un autre poste) : le refus est alors dépassé.
  /// Comparé en instants, jamais sur l'ordre local, que l'horloge de la
  /// tablette fausserait.
  static PayrollGesture? _lastRefusal(List<PayrollGesture> gestures) {
    PayrollGesture? refusal;
    for (final gesture in gestures) {
      if (gesture.isRefused) refusal = gesture;
    }
    if (refusal == null) return null;
    final refusedAt = DateTime.tryParse(refusal.recordedAt);
    final overtaken = gestures.any((gesture) {
      if (gesture.isRefused || gesture.isInFlight) return false;
      final at = DateTime.tryParse(gesture.recordedAt);
      return at != null && refusedAt != null && at.isAfter(refusedAt);
    });
    return overtaken ? null : refusal;
  }

  static bool _hasAnyDisbursement(PayrollSnapshot snapshot, String month) =>
      snapshot.disbursements.any(
        (disbursement) =>
            disbursement.month == month &&
            !disbursement.isCancelled &&
            !disbursement.needsRegularization,
      );
}

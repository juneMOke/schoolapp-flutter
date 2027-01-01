import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_rule_failure.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_variables.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/staff_pay_profile.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_advance_payment.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_advance_request_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_arrears_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_circuit_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_money_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_read_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_settings_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_deduction_commands.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_notice.dart';

/// Les gestes de la paie : chacun passe par son cas d'usage et rend l'annonce
/// à montrer — succès, règle refusée, ou écriture impossible.
class PayrollCommands {
  final SavePayrollVariablesUseCase _variables;
  final SavePayrollPayoutPolicyUseCase _payoutPolicy;
  final PayPayrollArrearsUseCase? _payArrears;
  final SetPayrollArrearsPriorityUseCase? _priority;
  final RequestSalaryAdvanceUseCase? _request;
  final DecideSalaryAdvanceUseCase? _decide;
  final RecordPayrollGestureUseCase _gesture;
  final DisbursePayrollUseCase _disburse;
  final CancelPayrollDisbursementUseCase _cancelDisbursement;
  final GrantSalaryAdvanceUseCase _grant;
  final CancelSalaryAdvanceUseCase _cancelAdvance;
  final SaveStaffPayProfileUseCase _profile;
  final SavePayrollSettingsUseCase _settings;
  final RecordPayslipShareUseCase _share;
  final FetchPayslipUseCase _payslip;

  /// Les gestes du catalogue des rubriques ; absents, ils n'ont pas lieu.
  final PayrollDeductionCommands? deductions;

  const PayrollCommands({
    required SavePayrollVariablesUseCase variables,
    required SavePayrollPayoutPolicyUseCase payoutPolicy,
    PayPayrollArrearsUseCase? payArrears,
    SetPayrollArrearsPriorityUseCase? priority,
    RequestSalaryAdvanceUseCase? request,
    DecideSalaryAdvanceUseCase? decide,
    required RecordPayrollGestureUseCase gesture,
    required DisbursePayrollUseCase disburse,
    required CancelPayrollDisbursementUseCase cancelDisbursement,
    required GrantSalaryAdvanceUseCase grant,
    required CancelSalaryAdvanceUseCase cancelAdvance,
    required SaveStaffPayProfileUseCase profile,
    required SavePayrollSettingsUseCase settings,
    required RecordPayslipShareUseCase share,
    required FetchPayslipUseCase payslip,
    this.deductions,
  }) : _variables = variables,
       _payoutPolicy = payoutPolicy,
       _payArrears = payArrears,
       _priority = priority,
       _request = request,
       _decide = decide,
       _gesture = gesture,
       _disburse = disburse,
       _cancelDisbursement = cancelDisbursement,
       _grant = grant,
       _cancelAdvance = cancelAdvance,
       _profile = profile,
       _settings = settings,
       _share = share,
       _payslip = payslip;

  Future<PayrollNotice> saveVariables(
    PayrollMonthView view,
    PayrollVariables variables, {
    required String name,
  }) async => _notice(
    await _variables(view, variables),
    PayrollNotice(PayrollNoticeKind.variablesSaved, name: name),
  );

  Future<PayrollNotice> savePayoutPolicy(
    PayrollMonthView view,
    int ratePercent, {
    String? reason,
  }) async => _notice(
    await _payoutPolicy(view, ratePercent, reason: reason),
    PayrollNotice(PayrollNoticeKind.payoutPolicySaved, amount: '$ratePercent'),
  );

  /// Verse des arriérés, répartis du mois le plus ancien au plus récent.
  Future<PayrollNotice> payArrears(
    PayrollSnapshot snapshot,
    PayrollArrearsAgent agent, {
    required String currency,
    required int amountInCents,
    required PayrollDisbursementDraft proof,
    required String name,
  }) async {
    final payArrears = _payArrears;
    if (payArrears == null) {
      return const PayrollNotice(PayrollNoticeKind.writeFailed);
    }
    return _notice(
      await payArrears(
        snapshot,
        agent,
        currency: currency,
        amountInCents: amountInCents,
        proof: proof,
      ),
      PayrollNotice(
        PayrollNoticeKind.paid,
        name: name,
        amount: MoneyFormat.format(Money(amountInCents, currency)),
      ),
    );
  }

  Future<PayrollNotice> setArrearsPriority(
    PayrollArrear arrear, {
    required bool prioritized,
  }) async {
    final priority = _priority;
    if (priority == null) {
      return const PayrollNotice(PayrollNoticeKind.writeFailed);
    }
    return _notice(
      await priority(arrear, prioritized: prioritized),
      PayrollNotice(
        prioritized
            ? PayrollNoticeKind.arrearsPrioritized
            : PayrollNoticeKind.arrearsUnprioritized,
      ),
    );
  }

  Future<PayrollNotice> gesture(
    PayrollMonthView view,
    PayrollGestureKind kind, {
    String? reason,
  }) async => _notice(
    await _gesture(view, kind, reason: reason),
    PayrollNotice(switch (kind) {
      PayrollGestureKind.submit => PayrollNoticeKind.submitted,
      PayrollGestureKind.validate => PayrollNoticeKind.validated,
      PayrollGestureKind.returnToDraft => PayrollNoticeKind.returned,
      PayrollGestureKind.reopen => PayrollNoticeKind.reopened,
    }),
  );

  Future<PayrollNotice> disburse(
    PayrollMonthView view,
    PayrollDisbursementDraft draft, {
    required String name,
    required String amount,
  }) async => _notice(
    await _disburse(view, draft),
    PayrollNotice(PayrollNoticeKind.paid, name: name, amount: amount),
  );

  Future<PayrollNotice> cancelDisbursement(
    PayrollDisbursement disbursement,
    String reason,
  ) async => _notice(
    await _cancelDisbursement(disbursement, reason),
    const PayrollNotice(PayrollNoticeKind.payCancelled),
  );

  Future<PayrollNotice> grantAdvance(
    PayrollSnapshot snapshot,
    SalaryAdvanceDraft draft, {
    required String name,
    required String amount,
  }) async => _notice(
    await _grant(snapshot, draft),
    PayrollNotice(PayrollNoticeKind.advanceGranted, name: name, amount: amount),
  );

  /// Une avance demandée par le circuit des dépenses (B5).
  Future<PayrollNotice> requestAdvance(
    PayrollSnapshot snapshot,
    SalaryAdvanceDraft draft, {
    required String title,
    required DateTime today,
    required String amount,
    String? recordedByName,
  }) async {
    final request = _request;
    if (request == null) {
      return const PayrollNotice(PayrollNoticeKind.writeFailed);
    }
    return _notice(
      await request(
        snapshot,
        draft,
        title: title,
        today: today,
        recordedByName: recordedByName,
      ),
      PayrollNotice(PayrollNoticeKind.advanceRequested, amount: amount),
    );
  }

  /// La demande d'avance telle que la tablette la tient, ou `null`.
  Future<Expense?> advanceExpense(String expenseId) async =>
      (await _decide?.requestOf(expenseId))?.fold((_) => null, (e) => e);

  /// Approuver, refuser ou décaisser une demande d'avance (spec §10).
  Future<PayrollNotice> decideAdvance(
    Expense expense,
    ExpenseGesture gesture, {
    required String name,
    required String amount,
    String note = '',
    String? actorName,
    ExpenseAdvancePayment? advancePayment,
  }) async {
    final decide = _decide;
    if (decide == null) {
      return const PayrollNotice(PayrollNoticeKind.writeFailed);
    }
    return _notice(
      await decide(
        expense,
        gesture,
        note: note,
        actorName: actorName,
        advancePayment: advancePayment,
      ),
      PayrollNotice(
        switch (gesture) {
          ExpenseGesture.refuse => PayrollNoticeKind.advanceRefused,
          ExpenseGesture.pay => PayrollNoticeKind.advanceDisbursed,
          _ => PayrollNoticeKind.advanceApproved,
        },
        name: name,
        amount: amount,
      ),
    );
  }

  Future<PayrollNotice> cancelAdvance(
    PayrollSnapshot snapshot,
    SalaryAdvance advance,
    String reason,
  ) async => _notice(
    await _cancelAdvance(snapshot, advance, reason),
    const PayrollNotice(PayrollNoticeKind.advanceCancelled),
  );

  Future<PayrollNotice> saveProfile(StaffPayProfile profile) async => _notice(
    await _profile(profile),
    const PayrollNotice(PayrollNoticeKind.profileSaved),
  );

  Future<PayrollNotice> saveSettings(PayrollSettings settings) async => _notice(
    await _settings(settings),
    const PayrollNotice(PayrollNoticeKind.settingsSaved),
  );

  /// La trace locale d'une diffusion : un échec ne se montre pas, le bulletin
  /// est déjà parti.
  Future<void> recordShare(
    String month,
    String staffMemberId,
    PayrollShareChannel channel,
  ) => _share(month, staffMemberId, channel);

  /// Le bulletin scellé d'un agent — en ligne seulement.
  Future<Either<Failure, Uint8List>> payslip(
    String month,
    String staffMemberId,
  ) => _payslip(month, staffMemberId);

  Future<Either<Failure, Uint8List>> monthPayslips(String month) =>
      _payslip.month(month);

  Future<Either<Failure, Uint8List>> statement(String month) =>
      _payslip.statement(month);

  /// Le bulletin provisoire d'un agent, rendu par le serveur (P8).
  Future<Either<Failure, Uint8List>> payslipPreview(
    String month,
    String staffMemberId,
  ) => _payslip.preview(month, staffMemberId);

  /// La reconnaissance de dette d'une avance, à signer — en ligne seulement.
  Future<Either<Failure, Uint8List>> debtAcknowledgment(String expenseId) =>
      _payslip.debtAcknowledgment(expenseId);

  static PayrollNotice _notice(
    Either<Failure, Unit> result,
    PayrollNotice success,
  ) => result.fold(
    (failure) => failure is PayrollRuleFailure
        ? PayrollNotice(PayrollNoticeKind.refused, rule: failure.rule)
        : const PayrollNotice(PayrollNoticeKind.writeFailed),
    (_) => success,
  );
}

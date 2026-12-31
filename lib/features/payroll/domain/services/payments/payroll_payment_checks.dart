import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/capture/document_capture_policy.dart';
import 'package:school_app_flutter/core/capture/document_type_sniffer.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_fingerprint.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_rule_failure.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_available.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_fingerprinter.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_money_use_cases.dart';

/// Les contrôles de fond d'un paiement, faits sur ce que la tablette sait. Le
/// serveur les refait tous ; ici, ils évitent un refus des heures plus tard.
class PayrollPaymentChecks {
  final PayrollPaymentLedger ledger;
  final Map<String, PayrollMonthView> _views = {};

  PayrollPaymentChecks(this.ledger);

  PayrollMonthView viewOf(String month) =>
      _views[month] ??= PayrollLedger.monthView(ledger.snapshot, month);

  static PayrollPaymentRuleFailure _fail(
    PayrollPaymentRule rule, [
    Set<String> staff = const {},
  ]) => PayrollPaymentRuleFailure(rule, staffMemberIds: staff);

  /// Pourquoi ce contenu ne peut ni se soumettre, ni se déclarer ; `null` : il
  /// le peut.
  Failure? contentFailure(PayrollPaymentDraft draft) {
    final items = [for (final line in draft.lines) ...line.items];
    if (items.isEmpty || items.every((item) => item.amountInCents <= 0)) {
      return _fail(PayrollPaymentRule.empty);
    }
    final salaries = draft.kind == PayrollPaymentKind.salaries;
    if (items.any((item) => item.amountInCents <= 0) ||
        salaries &&
            (draft.month == null ||
                items.any(
                  (i) =>
                      i.source != PayrollItemSource.payroll ||
                      i.key != draft.month,
                )) ||
        draft.lines.map((l) => l.staffMemberId.toLowerCase()).toSet().length !=
            draft.lines.length) {
      return _fail(PayrollPaymentRule.invalid);
    }
    final months = {
      for (final item in items)
        if (item.source == PayrollItemSource.payroll) item.key,
    };
    for (final month in months) {
      final failure = monthFailure(month, salaries: salaries);
      if (failure != null) return failure;
    }
    final exceeding = <String>{};
    final stale = <String>{};
    for (final line in draft.lines) {
      for (final item in line.items) {
        final available = _availableOf(line, item, draft)?.availableInCents;
        if (available == null || item.amountInCents > available) {
          exceeding.add(line.staffMemberId.toLowerCase());
        } else if (item.dueInCents != available) {
          stale.add(line.staffMemberId.toLowerCase());
        }
      }
    }
    if (exceeding.isNotEmpty) {
      return _fail(PayrollPaymentRule.exceedsAvailable, exceeding);
    }
    return stale.isEmpty ? null : _fail(PayrollPaymentRule.stale, stale);
  }

  /// Pourquoi un mois ne se paie pas encore (pointage ouvert, mois plus ancien
  /// chez la direction…) ; `null` : il se paie.
  Failure? monthFailure(String month, {bool salaries = true}) {
    if (ledger.isLocked(month)) {
      // Verrouillé, mais ses lignes ne sont pas encore descendues ici.
      return ledger.snapshot.frozenLines[month] == null
          ? _fail(PayrollPaymentRule.notValidated)
          : null;
    }
    // Des arriérés ne portent que sur des mois verrouillés.
    if (!salaries) return _fail(PayrollPaymentRule.notValidated);
    final view = viewOf(month);
    if (view.validateBlocker == PayrollBlocker.attendanceOpen) {
      return _fail(PayrollPaymentRule.attendanceOpen);
    }
    for (final header in ledger.snapshot.headers.values) {
      final order = header.month.compareTo(month);
      if (order < 0 && header.status == PayrollStatus.submitted) {
        return _fail(PayrollPaymentRule.previousNotValidated);
      }
      if (order > 0 && header.status != PayrollStatus.draft) {
        return _fail(PayrollPaymentRule.laterPayrollLocked);
      }
    }
    // Une retenue dans une autre devise, une rubrique inconnue ou refusée.
    final blocker = view.validateBlocker;
    return blocker == null ? null : PayrollRuleFailure(blocker.rule);
  }

  PayrollAvailable? _availableOf(
    PayrollPaymentLine line,
    PayrollPaymentItem item,
    PayrollPaymentDraft draft,
  ) {
    if (item.source == PayrollItemSource.manual) {
      final arrear = ledger.book.manualArrear(item.key);
      return arrear == null || arrear.currency != draft.currency
          ? null
          : ledger.availableOfManual(
              arrear,
              line.staffMemberId,
              except: draft.id,
            );
    }
    final salary = ledger.isLocked(item.key)
        ? ledger.frozenLine(item.key, line.staffMemberId)
        : viewOf(item.key).line(line.staffMemberId);
    return salary == null || salary.currency != draft.currency
        ? null
        : ledger.availableOf(salary, except: draft.id);
  }

  /// L'empreinte du livre, tant qu'un des mois n'est pas verrouillé (§3.6).
  Future<PayrollFingerprint?> ledgerFingerprint(String? month) async =>
      month == null || ledger.isLocked(month)
      ? null
      : PayrollFingerprinter.of(viewOf(month).lines);

  /// La preuve d'un versement, selon son mode ; `null` : complète.
  static PayrollPaymentRule? payoutRule(PayrollPayout payout) {
    final reference = payout.reference?.trim() ?? '';
    final shortReference =
        reference.length < DisbursePayrollUseCase.minReferenceLength;
    return switch (payout.mode) {
      PayoutMode.cash =>
        payout.signedRegister ? null : PayrollPaymentRule.signatureRequired,
      PayoutMode.mobileMoney =>
        payout.operator == null ||
                !PhoneNumberFormat.isValid(payout.payoutPhone ?? '')
            ? PayrollPaymentRule.mobileDetailsRequired
            : shortReference
            ? PayrollPaymentRule.invalidReference
            : null,
      PayoutMode.bank =>
        (payout.bankName?.trim() ?? '').isEmpty
            ? PayrollPaymentRule.bankDetailsRequired
            : shortReference
            ? PayrollPaymentRule.invalidReference
            : null,
    };
  }

  /// Le type se lit dans les octets, comme au serveur (§4.4).
  static PayrollPaymentRule? proofRule(CapturedDocument document) {
    const policy = DocumentCapturePolicy.expenseAttachment;
    final type = DocumentTypeSniffer.sniff(document.bytes);
    if (type == null || !policy.acceptedTypes.contains(type)) {
      return PayrollPaymentRule.proofUnsupported;
    }
    return document.bytes.length > policy.maxBytes
        ? PayrollPaymentRule.proofTooLarge
        : null;
  }

  static PayrollPaymentRule? proofsRule(
    List<CapturedDocument> documents, {
    required bool required,
    int existing = 0,
  }) {
    final count = documents.length + existing;
    if (count > PayrollPaymentProof.maxPerPayment) {
      return PayrollPaymentRule.tooManyProofs;
    }
    if (required && count == 0) return PayrollPaymentRule.proofRequired;
    for (final document in documents) {
      final rule = proofRule(document);
      if (rule != null) return rule;
    }
    return null;
  }

  static Either<Failure, T> left<T>(
    PayrollPaymentRule rule, [
    Set<String> staff = const {},
  ]) => Left(_fail(rule, staff));
}

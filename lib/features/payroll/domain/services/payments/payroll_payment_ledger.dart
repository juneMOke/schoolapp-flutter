import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_available.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_progress.dart';

/// Croise les paiements avec les salaires : disponible, avancement, reste à
/// verser. Une seule lecture pour tous les écrans — la même dette dans
/// Paiements, Arriérés et Dossiers (contrat Paie v2, §5).
class PayrollPaymentLedger {
  final PayrollSnapshot snapshot;
  final PayrollPaymentBook book;

  const PayrollPaymentLedger(this.snapshot, this.book);

  bool isLocked(String month) =>
      snapshot.headers[month]?.status == PayrollStatus.validated;

  PayrollLine? frozenLine(String month, String staffMemberId) {
    final wanted = staffMemberId.toLowerCase();
    for (final line in snapshot.frozenLines[month] ?? const <PayrollLine>[]) {
      if (line.staffMemberId.toLowerCase() == wanted) return line;
    }
    return null;
  }

  /// Le disponible d'un salaire (§3.1). [line] : la ligne figée, ou calculée si
  /// le mois ne l'est pas. [except] : le paiement que l'on prépare ne se
  /// réserve pas à lui-même.
  PayrollAvailable availableOf(PayrollLine line, {String? except}) =>
      PayrollAvailable.of(
        netInCents: line.netInCents,
        liveInCents: [_livePaid(line)],
        payments: _reservations(
          PayrollItemSource.payroll,
          line.month,
          line.staffMemberId,
          line.currency,
          except,
        ),
      );

  /// Le même pour un arriéré créé à la main ; rien tant qu'il n'est pas dû.
  PayrollAvailable availableOfManual(
    ManualArrear arrear,
    String staffMemberId, {
    String? except,
  }) => PayrollAvailable.of(
    netInCents: arrear.status == ManualArrearStatus.approved
        ? arrear.amountPerStaffInCents
        : 0,
    liveInCents: [arrear.paidTo(staffMemberId)],
    payments: _reservations(
      PayrollItemSource.manual,
      arrear.id,
      staffMemberId,
      arrear.currency,
      except,
    ),
  );

  int _livePaid(PayrollLine line) => snapshot.disbursements
      .where(
        (d) =>
            d.month == line.month &&
            d.isLive &&
            d.amount.currency == line.currency &&
            d.staffMemberId.toLowerCase() == line.staffMemberId.toLowerCase(),
      )
      .fold(0, (sum, d) => sum + d.amount.amountInCents);

  Iterable<PayrollReservation> _reservations(
    PayrollItemSource source,
    String key,
    String staffMemberId,
    String currency,
    String? except,
  ) sync* {
    for (final payment in book.payments) {
      if (payment.id == except || payment.currency != currency) continue;
      for (final item in payment.line(staffMemberId)?.items ?? const []) {
        if (item.source == source && item.key == key) {
          yield (
            status: payment.status,
            amountInCents: item.amountInCents,
            paidInCents: item.paidInCents,
          );
        }
      }
    }
  }

  /// Payé, différé, non payé d'une ligne figée (§3.4).
  PayrollProgress progressOf(PayrollLine line) {
    final ordered = _submitted(line);
    final paid = _livePaid(line);
    return PayrollProgress.of(
      netInCents: line.netInCents,
      paidInCents: paid,
      frozenDeferredInCents: line.deferredInCents,
      monthHasPayment: book.payments.any(
        (p) =>
            p.status != PayrollPaymentStatus.draft &&
            p.months.contains(line.month),
      ),
      decisions: [
        for (final (rank, payment) in ordered.indexed)
          for (final item
              in payment.line(line.staffMemberId)?.items ??
                  const <PayrollPaymentItem>[])
            if (item.source == PayrollItemSource.payroll &&
                item.key == line.month)
              (
                submissionRank: rank,
                status: payment.status,
                dueInCents: item.dueInCents,
                amountInCents: item.amountInCents,
              ),
      ],
    );
  }

  /// Les paiements de la devise dans l'ordre de leur dernière soumission.
  List<PayrollPayment> _submitted(PayrollLine line) {
    String at(PayrollPayment payment) =>
        payment.gestures
            .where(
              (g) =>
                  !g.isRefused &&
                  (g.kind == PayrollPaymentGestureKind.submit ||
                      g.kind == PayrollPaymentGestureKind.declare),
            )
            .lastOrNull
            ?.at ??
        payment.clientUpdatedAt;
    return [
      for (final payment in book.payments)
        if (payment.currency == line.currency) payment,
    ]..sort((a, b) {
      final byTime = at(a).compareTo(at(b));
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
  }

  /// Ce qui reste à verser sur un élément (§4.3) : le reste du paiement, borné
  /// par ce que le net laisse encore, versements v1 compris.
  int remainingOf(PayrollPaymentItem item, String staffMemberId) {
    final int left;
    if (item.source == PayrollItemSource.manual) {
      final arrear = book.manualArrear(item.key);
      left = arrear?.remainingOf(staffMemberId) ?? item.remainingInCents;
    } else {
      final line = frozenLine(item.key, staffMemberId);
      left = line == null
          ? item.remainingInCents
          : line.netInCents - _livePaid(line);
    }
    final remaining = left < item.remainingInCents
        ? left
        : item.remainingInCents;
    return remaining < 0 ? 0 : remaining;
  }

  /// Les paiements qui empêchent de rouvrir [month] (§1.4).
  List<PayrollPayment> activeOn(String month) => [
    for (final payment in book.payments)
      if (payment.status.reserves && payment.months.contains(month)) payment,
  ];

  /// Un paiement verse-t-il ou réserve-t-il cet arriéré ?
  bool isInUse(ManualArrear arrear) =>
      arrear.paidByStaff.values.any((paid) => paid > 0) ||
      book.payments.any(
        (p) => p.status.reserves && p.manualArrearIds.contains(arrear.id),
      );

  /// Le cumul que compare le plafond des déclarations (Q3) : celles de la
  /// devise que personne n'a encore jugées conformes.
  int declaredInCents(String currency, {String? except}) => book.payments
      .where(
        (p) =>
            p.id != except &&
            p.currency == currency &&
            p.isDeclaration &&
            p.status.isInForce &&
            (p.reviewStatus == PayrollReviewStatus.toReview ||
                p.reviewStatus == PayrollReviewStatus.flagged),
      )
      .fold(0, (sum, p) => sum + p.amountInCents);

  int declaredArrearsInCents(String currency, {String? except}) => book
      .manualArrears
      .where(
        (a) =>
            a.id != except &&
            a.currency == currency &&
            a.isDeclaration &&
            a.status != ManualArrearStatus.cancelled &&
            a.status != null &&
            a.reviewStatus != PayrollReviewStatus.conform,
      )
      .fold(0, (sum, a) => sum + a.totalInCents);

  /// Le total dû dans une devise : restes des mois verrouillés, plus restes
  /// des arriérés approuvés (§5).
  int totalDueInCents(String currency) {
    var total = 0;
    for (final entry in snapshot.frozenLines.entries) {
      if (!isLocked(entry.key)) continue;
      for (final line in entry.value) {
        if (line.currency != currency || line.formulaVersion < 2) continue;
        final left = line.netInCents - _livePaid(line);
        if (left > 0) total += left;
      }
    }
    return total +
        book.manualArrears
            .where(
              (a) =>
                  a.currency == currency &&
                  a.status == ManualArrearStatus.approved,
            )
            .fold(0, (sum, a) => sum + a.remainingInCents);
  }
}

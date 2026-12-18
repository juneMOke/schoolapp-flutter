import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/previous_arrears_repository.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_finance_entities.dart';

/// Les frais de l'année du dossier (R10), lus sur le grand-livre local : une
/// ligne par créance, le payé = miroir serveur + versements de ce poste pas
/// encore remontés (règle unique `PaymentInForceSql`), totaux par devise —
/// jamais additionnés entre devises. Pur.
abstract final class DossierFeesBuilder {
  static DossierFees build({
    required List<LocalStudentCharge> charges,
    required String academicYearId,
    PreviousArrears arrears = PreviousArrears.none,
  }) {
    final lines = [
      for (final c in charges)
        if (c.belongsToYear(academicYearId))
          DossierFeeLine(
            chargeId: c.id,
            label: c.label.trim().isEmpty ? c.feeCode : c.label,
            feeCode: c.feeCode,
            feeTariffCode: c.feeTariffCode,
            currency: c.currency.trim().toUpperCase(),
            expectedCents: c.expectedAmountInCents,
            // Un versement annulé localement peut rendre le payé négatif.
            paidCents: c.optimisticPaidInCents < 0
                ? 0
                : c.optimisticPaidInCents,
          ),
    ];
    // Par devise, jamais d'une devise à l'autre. Même règle que les lignes :
    // le payé tel quel, le dû = Σ des restes par ligne (un trop-perçu sur un
    // frais ne paie pas le suivant).
    final expected = <String, int>{};
    final paid = <String, int>{};
    final remaining = <String, int>{};
    for (final l in lines) {
      expected[l.currency] = (expected[l.currency] ?? 0) + l.expectedCents;
      paid[l.currency] = (paid[l.currency] ?? 0) + l.paidCents;
      remaining[l.currency] = (remaining[l.currency] ?? 0) + l.remainingCents;
    }
    final currencies = expected.keys.toList()..sort(_byCurrency);
    return DossierFees(
      available: lines.isNotEmpty,
      lines: lines,
      totals: [
        for (final c in currencies)
          DossierFeeTotal(
            currency: c,
            expectedCents: expected[c]!,
            paidCents: paid[c] ?? 0,
            remainingCents: remaining[c] ?? 0,
          ),
      ],
      arrears: _arrears(arrears),
    );
  }

  static List<DossierArrear> _arrears(PreviousArrears arrears) {
    if (arrears.isEmpty) return const [];
    if (arrears.lines.isNotEmpty) {
      return [
        for (final l in arrears.lines)
          if (l.remaining.amountInCents > 0)
            DossierArrear(
              label: l.label,
              currency: l.remaining.currency,
              remainingCents: l.remaining.amountInCents,
            ),
      ];
    }
    // Sans détail servi : une ligne par devise, sans libellé.
    return [
      for (final m in arrears.totals.entries)
        if (m.amountInCents > 0)
          DossierArrear(
            label: '',
            currency: m.currency,
            remainingCents: m.amountInCents,
          ),
    ];
  }

  /// USD d'abord, puis CDF, puis l'ordre alphabétique (comme
  /// `EnrollmentFeeSummary`).
  static int _byCurrency(String a, String b) {
    int rank(String c) => switch (c) {
      'USD' => 0,
      'CDF' => 1,
      _ => 2,
    };
    final r = rank(a).compareTo(rank(b));
    return r != 0 ? r : a.compareTo(b);
  }
}

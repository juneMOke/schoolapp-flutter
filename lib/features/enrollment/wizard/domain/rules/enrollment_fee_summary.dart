import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_finance_entities.dart';

/// Les frais de l'année d'après la classe demandée (R13, contrat §2.3, V3).
///
/// Lecture seule : le barème du NIVEAU. Une ligne sans niveau (« de cycle »)
/// n'existe pas au serveur, l'aperçu ne s'appuie donc que sur
/// `schoolLevelId == niveau`. Un total par devise, USD d'abord, jamais
/// converti ni additionné entre devises.
class EnrollmentFeeSummary {
  /// Les lignes du niveau, dans l'ordre du barème.
  final List<LocalFeeTariff> lines;

  /// « À payer à l'inscription » : les natures d'inscription (V3). Vide ⇒ la
  /// ligne ne s'affiche pas.
  final List<Money> dueAtEnrollment;

  /// « Total de l'année » : toutes les lignes.
  final List<Money> yearTotal;

  const EnrollmentFeeSummary._({
    required this.lines,
    required this.dueAtEnrollment,
    required this.yearTotal,
  });

  /// Les natures qui font « À payer à l'inscription » (décision V3, 16/12).
  static const Set<String> enrollmentFeeCodes = {
    'REGISTRATION',
    'ENROLLMENT',
    'APPLICATION',
    'ADMISSION',
  };

  static bool isEnrollmentFee(String feeCode) =>
      enrollmentFeeCodes.contains(feeCode.trim().toUpperCase());

  bool get isEmpty => lines.isEmpty;

  factory EnrollmentFeeSummary.of({
    required List<LocalFeeTariff> tariffs,
    required String schoolLevelId,
  }) {
    final lines = [
      for (final t in tariffs)
        if (t.schoolLevelId == schoolLevelId) t,
    ];
    return EnrollmentFeeSummary._(
      lines: lines,
      dueAtEnrollment: _totals(lines.where((t) => isEnrollmentFee(t.feeCode))),
      yearTotal: _totals(lines),
    );
  }

  static List<Money> _totals(Iterable<LocalFeeTariff> lines) {
    final byCurrency = <String, int>{};
    for (final line in lines) {
      final currency = line.currency.trim().toUpperCase();
      byCurrency[currency] = (byCurrency[currency] ?? 0) + line.amountInCents;
    }
    final currencies = byCurrency.keys.toList()
      ..sort((a, b) {
        final rank = _rank(a).compareTo(_rank(b));
        return rank != 0 ? rank : a.compareTo(b);
      });
    return [for (final c in currencies) Money(byCurrency[c]!, c)];
  }

  static int _rank(String currency) => switch (currency) {
    'USD' => 0,
    'CDF' => 1,
    _ => 2,
  };
}

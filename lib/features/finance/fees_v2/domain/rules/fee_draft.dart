import 'package:equatable/equatable.dart';

/// Une échéance en cours de saisie : un jour et un montant en centimes, l'un
/// ou l'autre encore vide.
class DraftInstallment extends Equatable {
  final DateTime? day;
  final int? cents;

  /// Le rang envoyé ; `null` = sa place dans la liste (1..n), ce que fait
  /// toujours la fenêtre. Posé seulement pour rejouer les vecteurs V5.
  final int? rank;

  const DraftInstallment({this.day, this.cents, this.rank});

  DraftInstallment copyWith({
    DateTime? day,
    int? cents,
    bool clearCents = false,
  }) => DraftInstallment(
    day: day ?? this.day,
    cents: clearCents ? null : (cents ?? this.cents),
    rank: rank,
  );

  @override
  List<Object?> get props => [day, cents, rank];
}

/// Ce qu'un contrôle R3 refuse, dans l'ordre du serveur (contrat §1.2,
/// vecteurs V5 `checks`) : le premier qui échoue gagne. [serverCode] est le
/// `detailCode` du 422 correspondant.
enum FeeDraftProblem {
  nameRequired('FEE_NAME_REQUIRED'),
  totalRequired('FEE_TOTAL_REQUIRED'),
  ranksInvalid('INSTALLMENT_RANKS_INVALID'),
  dateRequired('INSTALLMENT_DATE_REQUIRED'),
  dateOutOfYear('INSTALLMENT_OUT_OF_YEAR'),
  notOrdered('INSTALLMENTS_NOT_ORDERED'),
  amountRequired('INSTALLMENT_AMOUNT_REQUIRED'),
  sumMismatch('INSTALLMENTS_SUM_MISMATCH'),
  levelsRequired('LEVELS_REQUIRED');

  final String serverCode;
  const FeeDraftProblem(this.serverCode);
}

/// Où en est la somme des échéances face au total (indicateur sous la liste).
sealed class InstallmentBalance {
  const InstallmentBalance();
}

/// Le total n'est pas encore saisi : « Saisissez d'abord le total ».
class BalanceNoTotal extends InstallmentBalance {
  const BalanceNoTotal();
}

/// « Il reste … ».
class BalanceRemaining extends InstallmentBalance {
  final int cents;
  const BalanceRemaining(this.cents);
}

/// « Dépassement de … ».
class BalanceExceeded extends InstallmentBalance {
  final int cents;
  const BalanceExceeded(this.cents);
}

/// « ✓ Échéances = total ».
class BalanceEqual extends InstallmentBalance {
  final int cents;
  const BalanceEqual(this.cents);
}

/// Les règles de la fenêtre d'un frais (R3, R4), pures.
abstract final class FeeDraftRules {
  /// Répartir à parts égales (R4, vecteurs V5) : quotient entier en
  /// centimes, le reste à la dernière échéance.
  static List<int> splitEqually(int totalCents, int count) {
    if (count <= 0) return const [];
    final share = totalCents ~/ count;
    final rest = totalCents - share * count;
    return [
      for (var i = 0; i < count; i++) i == count - 1 ? share + rest : share,
    ];
  }

  static int sumOf(List<DraftInstallment> installments) =>
      installments.fold(0, (s, i) => s + (i.cents ?? 0));

  static InstallmentBalance balance(
    int? totalCents,
    List<DraftInstallment> installments,
  ) {
    if (totalCents == null || totalCents <= 0) return const BalanceNoTotal();
    final diff = totalCents - sumOf(installments);
    if (diff > 0) return BalanceRemaining(diff);
    if (diff < 0) return BalanceExceeded(-diff);
    return BalanceEqual(totalCents);
  }

  /// Le premier refus (R3), dans l'ordre du serveur (vecteurs V5) ; `null`
  /// si le frais peut partir. [totalCents] absent : la somme des échéances
  /// fait foi. [yearStart] / [yearEnd] : bornes de l'année scolaire, au jour,
  /// incluses ; une borne absente ne contrôle rien. Les échéances sont
  /// contrôlées dans l'ordre de leurs rangs.
  static FeeDraftProblem? firstProblem({
    required String name,
    required int? totalCents,
    required List<DraftInstallment> installments,
    required int levelCount,
    DateTime? yearStart,
    DateTime? yearEnd,
  }) {
    if (name.trim().isEmpty) return FeeDraftProblem.nameRequired;
    final sum = sumOf(installments);
    final total = totalCents ?? sum;
    if (installments.isEmpty || total <= 0) {
      return FeeDraftProblem.totalRequired;
    }
    final ranked = [
      for (final (k, i) in installments.indexed) (i.rank ?? k + 1, i),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    for (final (k, r) in ranked.indexed) {
      if (r.$1 != k + 1) return FeeDraftProblem.ranksInvalid;
    }
    final byRank = [for (final r in ranked) r.$2];
    if (byRank.any((i) => i.day == null)) {
      return FeeDraftProblem.dateRequired;
    }
    final start = yearStart == null ? null : _day(yearStart);
    final end = yearEnd == null ? null : _day(yearEnd);
    for (final i in byRank) {
      final d = _day(i.day!);
      if ((start != null && d.isBefore(start)) ||
          (end != null && d.isAfter(end))) {
        return FeeDraftProblem.dateOutOfYear;
      }
    }
    for (var k = 1; k < byRank.length; k++) {
      if (!_day(byRank[k].day!).isAfter(_day(byRank[k - 1].day!))) {
        return FeeDraftProblem.notOrdered;
      }
    }
    if (byRank.any((i) => (i.cents ?? 0) <= 0)) {
      return FeeDraftProblem.amountRequired;
    }
    if (sum != total) return FeeDraftProblem.sumMismatch;
    if (levelCount == 0) return FeeDraftProblem.levelsRequired;
    return null;
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
}

import 'package:equatable/equatable.dart';

/// Une échéance en cours de saisie : un jour et un montant en centimes, l'un
/// ou l'autre encore vide.
class DraftInstallment extends Equatable {
  final DateTime? day;
  final int? cents;

  const DraftInstallment({this.day, this.cents});

  DraftInstallment copyWith({
    DateTime? day,
    int? cents,
    bool clearCents = false,
  }) => DraftInstallment(
    day: day ?? this.day,
    cents: clearCents ? null : (cents ?? this.cents),
  );

  @override
  List<Object?> get props => [day, cents];
}

/// Ce qu'un contrôle R3 refuse, dans l'ordre des messages de la spec.
enum FeeDraftProblem {
  nameRequired,
  totalRequired,
  dateRequired,
  dateOutOfYear,
  notOrdered,
  amountRequired,
  sumMismatch,
  levelsRequired,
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

  /// Le premier refus (R3), dans l'ordre de la spec ; `null` si le frais
  /// peut partir. [yearStart] / [yearEnd] : bornes de l'année scolaire, au
  /// jour ; une borne absente ne contrôle rien.
  static FeeDraftProblem? firstProblem({
    required String name,
    required int? totalCents,
    required List<DraftInstallment> installments,
    required int levelCount,
    DateTime? yearStart,
    DateTime? yearEnd,
  }) {
    if (name.trim().isEmpty) return FeeDraftProblem.nameRequired;
    if (totalCents == null || totalCents <= 0) {
      return FeeDraftProblem.totalRequired;
    }
    if (installments.any((i) => i.day == null)) {
      return FeeDraftProblem.dateRequired;
    }
    final start = yearStart == null ? null : _day(yearStart);
    final end = yearEnd == null ? null : _day(yearEnd);
    for (final i in installments) {
      final d = _day(i.day!);
      if ((start != null && d.isBefore(start)) ||
          (end != null && d.isAfter(end))) {
        return FeeDraftProblem.dateOutOfYear;
      }
    }
    for (var k = 1; k < installments.length; k++) {
      if (!installments[k].day!.isAfter(installments[k - 1].day!)) {
        return FeeDraftProblem.notOrdered;
      }
    }
    if (installments.any((i) => (i.cents ?? 0) <= 0)) {
      return FeeDraftProblem.amountRequired;
    }
    if (sumOf(installments) != totalCents) return FeeDraftProblem.sumMismatch;
    if (levelCount == 0) return FeeDraftProblem.levelsRequired;
    return null;
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
}

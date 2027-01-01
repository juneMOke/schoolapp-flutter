import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';

/// Une avance suivie jusqu'à son dernier franc : sortie, retenues, solde.
class SalaryAdvanceFlow {
  final SalaryAdvance advance;

  /// Les mois validés où quelque chose a été retenu, du plus ancien au plus
  /// récent.
  final List<String> withheldMonths;

  /// La dernière paie n'a pas pu tout prendre : le reste glisse.
  final bool carriedOver;

  const SalaryAdvanceFlow({
    required this.advance,
    required this.withheldMonths,
    required this.carriedOver,
  });

  double get progress {
    final total = advance.amount.amountInCents;
    if (total <= 0) return 0;
    return ((total - advance.remainingInCents) / total).clamp(0, 1);
  }

  /// Celles qui restent à retenir d'abord, la plus récente en tête.
  static List<SalaryAdvanceFlow> of(PayrollSnapshot snapshot) {
    final months = [
      for (final entry in snapshot.headers.entries)
        if (entry.value.status == PayrollStatus.validated &&
            snapshot.frozenLines.containsKey(entry.key))
          entry.key,
    ]..sort();
    final flows = <SalaryAdvanceFlow>[];
    for (final advance in snapshot.advances) {
      if (!advance.isLive) continue;
      final withheld = <String>[];
      var carried = false;
      for (final month in months) {
        for (final line in snapshot.frozenLines[month]!) {
          for (final part in line.advances) {
            if (part.advanceId != advance.id) continue;
            if (part.takenInCents > 0) withheld.add(month);
            carried = part.carriedInCents > 0;
          }
        }
      }
      flows.add(
        SalaryAdvanceFlow(
          advance: advance,
          withheldMonths: withheld,
          carriedOver: carried && !advance.isSettled,
        ),
      );
    }
    flows.sort((a, b) {
      if (a.advance.isSettled != b.advance.isSettled) {
        return a.advance.isSettled ? 1 : -1;
      }
      final byDay = b.advance.grantedOn.compareTo(a.advance.grantedOn);
      return byDay != 0 ? byDay : a.advance.id.compareTo(b.advance.id);
    });
    return flows;
  }
}

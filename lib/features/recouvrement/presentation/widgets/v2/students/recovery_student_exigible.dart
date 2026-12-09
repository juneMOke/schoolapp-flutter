import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/v2/students/recovery_students_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'échu restant d'une ligne qui vaut quelque chose — les devises à zéro
/// n'ont rien à dire. Vide : rien d'échu, ou réponse d'avant la v3.
List<Money> recoveryExigibleOwed(List<Money> exigible) => [
  for (final m in exigible)
    if (m.amountInCents > 0) m,
];

/// « dont 50 $ échu » sous le reste d'une ligne d'élève (Recouvrement v3) :
/// la part du reste déjà échue au jour du calcul, servie par le serveur et
/// jamais recalculée. Rien quand rien n'est échu.
class RecoveryExigibleUnder extends StatelessWidget {
  final List<Money> exigible;
  final List<String> currencies;

  const RecoveryExigibleUnder({
    super.key,
    required this.exigible,
    required this.currencies,
  });

  @override
  Widget build(BuildContext context) {
    final owed = recoveryExigibleOwed(exigible);
    if (owed.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final line in recoveryAmountLines(owed, currencies))
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              l10n.recoveryStudentsExigibleUnder(line),
              maxLines: 1,
              softWrap: false,
              style: AppTypography.labelSmall.copyWith(
                color: DashboardTones.encreLisible(DashboardSense.manquant),
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    );
  }
}

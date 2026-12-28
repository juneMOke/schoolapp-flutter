import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_section.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'emporte l'enregistrement. En modification : « Appliquer la
/// modification à » ({classe} seulement / toutes les classes du cycle, R5) ;
/// cette portée ne règle que l'échéancier : le nom, la nature et la devise
/// valent pour tout le frais (avenant B1).
/// Toujours, AVANT d'enregistrer : le barème vaut aussi pour les élèves déjà
/// inscrits (U1, U11) ; une baisse passe sur la prochaine tranche ouverte de
/// la même devise, sinon devient un remboursement à faire (U2).
///
/// La phrase de la maquette (« les élèves déjà facturés gardent leurs
/// montants ») contredit le contrat figé (U1) : elle est remplacée.
class FeeEditorImpact extends StatelessWidget {
  final bool showScope;
  final FeeEditScope scope;
  final String levelName;
  final String cycleName;
  final int cycleSize;
  final bool lowered;

  /// Un frais neuf ou ajouté à une classe : il facture les élèves déjà
  /// inscrits sur les niveaux choisis (création rétroactive).
  final bool billsEnrolled;
  final ValueChanged<FeeEditScope> onScope;

  const FeeEditorImpact({
    super.key,
    required this.showScope,
    required this.scope,
    required this.levelName,
    required this.cycleName,
    required this.cycleSize,
    required this.lowered,
    required this.billsEnrolled,
    required this.onScope,
  });

  /// « du primaire » ; un sigle (« CTEB ») garde ses capitales.
  static String _inSentence(String name) =>
      name == name.toUpperCase() ? name : name.toLowerCase();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final note = AppTypography.bodySmall.copyWith(color: AppColors.insOcre);
    final hint = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return FeeEditorSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showScope) ...[
            Text(l10n.finFeesEditorScope, style: FinFeesType.title),
            RadioGroup<FeeEditScope>(
              groupValue: scope,
              onChanged: (v) {
                if (v != null) onScope(v);
              },
              child: Column(
                children: [
                  RadioListTile<FeeEditScope>(
                    value: FeeEditScope.levelOnly,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: AppColors.bleuArdoise,
                    title: Text(
                      l10n.finFeesEditorScopeLevel(levelName),
                      style: FinFeesType.body,
                    ),
                  ),
                  RadioListTile<FeeEditScope>(
                    value: FeeEditScope.wholeCycle,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: AppColors.bleuArdoise,
                    title: Text(
                      l10n.finFeesEditorScopeCycle(
                        _inSentence(cycleName),
                        cycleSize,
                      ),
                      style: FinFeesType.body,
                    ),
                  ),
                ],
              ),
            ),
            Text(l10n.finFeesEditorScopeIdentity, style: hint),
            const SizedBox(height: AppSpacing.xs),
          ],
          Semantics(
            liveRegion: true,
            child: Text(
              billsEnrolled
                  ? l10n.finFeesEditorRetroNew
                  : l10n.finFeesEditorRetro,
              style: note,
            ),
          ),
          if (lowered) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.finFeesEditorRetroLower, style: note),
          ],
        ],
      ),
    );
  }
}

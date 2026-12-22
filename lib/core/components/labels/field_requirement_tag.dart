import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sous ce widget, les champs du socle (texte, date, liste, libellé de
/// contrôle) remplacent l'astérisque de leur libellé par une pastille
/// « obligatoire » (rouge doux) ou « facultatif » (gris) — le formulaire
/// d'identité du dossier d'un élève (spec dossier v2.2, R16).
///
/// Désactivé par défaut : sans ce widget, l'astérisque reste, partout.
class FieldRequirementTags extends InheritedWidget {
  /// Faux : un champ facultatif ne porte aucune pastille, mais garde la
  /// hauteur de ses voisins obligatoires (leurs champs restent alignés).
  final bool showOptional;

  const FieldRequirementTags({
    super.key,
    this.showOptional = true,
    required super.child,
  });

  static bool showsOptionalOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<FieldRequirementTags>()
          ?.showOptional ??
      true;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FieldRequirementTags>() !=
      null;

  @override
  bool updateShouldNotify(FieldRequirementTags oldWidget) =>
      oldWidget.showOptional != showOptional;
}

/// Le libellé d'un champ : astérisque rouge si [requiredField], ou, sous
/// [FieldRequirementTags], la pastille qui dit « obligatoire » ou
/// « facultatif ».
class FieldRequirementLabel extends StatelessWidget {
  final String label;
  final bool requiredField;
  final TextStyle style;

  const FieldRequirementLabel({
    super.key,
    required this.label,
    required this.requiredField,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (!FieldRequirementTags.of(context)) {
      return Text.rich(
        TextSpan(
          text: label,
          children: [
            if (requiredField)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.error),
              ),
          ],
        ),
        style: style,
      );
    }
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(label, style: style),
        if (requiredField || FieldRequirementTags.showsOptionalOf(context))
          FieldRequirementPill(requiredField: requiredField)
        else
          const Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: FieldRequirementPill(requiredField: false),
          ),
      ],
    );
  }
}

/// « obligatoire » en rouge doux, « facultatif » en gris.
class FieldRequirementPill extends StatelessWidget {
  final bool requiredField;

  const FieldRequirementPill({super.key, required this.requiredField});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (Color fill, Color ink) = requiredField
        ? (AppColors.gestureDangerSoft, AppColors.error)
        : (AppColors.gestureNeutralSoft, AppColors.gestureNeutral);
    return DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        child: Text(
          requiredField ? l10n.fieldTagRequired : l10n.fieldTagOptional,
          style: AppTypography.labelSmall.copyWith(
            color: ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

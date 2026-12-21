import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Les pastilles « obligatoire » (rouge doux) et « facultatif » (gris)
/// derrière l'intitulé d'un champ, à la place de l'astérisque.
///
/// **Option désactivée par défaut** : seuls les formulaires posés sous ce
/// widget les montrent (assistant d'inscription v2.2, dossier). Les autres
/// écrans gardent l'astérisque.
class FieldRequirementBadges extends InheritedWidget {
  final String requiredLabel;
  final String optionalLabel;

  const FieldRequirementBadges({
    super.key,
    required this.requiredLabel,
    required this.optionalLabel,
    required super.child,
  });

  static FieldRequirementBadges? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FieldRequirementBadges>();

  /// Ce qui suit l'intitulé : la pastille sous ce widget, l'astérisque
  /// rouge sinon (rien pour un champ facultatif).
  static List<InlineSpan> markOf(BuildContext context, bool required) {
    final scope = maybeOf(context);
    if (scope == null) {
      return [
        if (required)
          const TextSpan(
            text: ' *',
            style: TextStyle(color: AppColors.error),
          ),
      ];
    }
    return [
      const WidgetSpan(child: SizedBox(width: AppSpacing.sm)),
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: FieldRequirementPill(
          label: required ? scope.requiredLabel : scope.optionalLabel,
          required: required,
        ),
      ),
    ];
  }

  @override
  bool updateShouldNotify(FieldRequirementBadges oldWidget) =>
      requiredLabel != oldWidget.requiredLabel ||
      optionalLabel != oldWidget.optionalLabel;
}

/// La pastille elle-même, aussi posée derrière un titre de section.
class FieldRequirementPill extends StatelessWidget {
  final String label;
  final bool required;

  const FieldRequirementPill({
    super.key,
    required this.label,
    required this.required,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: required
          ? AppColors.gestureDangerSoft
          : AppColors.gestureNeutralSoft,
      borderRadius: AppRadius.brPill,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: required ? AppColors.error : AppColors.gestureNeutral,
          height: 1.2,
        ),
      ),
    ),
  );
}

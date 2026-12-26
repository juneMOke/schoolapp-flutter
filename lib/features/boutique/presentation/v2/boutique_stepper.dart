import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// − quantité + : le chiffre rebondit à chaque appui (M5). Au doigt, les
/// cibles font 48 ; à la souris, la taille de la maquette.
class BoutiqueStepper extends StatelessWidget {
  final int value;
  final int min;

  /// Ce que le compteur compte, lu avec chaque bouton (« 6 ans »).
  final String semanticLabel;
  final ValueChanged<int> onChanged;

  const BoutiqueStepper({
    super.key,
    required this.value,
    this.min = 0,
    required this.semanticLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _button(
        context,
        Icons.remove,
        AppLocalizations.of(context)!.boutiqueStepperLess,
        value > min ? () => onChanged(value - 1) : null,
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppDimensions.boutiqueStepperValue,
        ),
        child: Semantics(
          label: semanticLabel,
          child: EtBump(
            trigger: value,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppTypography.titleMedium.copyWith(
                color: value == 0 ? AppColors.textMuted : AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
      _button(
        context,
        Icons.add,
        AppLocalizations.of(context)!.boutiqueStepperMore,
        () => onChanged(value + 1),
      ),
    ],
  );

  Widget _button(
    BuildContext context,
    IconData icon,
    String tooltip,
    VoidCallback? onPressed,
  ) {
    final side = pointerTarget(context, AppDimensions.boutiqueStepperButton);
    return IconButton(
      onPressed: onPressed,
      tooltip: '$tooltip · $semanticLabel',
      icon: Icon(icon, size: AppDimensions.boutiqueStepperIcon),
      color: AppColors.financeInk,
      disabledColor: AppColors.textMuted,
      style: IconButton.styleFrom(
        fixedSize: Size.square(side),
        minimumSize: Size.square(side),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: AppColors.surfaceRaised,
        disabledBackgroundColor: AppColors.finCollectNextWash,
        side: BorderSide(
          color: onPressed == null
              ? AppColors.border
              : AppColors.finCollectFieldBorder,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
      ),
    );
  }
}

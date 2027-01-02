import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';

/// L'intitulé d'un champ, posé juste au-dessus, et son geste à droite : la
/// pastille « Tout : 80 $ », pleine quand elle est [selected]. [roomy] garde
/// la hauteur du geste sans le montrer : deux champs côte à côte restent
/// alignés.
class CollectFieldLabel extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final bool selected;
  final bool roomy;

  const CollectFieldLabel(
    this.text, {
    super.key,
    this.action,
    this.onAction,
    this.selected = false,
    this.roomy = true,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.labelMedium.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w600,
    );
    const compact = AppDimensions.finCollectPill + AppSpacing.xs;
    final height = CollectLook.target(context, compact);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: roomy ? height : AppDimensions.finCollectLabelRow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(text, style: style),
            ),
          ),
          if (action case final a?) ...[
            const SizedBox(width: AppSpacing.sm),
            _pill(a, touch: height > compact),
          ],
        ],
      ),
    );
  }

  /// Au doigt, la cible de 48 dp déborde la pastille et fait l'écart avec le
  /// champ ; à la souris, l'écart se pose à la main.
  Widget _pill(String label, {required bool touch}) => Padding(
    padding: EdgeInsets.only(bottom: touch ? 0 : AppSpacing.xs),
    child: Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: onAction,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppDimensions.finCollectPill),
          tapTargetSize: touch
              ? MaterialTapTargetSize.padded
              : MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + AppSpacing.xs / 2,
          ),
          backgroundColor: selected
              ? AppColors.bleuArdoise
              : AppColors.bleuArdoiseSoft,
          foregroundColor: selected
              ? AppColors.surfaceRaised
              : AppColors.bleuArdoise,
          side: const BorderSide(color: AppColors.bleuArdoise),
          shape: const StadiumBorder(),
          textStyle: AppTypography.labelSmall.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label),
      ),
    ),
  );
}

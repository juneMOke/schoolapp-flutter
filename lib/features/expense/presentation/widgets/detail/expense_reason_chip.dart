import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';

/// Un motif tout prêt. Tronqué à une ligne : il en dit assez pour être
/// reconnu, et le champ le montre en entier une fois choisi.
class ExpenseReasonChip extends StatelessWidget {
  final String label;
  final Color ink;
  final Color border;
  final VoidCallback onTap;

  const ExpenseReasonChip({
    super.key,
    required this.label,
    required this.ink,
    required this.border,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: AppDimensions.expenseRefusalChipMaxWidth,
    ),
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        backgroundColor: AppColors.surfaceRaised,
        side: BorderSide(color: border),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingS + AppDimensions.spacingXS,
          vertical: AppDimensions.spacingXS,
        ),
        // Sans taille minimale, un bouton posé dans un Wrap réclame une
        // largeur infinie et emporte la modale avec lui.
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );
}

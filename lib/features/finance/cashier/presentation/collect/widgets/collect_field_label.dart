import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';

/// L'intitulé d'un champ, posé juste au-dessus, et son geste à droite
/// (« Tout : 80 $ »). [roomy] garde la hauteur du geste sans le montrer :
/// deux champs côte à côte restent alignés.
class CollectFieldLabel extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final bool roomy;

  const CollectFieldLabel(
    this.text, {
    super.key,
    this.action,
    this.onAction,
    this.roomy = true,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.labelMedium.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w600,
    );
    final link = CollectLook.target(context, AppDimensions.finCollectLabelRow);
    const under = EdgeInsets.only(bottom: AppSpacing.xs);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: roomy ? link : AppDimensions.finCollectLabelRow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: under,
              child: Text(text, style: style),
            ),
          ),
          if (action case final a?)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.bleuArdoise,
                minimumSize: Size(link, link),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.standard,
                alignment: Alignment.bottomRight,
                padding: under,
                textStyle: style.copyWith(fontWeight: FontWeight.w700),
              ),
              child: Text(a),
            ),
        ],
      ),
    );
  }
}

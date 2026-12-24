import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_cell_look.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une cellule sans saisie : total de groupe, colonne clôturée, cours sans
/// examen. Non focusable.
class CoteStaticCell extends StatelessWidget {
  final String text;
  final double height;
  final Color background;
  final Color ink;
  final FontWeight weight;

  /// Le soulignement d'une note sous la moitié.
  final TextDecoration? mark;

  /// Le filet plein d'une note close.
  final Color? border;
  final String? tooltip;
  final String? semanticLabel;

  /// Un liseré pointillé : une valeur incomplète (étape partielle).
  final Color? dashedBorder;

  const CoteStaticCell({
    super.key,
    required this.text,
    required this.height,
    this.background = AppColors.papier,
    this.ink = AppColors.textSecondary,
    this.weight = FontWeight.w500,
    this.mark,
    this.border,
    this.tooltip,
    this.semanticLabel,
    this.dashedBorder,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: coteCellRadius,
        border: border == null ? null : Border.all(color: border!),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: AppTypography.coteGridNote.copyWith(
            color: ink,
            fontWeight: weight,
            decoration: mark,
            decorationColor: ink,
          ),
        ),
      ),
    );
    final dashed = dashedBorder;
    final body = dashed == null
        ? box
        : CustomPaint(
            foregroundPainter: DashedRRectPainter(
              color: dashed,
              borderRadius: coteCellRadius,
              strokeWidth: 1,
              dash: AppDimensions.coteLegendDash,
              gap: AppDimensions.coteLegendDashGap,
            ),
            child: box,
          );
    final labelled = semanticLabel == null
        ? body
        : Semantics(
            readOnly: true,
            label: semanticLabel,
            value: text,
            child: ExcludeSemantics(child: body),
          );
    final message = tooltip;
    return message == null
        ? labelled
        : Tooltip(message: message, child: labelled);
  }
}
